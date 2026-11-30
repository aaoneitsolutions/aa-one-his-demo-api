import { readFileSync } from 'node:fs';
const yaml = readFileSync(new URL('../contracts/openapi.yaml', import.meta.url), 'utf8');
for (const required of ['openapi: 3.1.0','version: 2.3.0','/health/live:','/health/ready:','/internal/metrics:','/auth/mfa/challenge:','/auth/mfa/step-up:','/facilities/{facilityId}/patients:','/facilities/{facilityId}/queue-tickets:','/facilities/{facilityId}/assurance/acceptance-runs:','/facilities/{facilityId}/assurance/release-decisions:','/facilities/{facilityId}/security/emergency-access:','/facilities/{facilityId}/security/audit-exports:','/facilities/{facilityId}/identity/actions:','/facilities/{facilityId}/operations/incidents:','Idempotency-Key']) {
  if (!yaml.includes(required)) throw new Error(`Missing OpenAPI marker: ${required}`);
}
console.log('OpenAPI baseline markers validated');
