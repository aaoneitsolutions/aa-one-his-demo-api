import { Module } from '@nestjs/common';import { FacilityController } from './facility.controller.js';import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';import { PermissionGuard } from '../../common/permissions/permission.guard.js';
@Module({controllers:[FacilityController],providers:[DevelopmentContextGuard,PermissionGuard]}) export class FacilityModule{}
