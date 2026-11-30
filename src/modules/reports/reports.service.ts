import { Injectable, Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { PG_POOL } from '../../common/database/database.constants.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { writeEvidence } from '../../common/database/write-evidence.js';
@Injectable()
export class ReportsService {
  constructor(@Inject(PG_POOL) private readonly pool: Pool) {}
  async summary(c: RequestContext, from?: string, to?: string) {
    const client=await this.pool.connect();
    try {
      const p=[c.facilityId,from??'1900-01-01',to??'2999-12-31'];
      const [patients,visits,diagnostics,inpatient,revenue,doctors]=await Promise.all([
        client.query(`SELECT count(*)::int AS value FROM patient.patient WHERE facility_id=$1`,[c.facilityId]),
        client.query(`SELECT encounter_type AS category,count(*)::int AS value FROM encounter.encounter WHERE facility_id=$1 AND created_at BETWEEN $2::date AND ($3::date+1) GROUP BY encounter_type ORDER BY encounter_type`,p),
        client.query(`SELECT service_code AS category,count(*)::int AS value FROM clinical.diagnostic_order WHERE facility_id=$1 GROUP BY service_code ORDER BY category`,[c.facilityId]),
        client.query(`SELECT status AS category,count(*)::int AS value FROM inpatient.admission WHERE facility_id=$1 GROUP BY status ORDER BY status`,[c.facilityId]),
        client.query(`SELECT COALESCE(sum(net_amount),0)::numeric AS billed,COALESCE(sum(paid_amount),0)::numeric AS collected,COALESCE(sum(net_amount-paid_amount),0)::numeric AS due FROM billing.invoice WHERE facility_id=$1 AND issued_at BETWEEN $2::date AND ($3::date+1)`,p),
        client.query(`SELECT COALESCE(u.display_name,'Unassigned') AS doctor,COALESCE(sum(c.gross_amount),0)::numeric AS revenue FROM billing.charge c LEFT JOIN platform.app_user u ON u.id=c.charged_by AND u.facility_id=c.facility_id WHERE c.facility_id=$1 GROUP BY u.display_name ORDER BY revenue DESC LIMIT 20`,[c.facilityId])
      ]);
      await writeEvidence(client,c,{action:'reports.summary.read',resourceType:'report',resourceId:c.facilityId,eventType:'reports.summary.viewed.v1',payload:{from,to}});
      return {period:{from:from??null,to:to??null},patients:patients.rows[0],visits:visits.rows,diagnostics:diagnostics.rows,inpatient:inpatient.rows,revenue:revenue.rows[0],doctorRevenue:doctors.rows};
    } finally { client.release(); }
  }
  async patient(c: RequestContext, from?: string, to?: string) { const v=await this.summary(c,from,to); return {period:v.period,patients:v.patients,visits:v.visits,diagnostics:v.diagnostics,inpatient:v.inpatient}; }
  async financial(c: RequestContext, from?: string, to?: string) { const v=await this.summary(c,from,to); return {period:v.period,revenue:v.revenue,doctorRevenue:v.doctorRevenue}; }
}
