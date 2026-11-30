import { Module } from '@nestjs/common';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { ReadinessController } from './readiness.controller.js';
import { ReadinessService } from './readiness.service.js';
@Module({controllers:[ReadinessController],providers:[ReadinessService,DevelopmentContextGuard,PermissionGuard]})
export class ReadinessModule {}
