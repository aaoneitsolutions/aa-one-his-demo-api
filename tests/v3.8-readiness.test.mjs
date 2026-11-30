import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';

const dir = new URL('../db/migrations/', import.meta.url);
const read = (name) => readFile(new URL(name, dir), 'utf8');

test('v3.8 migrations occupy unique sequential slots 031 through 035', async () => {
  const files = await readdir(dir);
  const selected = files.filter((name) => /^(031|032|033|034|035)_/.test(name)).sort();
  assert.deepEqual(selected.map((name) => name.slice(0, 3)), ['031','032','033','034','035']);
});

test('each v3.8 migration is transactional and registers its version', async () => {
  for (const version of ['031','032','033','034','035']) {
    const name = (await readdir(dir)).find((entry) => entry.startsWith(`${version}_`));
    const sql = await read(name);
    assert.match(sql, /^BEGIN;/);
    assert.match(sql, /COMMIT;\s*$/);
    assert.ok(sql.includes(`VALUES('${version}'`));
  }
});

test('external activation and recording remain impossible in candidate schemas', async () => {
  const combined = (await Promise.all(['032_yakap_readiness_foundation.sql','033_fhsis_reporting_foundation.sql','034_telemedicine_readiness_foundation.sql','035_government_interoperability_qualification.sql'].map(read))).join('\n');
  assert.equal((combined.match(/enabled boolean NOT NULL DEFAULT false CHECK \(enabled = false\)/g) ?? []).length, 4);
  assert.match(combined, /recording_enabled boolean NOT NULL DEFAULT false CHECK \(recording_enabled = false\)/);
  assert.match(combined, /approved_for_production boolean NOT NULL DEFAULT false CHECK \(approved_for_production = false\)/);
});

test('FHSIS qualification remains synthetic-only', async () => {
  const sql = await read('033_fhsis_reporting_foundation.sql');
  assert.match(sql, /synthetic_data_only boolean NOT NULL CHECK \(synthetic_data_only = true\)/);
});
