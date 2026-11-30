import{readFile}from'node:fs/promises';
const files=await Promise.all(['../db/migrations/037_patient_intake_routing.sql','../src/modules/patient/patient.service.ts','../src/modules/encounter/encounter.service.ts','../prototype/intake.html','../prototype/intake.js'].map(p=>readFile(new URL(p,import.meta.url),'utf8'))),all=files.join('\n');
for(const expected of ['registration_profile','intake_detail','OPD_CLINIC','EMERGENCY','INPATIENT_ADMISSION','EXTERNAL_DIAGNOSTIC','patient.register','encounter.create','External diagnostic request','New patient registration'])if(!all.includes(expected))throw new Error(`Missing v4.3 intake capability: ${expected}`);
if(!all.includes('SYNTHETIC DEMONSTRATION'))throw new Error('Synthetic-data warning is required');
console.log('v4.3 patient intake validation passed');
