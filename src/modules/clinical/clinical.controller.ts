import { Body,Controller,Get,Headers,Param,Post,UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { assertFacility,requiredUuid } from '../../common/http/validation.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { ClinicalService } from './clinical.service.js';
@Controller('facilities/:facilityId/patients/:patientId/encounters/:encounterId') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class ClinicalController{constructor(private readonly service:ClinicalService){}
 @Post('notes') @RequirePermission('clinical.note.create') createNote(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.createNote(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,body);}
 @Post('notes/:noteId/sign') @RequirePermission('clinical.note.sign') signNote(@CurrentContext()ctx:RequestContext,@Param()p:any,@Body()body:unknown){this.scope(ctx,p);return this.service.signNote(ctx,p.patientId,p.encounterId,requiredUuid(p.noteId,'noteId'),body);}
 @Post('diagnostic-orders') @RequirePermission('diagnostic.order.create') createOrder(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.createOrder(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,body);}
 @Post('diagnostic-orders/:orderId/results') @RequirePermission('diagnostic.result.enter') enterResult(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.enterResult(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,requiredUuid(p.orderId,'orderId'),body);}
 @Post('diagnostic-orders/:orderId/results/:resultId/attachments') @RequirePermission('diagnostic.attachment.register') registerAttachment(@CurrentContext()ctx:RequestContext,@Param()p:any,@Headers('idempotency-key')key:string,@Body()body:unknown){this.scope(ctx,p);return this.service.registerAttachment(ctx,requiredUuid(key,'Idempotency-Key'),p.patientId,p.encounterId,requiredUuid(p.orderId,'orderId'),requiredUuid(p.resultId,'resultId'),body);}
 @Get('diagnostic-orders/:orderId/results/:resultId') @RequirePermission('diagnostic.result.read') getResult(@CurrentContext()ctx:RequestContext,@Param()p:any){this.scope(ctx,p);return this.service.getResult(ctx,p.patientId,p.encounterId,requiredUuid(p.orderId,'orderId'),requiredUuid(p.resultId,'resultId'));}
 @Post('diagnostic-orders/:orderId/results/:resultId/attachments/:attachmentId/uploaded') @RequirePermission('diagnostic.attachment.upload.confirm') confirmUpload(@CurrentContext()ctx:RequestContext,@Param()p:any,@Body()body:unknown){this.scope(ctx,p);return this.service.confirmUpload(ctx,p.patientId,p.encounterId,requiredUuid(p.orderId,'orderId'),requiredUuid(p.resultId,'resultId'),requiredUuid(p.attachmentId,'attachmentId'),body);}
 @Post('diagnostic-orders/:orderId/results/:resultId/attachments/:attachmentId/scan') @RequirePermission('diagnostic.attachment.scan') recordScan(@CurrentContext()ctx:RequestContext,@Param()p:any,@Body()body:unknown){this.scope(ctx,p);return this.service.recordScan(ctx,p.patientId,p.encounterId,requiredUuid(p.orderId,'orderId'),requiredUuid(p.resultId,'resultId'),requiredUuid(p.attachmentId,'attachmentId'),body);}
 private scope(ctx:RequestContext,p:any){assertFacility(p.facilityId,ctx.facilityId);requiredUuid(p.patientId,'patientId');requiredUuid(p.encounterId,'encounterId');}
}
