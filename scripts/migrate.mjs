import { readFile } from 'node:fs/promises';
import { readdir } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import pg from 'pg';

if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL is required');
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL, max: 2 });
const client = await pool.connect();
try {
  const files = (await readdir('db/migrations')).filter((f) => f.endsWith('.sql')).sort();
  for (const file of files) {
    const version = file.split('_', 1)[0];
    const sql = await readFile(`db/migrations/${file}`, 'utf8');
    const checksum = createHash('sha256').update(sql).digest('hex');
    let applied;
    try { applied = await client.query('SELECT checksum_sha256 FROM platform.schema_migration WHERE version=$1', [version]); }
    catch (error) { if (version !== '001') throw error; applied = { rowCount: 0, rows: [] }; }
    if (applied.rowCount && version === '001') {
      const structure = await client.query("SELECT to_regclass('platform.facility') AS facility_table");
      if (!structure.rows[0].facility_table) {
        // A previous startup could have recorded the 001 marker before its DDL completed.
        // Re-run the idempotent bootstrap SQL to repair that partial database.
        await client.query(sql);
        await client.query('UPDATE platform.schema_migration SET checksum_sha256=$1 WHERE version=$2', [checksum, version]);
        console.log(`Repaired migration ${version}`);
      }
      continue;
    }
    if (applied.rowCount) {
      if (applied.rows[0].checksum_sha256 && applied.rows[0].checksum_sha256 !== checksum) throw new Error(`Checksum mismatch for migration ${version}`);
      continue;
    }
    await client.query(sql);
    await client.query('UPDATE platform.schema_migration SET checksum_sha256=$1 WHERE version=$2', [checksum, version]);
    console.log(`Applied migration ${version}`);
  }
} finally { client.release(); await pool.end(); }
