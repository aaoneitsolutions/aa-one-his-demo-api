import { Module } from '@nestjs/common';
import { ReportsController } from './reports.controller.js';
import { ReportsService } from './reports.service.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
@Module({controllers:[ReportsController],providers:[ReportsService,DevelopmentContextGuard,PermissionGuard]})
export class ReportsModule {}
