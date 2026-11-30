import { BadRequestException, Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type { RequestContext } from '../../common/context/request-context.js';
import { requiredString, requiredUuid } from '../../common/http/validation.js';
import { TransactionManager } from '../../common/database/transaction.manager.js';
import { writeEvidence } from '../../common/database/write-evidence.js';

const REQUIRED_CRITERIA=['AC-QMS-001','AC-DIAG-001','AC-CODE-001','AC-SHARE-001','AC-FIN-001','AC-RES-001','AC-SEC-001','AC-SAFE-001','AC-LIC-001'];

@Injectable()
export class AssuranceService {
  constructor(private readonly tx: TransactionManager) {}
  private date(value: unknown, name: string): Date {
    const parsed = new Date(requiredString(value, name, 40));
    if (Number.isNaN(+parsed)) throw new BadRequestException(`${name} must be an ISO date-time`);
    return parsed;
  }
  async startRun(context: RequestContext, request: any) {
    const releaseVersion = requiredString(request?.releaseVersion, 'releaseVersion', 40);
    const environment = requiredString(request?.environment, 'environment', 40);
    if (!['development','test','staging','pilot'].includes(environment)) throw new BadRequestException('Invalid environment');
    if (request?.syntheticDataOnly !== true) throw new BadRequestException('Acceptance runs require synthetic data only');
    const id = randomUUID();
    return this.tx.run(async client => {
      await client.query(`INSERT INTO assurance.acceptance_run(id,facility_id,release_version,environment,started_at,status,synthetic_data_only,executed_by,correlation_id) VALUES($1,$2,$3,$4,$5,'running',true,$6,$7)`, [id,context.facilityId,releaseVersion,environment,this.date(request?.startedAt,'startedAt'),context.userId,context.correlationId]);
      await writeEvidence(client,context,{action:'assurance.run.start',resourceType:'acceptance_run',resourceId:id,eventType:'assurance.run.started.v1',payload:{id,releaseVersion,environment}});
      return {id,status:'running'};
    });
  }
  async completeRun(context:RequestContext,runId:string,request:any){
    requiredUuid(runId,'runId');
    const status=requiredString(request?.status,'status',20);
    if(!['passed','failed','blocked'].includes(status)) throw new BadRequestException('Completion status must be passed, failed or blocked');
    return this.tx.run(async client=>{
      const result=await client.query(`UPDATE assurance.acceptance_run SET status=$3,completed_at=$4 WHERE id=$1 AND facility_id=$2 AND status IN('running','blocked') RETURNING id,status`,[runId,context.facilityId,status,this.date(request?.completedAt,'completedAt')]);
      if(result.rowCount!==1) throw new BadRequestException('Acceptance run is absent, cross-facility or already closed');
      await writeEvidence(client,context,{action:'assurance.run.complete',resourceType:'acceptance_run',resourceId:runId,eventType:'assurance.run.completed.v1',payload:{id:runId,status}});
      return result.rows[0];
    });
  }
  async recordResult(context: RequestContext, request: any) {
    const runId=requiredUuid(request?.runId,'runId'), requirementId=requiredString(request?.requirementId,'requirementId',40), criterionId=requiredString(request?.acceptanceCriterionId,'acceptanceCriterionId',50), result=requiredString(request?.result,'result',20);
    if(!['passed','failed','blocked','not_run'].includes(result)) throw new BadRequestException('Invalid acceptance result');
    const evidence=request?.evidenceReference?requiredString(request.evidenceReference,'evidenceReference',500):null;
    if(result==='passed'&&!evidence) throw new BadRequestException('Passed criteria require objective evidence');
    const id=randomUUID();
    return this.tx.run(async client=>{
      const inserted=await client.query(`INSERT INTO assurance.acceptance_result(id,facility_id,run_id,requirement_id,acceptance_criterion_id,result,evidence_reference,notes,recorded_by,correlation_id) SELECT $1,$2,id,$4,$5,$6,$7,$8,$9,$10 FROM assurance.acceptance_run WHERE id=$3 AND facility_id=$2 AND status IN('running','blocked')`,[id,context.facilityId,runId,requirementId,criterionId,result,evidence,request?.notes??null,context.userId,context.correlationId]);
      if(inserted.rowCount!==1) throw new BadRequestException('Acceptance run is absent, cross-facility or closed');
      await writeEvidence(client,context,{action:'assurance.result.record',resourceType:'acceptance_result',resourceId:id,eventType:'assurance.result.recorded.v1',payload:{id,runId,requirementId,criterionId,result}});
      return{id,result};
    });
  }
  async recordHazard(context:RequestContext,request:any){
    const code=requiredString(request?.hazardCode,'hazardCode',40),description=requiredString(request?.description,'description',5000),severity=requiredString(request?.severity,'severity',20),status=requiredString(request?.status,'status',20),mitigation=requiredString(request?.mitigation,'mitigation',10000);
    if(!['low','moderate','high','critical'].includes(severity)||!['open','mitigated','accepted','closed'].includes(status)) throw new BadRequestException('Invalid hazard severity or status');
    const reviewedBy=request?.reviewedBy?requiredUuid(request.reviewedBy,'reviewedBy'):null;
    if(request?.residualRisk&&!['low','moderate','high','critical'].includes(request.residualRisk)) throw new BadRequestException('Invalid residual risk');
    if(status!=='open'&&(!reviewedBy||reviewedBy===context.userId||!request?.reviewedAt||!request?.residualRisk)) throw new BadRequestException('Treated hazards require independent review, time and residual risk');
    const id=randomUUID();
    return this.tx.run(async client=>{
      await client.query(`INSERT INTO assurance.clinical_safety_hazard(id,facility_id,hazard_code,description,severity,status,mitigation,owner_id,reviewed_by,reviewed_at,residual_risk,correlation_id) VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,[id,context.facilityId,code,description,severity,status,mitigation,context.userId,reviewedBy,request?.reviewedAt?this.date(request.reviewedAt,'reviewedAt'):null,request?.residualRisk??null,context.correlationId]);
      await writeEvidence(client,context,{action:'assurance.hazard.record',resourceType:'clinical_safety_hazard',resourceId:id,eventType:'assurance.hazard.recorded.v1',payload:{id,code,severity,status}});
      return{id,status};
    });
  }
  async decide(context:RequestContext,request:any){
    const runId=requiredUuid(request?.runId,'runId'),decision=requiredString(request?.decision,'decision',20),rationale=requiredString(request?.rationale,'rationale',10000);
    if(!['approved','rejected','conditional'].includes(decision)) throw new BadRequestException('Invalid release decision');
    return this.tx.run(async client=>{
      const run=await client.query(`SELECT id,executed_by,status FROM assurance.acceptance_run WHERE id=$1 AND facility_id=$2 FOR UPDATE`,[runId,context.facilityId]);
      if(run.rowCount!==1) throw new BadRequestException('Acceptance run not found');
      if(run.rows[0].executed_by===context.userId) throw new BadRequestException('Decision maker must differ from executor');
      if(decision==='approved'){
        const blockers=await client.query(`SELECT (SELECT count(*) FROM assurance.acceptance_result WHERE run_id=$1 AND facility_id=$2 AND result<>'passed') AS non_passed,(SELECT count(DISTINCT acceptance_criterion_id) FROM assurance.acceptance_result WHERE run_id=$1 AND facility_id=$2 AND result='passed' AND acceptance_criterion_id=ANY($3::text[])) AS required_passed,(SELECT count(*) FROM assurance.clinical_safety_hazard WHERE facility_id=$2 AND severity='critical' AND status='open') AS critical_open`,[runId,context.facilityId,REQUIRED_CRITERIA]);
        if(run.rows[0].status!=='passed'||Number(blockers.rows[0].non_passed)>0||Number(blockers.rows[0].required_passed)!==REQUIRED_CRITERIA.length||Number(blockers.rows[0].critical_open)>0) throw new BadRequestException('Approval requires a passed run, every mandatory criterion passed and no open critical hazard');
      }
      const id=randomUUID();
      await client.query(`INSERT INTO assurance.release_decision(id,facility_id,run_id,decision,rationale,decided_by,executed_by,correlation_id) VALUES($1,$2,$3,$4,$5,$6,$7,$8)`,[id,context.facilityId,runId,decision,rationale,context.userId,run.rows[0].executed_by,context.correlationId]);
      await writeEvidence(client,context,{action:'assurance.release.decide',resourceType:'release_decision',resourceId:id,eventType:'assurance.release.decided.v1',payload:{id,runId,decision}});
      return{id,decision};
    });
  }
  async status(context:RequestContext){return this.tx.run(async client=>{const[runs,hazards,decisions]=await Promise.all([client.query(`SELECT id,release_version,environment,status,started_at,completed_at FROM assurance.acceptance_run WHERE facility_id=$1 ORDER BY started_at DESC LIMIT 20`,[context.facilityId]),client.query(`SELECT id,hazard_code,severity,status,residual_risk FROM assurance.clinical_safety_hazard WHERE facility_id=$1 ORDER BY hazard_code`,[context.facilityId]),client.query(`SELECT id,run_id,decision,decided_at FROM assurance.release_decision WHERE facility_id=$1 ORDER BY decided_at DESC LIMIT 20`,[context.facilityId])]);return{runs:runs.rows,hazards:hazards.rows,releaseDecisions:decisions.rows};});}
}
