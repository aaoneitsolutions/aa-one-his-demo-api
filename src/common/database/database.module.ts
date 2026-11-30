import { Global, Module } from '@nestjs/common';
import { Pool } from 'pg';
import { TransactionManager } from './transaction.manager.js';
import { PG_POOL } from './database.constants.js';
export { PG_POOL } from './database.constants.js';
@Global()
@Module({
  providers: [{ provide: PG_POOL, useFactory: () => new Pool({ connectionString: process.env.DATABASE_URL, max: Number(process.env.DB_POOL_MAX ?? 10), application_name: 'aa-one-his-api-v0.2' }) }, TransactionManager],
  exports: [PG_POOL, TransactionManager]
})
export class DatabaseModule {}
