import type { Request } from 'express';
export interface RequestContext { userId: string; facilityId: string; permissions: Set<string>; correlationId: string; mfaLevel: number; purpose?: string; }
export type ContextRequest = Request & { context: RequestContext };
