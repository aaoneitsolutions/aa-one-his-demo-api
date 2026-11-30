import { readFile } from 'node:fs/promises';
const path='docs/UAT_EVIDENCE_V4.7.md';
const text=await readFile(path,'utf8');
const required=['UAT-01','UAT-02','UAT-03','UAT-04','UAT-05','UAT-06','UAT-07','UAT-08','UAT-09','UAT-10','UAT-11','UAT-12','synthetic','audit'];
const missing=required.filter(v=>!text.toLowerCase().includes(v.toLowerCase()));
if (!/facility[- ](scoped|isolation)/i.test(text)) missing.push('facility-scoped/isolation');
if(missing.length){console.error(`Missing UAT evidence markers: ${missing.join(', ')}`);process.exit(1)}
console.log('v4.7 UAT evidence template is complete and ready for reviewer execution');
