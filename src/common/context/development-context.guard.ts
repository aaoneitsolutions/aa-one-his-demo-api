import { BadRequestException, CanActivate, ExecutionContext, Inject, Injectable, UnauthorizedException } from '@nestjs/common';
import { randomUUID } from 'node:crypto';import type { Pool } from 'pg';import { PG_POOL } from '../database/database.module.js';import { hashSessionToken } from '../security/token.js';import { requiredUuid } from '../http/validation.js';
import type { ContextRequest } from './request-context.js';
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
@Injectable()
export class DevelopmentContextGuard implements CanActivate {
  constructor(@Inject(PG_POOL)private readonly pool:Pool){}
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req=context.switchToHttp().getRequest<ContextRequest>();
    const authorization=req.header('authorization');
    if(authorization?.startsWith('Bearer ')){const hash=hashSessionToken(authorization.slice(7));const q=await this.pool.query(`SELECT s.user_id,s.facility_id,CASE WHEN s.mfa_expires_at>now() THEN s.mfa_level ELSE 0 END mfa_level,array_remove(array_agg(DISTINCT p.code),NULL) permissions FROM platform.user_session s JOIN platform.app_user u ON u.id=s.user_id AND u.facility_id=s.facility_id LEFT JOIN platform.user_role ur ON ur.user_id=u.id AND ur.facility_id=u.facility_id AND ur.starts_at<=now() AND (ur.ends_at IS NULL OR ur.ends_at>now()) LEFT JOIN platform.role_permission rp ON rp.role_id=ur.role_id LEFT JOIN platform.permission p ON p.id=rp.permission_id WHERE s.token_hash=$1 AND s.revoked_at IS NULL AND s.expires_at>now() AND u.status='active' GROUP BY s.user_id,s.facility_id,s.mfa_level,s.mfa_expires_at`,[hash]);if(!q.rowCount)throw new UnauthorizedException('Invalid or expired session');const row=q.rows[0],provided=req.header('x-correlation-id');await this.pool.query('UPDATE platform.user_session SET last_seen_at=now() WHERE token_hash=$1',[hash]);req.context={userId:row.user_id,facilityId:row.facility_id,mfaLevel:Number(row.mfa_level),correlationId:provided?requiredUuid(provided,'x-correlation-id'):randomUUID(),purpose:req.header('x-purpose')??undefined,permissions:new Set(row.permissions??[])};return true;}
    if(process.env.ALLOW_DEV_HEADER_AUTH!=='true'||process.env.NODE_ENV==='production')throw new UnauthorizedException('Bearer session required');
    const user=String(req.header('x-user-id')??''), facility=String(req.header('x-facility-id')??'');
    if(!UUID.test(user)||!UUID.test(facility)) throw new UnauthorizedException('Synthetic development user and facility headers are required');
    const correlation=String(req.header('x-correlation-id')??randomUUID());
    if(!UUID.test(correlation)) throw new BadRequestException('Invalid correlation ID');
    req.context={userId:user,facilityId:facility,mfaLevel:0,correlationId:correlation,purpose:req.header('x-purpose')??undefined,permissions:new Set(String(req.header('x-permissions')??'').split(',').map(x=>x.trim()).filter(Boolean))};
    return true;
  }
}
