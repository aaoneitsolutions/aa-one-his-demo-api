import type { PoolClient } from 'pg';
import type { RequestContext } from '../context/request-context.js';
export async function writeEvidence(client:PoolClient,ctx:RequestContext,input:{action:string;resourceType:string;resourceId:string;patientId?:string;eventType:string;payload:unknown}):Promise<void>{
 await client.query(`INSERT INTO platform.audit_event(facility_id,actor_id,action,resource_type,resource_id,patient_id,purpose,outcome,correlation_id,details_json) VALUES($1,$2,$3,$4,$5,$6,$7,'success',$8,$9)`,[ctx.facilityId,ctx.userId,input.action,input.resourceType,input.resourceId,input.patientId??null,ctx.purpose??null,ctx.correlationId,JSON.stringify({})]);
 await client.query(`INSERT INTO platform.outbox_event(facility_id,aggregate_type,aggregate_id,event_type,payload) VALUES($1,$2,$3,$4,$5)`,[ctx.facilityId,input.resourceType,input.resourceId,input.eventType,JSON.stringify(input.payload)]);
}
