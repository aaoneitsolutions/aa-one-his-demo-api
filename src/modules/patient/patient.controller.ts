import { Body,Controller,Get,Headers,Param,Post,Query,UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';import type { RequestContext } from '../../common/context/request-context.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';import { assertFacility,requiredUuid } from '../../common/http/validation.js';import { PatientService } from './patient.service.js';
@Controller('facilities/:facilityId/patients') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class PatientController {constructor(private readonly service:PatientService){}
 @Post() @RequirePermission('patient.register') register(@CurrentContext()ctx:RequestContext,@Param('facilityId')facilityId:string,@Headers('idempotency-key')key:string,@Body()body:unknown){assertFacility(facilityId,ctx.facilityId);return this.service.register(ctx,requiredUuid(key,'Idempotency-Key'),body);}
 @Get() @RequirePermission('patient.search') search(@CurrentContext()ctx:RequestContext,@Param('facilityId')facilityId:string,@Query('query')query:string,@Query('limit')limit?:string){assertFacility(facilityId,ctx.facilityId);return this.service.search(ctx,query,limit);}}
