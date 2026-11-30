import { ConflictException, Injectable } from '@nestjs/common';
import { createHash } from 'node:crypto';
import type { PoolClient } from 'pg';
@Injectable()
export class IdempotencyService {
 hash(body:unknown):string{return createHash('sha256').update(JSON.stringify(body)).digest('hex');}
 async claim(client:PoolClient,facilityId:string,operation:string,key:string,body:unknown):Promise<void>{
  const hash=this.hash(body);const result=await client.query(`INSERT INTO platform.idempotency_record(facility_id,idempotency_key,operation,request_hash) VALUES($1,$2,$3,$4) ON CONFLICT(facility_id,operation,idempotency_key) DO UPDATE SET idempotency_key=EXCLUDED.idempotency_key RETURNING request_hash,state`,[facilityId,key,operation,hash]);
  if(result.rows[0].request_hash!==hash)throw new ConflictException('Idempotency key was used with a different request');
  if(result.rows[0].state==='completed')throw new ConflictException('Request already completed');
 }
 async complete(client:PoolClient,facilityId:string,operation:string,key:string,resourceType:string,resourceId:string,body:unknown):Promise<void>{await client.query(`UPDATE platform.idempotency_record SET state='completed',resource_type=$4,resource_id=$5,response_status=201,response_body=$6 WHERE facility_id=$1 AND operation=$2 AND idempotency_key=$3`,[facilityId,operation,key,resourceType,resourceId,JSON.stringify(body)]);}
}
