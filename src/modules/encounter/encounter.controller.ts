import { Body, Controller, Get, Headers, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { assertFacility, requiredUuid } from '../../common/http/validation.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { EncounterService } from './encounter.service.js';

@Controller('facilities/:facilityId/patients/:patientId/encounters')
@UseGuards(DevelopmentContextGuard, PermissionGuard)
export class EncounterController {
  constructor(private readonly service: EncounterService) {}
  @Get() @RequirePermission('encounter.transition')
  list(@CurrentContext() ctx: RequestContext, @Param('facilityId') facilityId: string, @Param('patientId') patientId: string) { assertFacility(facilityId, ctx.facilityId); return this.service.list(ctx, requiredUuid(patientId, 'patientId')); }
  @Get(':encounterId/progress') @RequirePermission('encounter.transition')
  progress(@CurrentContext() ctx: RequestContext, @Param('facilityId') facilityId: string, @Param('patientId') patientId: string, @Param('encounterId') encounterId: string) { assertFacility(facilityId, ctx.facilityId); return this.service.progress(ctx, requiredUuid(patientId, 'patientId'), requiredUuid(encounterId, 'encounterId')); }
  @Post() @RequirePermission('encounter.create')
  create(@CurrentContext() ctx: RequestContext, @Param('facilityId') facilityId: string, @Param('patientId') patientId: string, @Headers('idempotency-key') key: string, @Body() body: any) { assertFacility(facilityId, ctx.facilityId); return this.service.create(ctx, requiredUuid(key, 'Idempotency-Key'), { ...body, patientId: requiredUuid(patientId, 'patientId') }); }
  @Post(':encounterId/transitions') @RequirePermission('encounter.transition')
  transition(@CurrentContext() ctx: RequestContext, @Param('facilityId') facilityId: string, @Param('patientId') patientId: string, @Param('encounterId') encounterId: string, @Body() body: unknown) { assertFacility(facilityId, ctx.facilityId); return this.service.transition(ctx, requiredUuid(patientId, 'patientId'), requiredUuid(encounterId, 'encounterId'), body); }
}
