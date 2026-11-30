import { Module } from '@nestjs/common';
import { ClinicalController } from './clinical.controller.js';
import { ClinicalService } from './clinical.service.js';
import { DevelopmentContextGuard } from '../../common/context/development-context.guard.js';
import { PermissionGuard } from '../../common/permissions/permission.guard.js';
import { IdempotencyService } from '../../common/idempotency/idempotency.service.js';
import { CodingController,CodingCatalogController } from './coding.controller.js';import { CodingService } from './coding.service.js';
@Module({controllers:[ClinicalController,CodingController,CodingCatalogController],providers:[ClinicalService,CodingService,DevelopmentContextGuard,PermissionGuard,IdempotencyService]})
export class ClinicalModule{}
