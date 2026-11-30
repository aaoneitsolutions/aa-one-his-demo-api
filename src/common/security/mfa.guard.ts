import { CanActivate, ExecutionContext, ForbiddenException, Injectable, SetMetadata } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { ContextRequest } from '../context/request-context.js';
export const REQUIRED_MFA_LEVEL='aaone.required_mfa_level';
export const RequireMfa=(level=1)=>SetMetadata(REQUIRED_MFA_LEVEL,level);
@Injectable() export class MfaGuard implements CanActivate { constructor(private readonly reflector:Reflector){} canActivate(context:ExecutionContext){const required=this.reflector.getAllAndOverride<number>(REQUIRED_MFA_LEVEL,[context.getHandler(),context.getClass()])??0;const request=context.switchToHttp().getRequest<ContextRequest>();if((request.context?.mfaLevel??0)<required)throw new ForbiddenException(`MFA level ${required} required`);return true;} }
