import { Injectable } from '@nestjs/common';
import type { RequestContext } from '../../common/context/request-context.js';
import { TransactionManager } from '../../common/database/transaction.manager.js';

const DOMAINS = {
  soa: { table: 'billing.soa_snapshot', gate: null },
  yakap: { table: 'primary_care.program_profile', gate: 'primary_care.exchange_gate' },
  fhsis: { table: 'public_health.reporting_period', gate: 'public_health.submission_gate' },
  telemedicine: { table: 'telemedicine.appointment', gate: 'telemedicine.provider_gate' },
  interoperability: { table: 'interoperability.qualification_run', gate: 'interoperability.external_connection_gate' }
} as const;

@Injectable()
export class ReadinessService {
  constructor(private readonly tx: TransactionManager) {}
  async status(context: RequestContext, domain: keyof typeof DOMAINS) {
    const definition = DOMAINS[domain];
    return this.tx.run(async client => {
      const records = await client.query(`SELECT count(*)::int AS count FROM ${definition.table} WHERE facility_id=$1`, [context.facilityId]);
      const gates = definition.gate
        ? (await client.query(`SELECT * FROM ${definition.gate} WHERE facility_id=$1 ORDER BY environment`, [context.facilityId])).rows
        : [];
      return {
        domain,
        classification: 'candidate_not_government_validated',
        records: records.rows[0].count,
        externalOperationEnabled: false,
        gates,
        notice: 'Readiness visibility only. No external submission, exchange, provider session, or production connection is performed.'
      };
    });
  }
}
