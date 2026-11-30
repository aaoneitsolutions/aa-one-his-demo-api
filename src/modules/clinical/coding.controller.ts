import { Body,Controller,Get,Headers,Param,Post,Query,UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';import type { RequestContext } from '../../common/context/request-context.js';
import { assertFacility,requiredUuid } from '../../common/http/validation.js';import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';import { PermissionGuard } from '../../common/permissions/permission.guard.js';import { CodingService } from './coding.service.js';
@Controller('facilities/:facilityId/patients/:patientId/encounters/:encounterId/coding') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class CodingController{constructor(private readonly service:CodingService){}
 @Get() @RequirePermission('clinical.coding.read') list(@CurrentContext()ctx:RequestContext,@Param()p:any){this.scope(ctx,p);return this.service.list(ctx,p.patientId,p.encounterId);}
 @Post('diagnoses') @RequirePermission('clinical.diagnosis.add') addDiagnosis(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.addDiagnosis(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,body);}
 @Post('procedures') @RequirePermission('clinical.procedure.add') addProcedure(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.addProcedure(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,body);}
 @Post(':codingType/:recordId/entered-in-error') @RequirePermission('clinical.coding.correct') enterInError(@CurrentContext()ctx:RequestContext,@Param()p:any,@Body()body:unknown){this.scope(ctx,p);return this.service.enterInError(ctx,p.patientId,p.encounterId,p.codingType,requiredUuid(p.recordId,'recordId'),body);}
 private scope(ctx:RequestContext,p:any){assertFacility(p.facilityId,ctx.facilityId);requiredUuid(p.patientId,'patientId');requiredUuid(p.encounterId,'encounterId');}
}

@Controller('facilities/:facilityId/coding-catalog') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class CodingCatalogController{constructor(private readonly service:CodingService){}
 @Get() @RequirePermission('clinical.coding.read') catalog(@CurrentContext()ctx:RequestContext,@Param('facilityId')facilityId:string,@Query('scheme')scheme?:string,@Query('q')q?:string){assertFacility(facilityId,ctx.facilityId);return this.service.catalog(ctx,scheme??'ICD10',q??'');}}
