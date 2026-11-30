import { Controller, Get, Param, Query, UseGuards } from '@nestjs/common';
import { ReportsService } from './reports.service.js';
import { CurrentContext } from '../../common/context/context.decorator.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { assertFacility } from '../../common/http/validation.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
@Controller('facilities/:facilityId/reports') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class ReportsController { constructor(private readonly service:ReportsService){} @Get('summary') @RequirePermission('reports.read') summary(@CurrentContext() c:RequestContext,@Param('facilityId') f:string,@Query('from') from?:string,@Query('to') to?:string){assertFacility(f,c.facilityId);return this.service.summary(c,from,to);} @Get('patient') @RequirePermission('reports.patient.read') patient(@CurrentContext() c:RequestContext,@Param('facilityId') f:string,@Query('from') from?:string,@Query('to') to?:string){assertFacility(f,c.facilityId);return this.service.patient(c,from,to);} @Get('financial') @RequirePermission('reports.finance.read') financial(@CurrentContext() c:RequestContext,@Param('facilityId') f:string,@Query('from') from?:string,@Query('to') to?:string){assertFacility(f,c.facilityId);return this.service.financial(c,from,to);} }
