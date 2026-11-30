import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { CurrentContext } from '../../common/context/context.decorator.js';
import type { RequestContext } from '../../common/context/request-context.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { assertFacility } from '../../common/http/validation.js';
import { RequirePermission } from '../../common/permissions/permission.decorator.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { AssuranceService } from './assurance.service.js';
@Controller('facilities/:facilityId/assurance') @UseGuards(DevelopmentContextGuard,PermissionGuard)
export class AssuranceController { constructor(private readonly service:AssuranceService){}
 @Post('acceptance-runs') @RequirePermission('assurance.evidence.record') start(@CurrentContext()c:RequestContext,@Param('facilityId')f:string,@Body()b:unknown){assertFacility(f,c.facilityId);return this.service.startRun(c,b);}
 @Post('acceptance-runs/:runId/complete') @RequirePermission('assurance.evidence.record') complete(@CurrentContext()c:RequestContext,@Param('facilityId')f:string,@Param('runId')r:string,@Body()b:unknown){assertFacility(f,c.facilityId);return this.service.completeRun(c,r,b);}
 @Post('acceptance-results') @RequirePermission('assurance.evidence.record') result(@CurrentContext()c:RequestContext,@Param('facilityId')f:string,@Body()b:unknown){assertFacility(f,c.facilityId);return this.service.recordResult(c,b);}
 @Post('clinical-hazards') @RequirePermission('assurance.evidence.record') hazard(@CurrentContext()c:RequestContext,@Param('facilityId')f:string,@Body()b:unknown){assertFacility(f,c.facilityId);return this.service.recordHazard(c,b);}
 @Post('release-decisions') @RequirePermission('assurance.release.decide') decide(@CurrentContext()c:RequestContext,@Param('facilityId')f:string,@Body()b:unknown){assertFacility(f,c.facilityId);return this.service.decide(c,b);}
 @Get('status') @RequirePermission('assurance.evidence.read') status(@CurrentContext()c:RequestContext,@Param('facilityId')f:string){assertFacility(f,c.facilityId);return this.service.status(c);}
}
