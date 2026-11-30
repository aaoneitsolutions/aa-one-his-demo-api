import fs from 'node:fs';
const required=['prototype/care-workflow.js','scripts/seed-v4.6-scenarios.mjs','scripts/seed-v4.6-master-data.mjs','db/migrations/039_philippine_address_and_hmo_master.sql','docs/CLIENT_DEMO_RUNBOOK.md','docs/DEMO_ERROR_RECOVERY_TESTS.md'];
const missing=required.filter(x=>!fs.existsSync(x));
if(missing.length) throw new Error(`Missing v4.6 artifacts: ${missing.join(', ')}`);
const js=fs.readFileSync('prototype/care-workflow.js','utf8');
for(const term of ['function history','/progress','function restore','/encounters']) if(!js.includes(term)) throw new Error(`Missing workflow capability: ${term}`);
console.log('v4.6 validation passed: persisted progress, encounter history, scenarios and recovery documentation present');
