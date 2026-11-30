import { Controller, Get, Param, UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { assertFacility } from '../../common/http/validation.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { ReadinessService } from './readiness.service.js';

@Controller('facilities/:facilityId')
@UseGuards(DevelopmentContextGuard, PermissionGuard)
export class ReadinessController {
  constructor(private readonly service: ReadinessService) {}
  private check(facilityId:string, context:RequestContext){ assertFacility(facilityId, context.facilityId); }
  @Get('billing/soa/readiness') @RequirePermission('billing.soa.read') soa(@CurrentContext() c:RequestContext,@Param('facilityId') f:string){this.check(f,c);return this.service.status(c,'soa');}
  @Get('yakap/readiness') @RequirePermission('yakap.certification.read') yakap(@CurrentContext() c:RequestContext,@Param('facilityId') f:string){this.check(f,c);return this.service.status(c,'yakap');}
  @Get('fhsis/readiness') @RequirePermission('fhsis.indicator.read') fhsis(@CurrentContext() c:RequestContext,@Param('facilityId') f:string){this.check(f,c);return this.service.status(c,'fhsis');}
  @Get('telemedicine/readiness') @RequirePermission('telemedicine.appointment.read') telemedicine(@CurrentContext() c:RequestContext,@Param('facilityId') f:string){this.check(f,c);return this.service.status(c,'telemedicine');}
  @Get('interoperability/readiness') @RequirePermission('interop.connection.read') interoperability(@CurrentContext() c:RequestContext,@Param('facilityId') f:string){this.check(f,c);return this.service.status(c,'interoperability');}
}
