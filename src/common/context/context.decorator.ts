import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import type { ContextRequest, RequestContext } from './request-context.js';
export const CurrentContext=createParamDecorator((_data:unknown,ctx:ExecutionContext):RequestContext=>ctx.switchToHttp().getRequest<ContextRequest>().context);
