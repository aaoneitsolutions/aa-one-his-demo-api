import { readFileSync } from 'node:fs';
const file=process.argv[2];
if(!file) throw new Error('Usage: node scripts/validate-iq-evidence.mjs <evidence.json>');
const d=JSON.parse(readFileSync(file,'utf8'));
if(d.syntheticDataOnly!==true) throw new Error('Installation qualification permits synthetic data only');
if(d.realPatientDataUsed!==false) throw new Error('realPatientDataUsed must be false');
if(!d.releaseVersion||!d.siteCode||!d.executedBy||!d.reviewedBy) throw new Error('Missing qualification identity fields');
if(d.executedBy===d.reviewedBy) throw new Error('Executor and reviewer must be different people');
if(!Array.isArray(d.checks)||d.checks.length===0) throw new Error('No qualification checks supplied');
const ids=new Set();
for(const c of d.checks){
  if(!/^IQ-[A-Z]+-\d{3}$/.test(c.requirementId||'')) throw new Error(`Invalid requirement ID: ${c.requirementId}`);
  if(ids.has(c.requirementId)) throw new Error(`Duplicate requirement ID: ${c.requirementId}`); ids.add(c.requirementId);
  if(!['passed','failed','blocked','not_run','not_applicable'].includes(c.result)) throw new Error(`Invalid result: ${c.requirementId}`);
  if(['passed','not_applicable'].includes(c.result)&&!c.evidenceReference) throw new Error(`Evidence required: ${c.requirementId}`);
}
if(d.checks.some(c=>c.result!=='passed'&&c.result!=='not_applicable')) throw new Error('Qualification cannot pass with failed, blocked or unexecuted checks');
console.log(`Validated ${d.checks.length} installation qualification checks for synthetic pilot ${d.siteCode}`);
