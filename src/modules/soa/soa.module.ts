import{Module}from'@nestjs/common';import{DevelopmentContextGuard}from'../../common/context/development-context.guard.js';import{PermissionGuard}from'../../common/permissions/permission.guard.js';import{SoaController}from'./soa.controller.js';import{SoaService}from'./soa.service.js';import{SoaPresentationService}from'./soa-presentation.service.js';
import{IdempotencyService}from'../../common/idempotency/idempotency.service.js';
@Module({controllers:[SoaController],providers:[SoaService,SoaPresentationService,DevelopmentContextGuard,PermissionGuard,IdempotencyService]})export class SoaModule{}
