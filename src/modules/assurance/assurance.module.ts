import { Module } from '@nestjs/common';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { AssuranceController } from './assurance.controller.js';
import { AssuranceService } from './assurance.service.js';
@Module({controllers:[AssuranceController],providers:[AssuranceService,DevelopmentContextGuard,PermissionGuard]})
export class AssuranceModule {}
