import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';

const root = new URL('..', import.meta.url);
const migrationDir = new URL('../db/migrations/', import.meta.url);
const expected = [
  ['031_hospital_statement_of_account.sql', '031'],
  ['032_yakap_readiness_foundation.sql', '032'],
  ['033_fhsis_reporting_foundation.sql', '033'],
  ['034_telemedicine_readiness_foundation.sql', '034'],
  ['035_government_interoperability_qualification.sql', '035']
];
const files = await readdir(migrationDir);
const numbers = files.map((name) => name.match(/^(\d{3})_/)?.[1]).filter(Boolean);
if (new Set(numbers).size !== numbers.length) throw new Error('Duplicate migration number found');

for (const [name, version] of expected) {
  if (!files.includes(name)) throw new Error(`Missing migration ${name}`);
  const sql = await readFile(new URL(name, migrationDir), 'utf8');
  for (const marker of ['BEGIN;', 'COMMIT;', `VALUES('${version}'`]) {
    if (!sql.includes(marker)) throw new Error(`${name} missing ${marker}`);
  }
}

const yakap = await readFile(new URL('032_yakap_readiness_foundation.sql', migrationDir), 'utf8');
const fhsis = await readFile(new URL('033_fhsis_reporting_foundation.sql', migrationDir), 'utf8');
const telemedicine = await readFile(new URL('034_telemedicine_readiness_foundation.sql', migrationDir), 'utf8');
const interop = await readFile(new URL('035_government_interoperability_qualification.sql', migrationDir), 'utf8');
const requiredGuards = [
  [yakap, 'enabled boolean NOT NULL DEFAULT false CHECK (enabled = false)'],
  [fhsis, 'synthetic_data_only boolean NOT NULL CHECK (synthetic_data_only = true)'],
  [fhsis, 'enabled boolean NOT NULL DEFAULT false CHECK (enabled = false)'],
  [telemedicine, 'enabled boolean NOT NULL DEFAULT false CHECK (enabled = false)'],
  [telemedicine, 'recording_enabled boolean NOT NULL DEFAULT false CHECK (recording_enabled = false)'],
  [interop, 'approved_for_production boolean NOT NULL DEFAULT false CHECK (approved_for_production = false)'],
  [interop, 'enabled boolean NOT NULL DEFAULT false CHECK (enabled = false)']
];
for (const [sql, guard] of requiredGuards) if (!sql.includes(guard)) throw new Error(`Missing safety guard: ${guard}`);

console.log('v3.8 static integration validation passed');
console.log('Database execution not claimed by this validator');
