import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { ContextRequest } from '../context/request-context.js';
import { REQUIRED_PERMISSION } from './permission.decorator.js';
@Injectable()
export class PermissionGuard implements CanActivate {
 constructor(private readonly reflector:Reflector){}
 canActivate(ctx:ExecutionContext):boolean { const required=this.reflector.getAllAndOverride<string>(REQUIRED_PERMISSION,[ctx.getHandler(),ctx.getClass()]); if(!required)return true; const req=ctx.switchToHttp().getRequest<ContextRequest>(); if(!req.context.permissions.has(required))throw new ForbiddenException(`Missing permission ${required}`); return true; }
}
