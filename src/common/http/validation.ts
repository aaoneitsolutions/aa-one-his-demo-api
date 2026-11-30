import { BadRequestException, ForbiddenException } from '@nestjs/common';
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
export function requiredString(value:unknown,name:string,max=200):string { if(typeof value!=='string'||!value.trim()||value.length>max)throw new BadRequestException(`${name} is required and must be at most ${max} characters`);return value.trim(); }
export function optionalUuid(value:unknown,name:string):string|undefined { if(value===undefined||value===null||value==='')return undefined;if(typeof value!=='string'||!UUID.test(value))throw new BadRequestException(`${name} must be a UUID`);return value; }
export function requiredUuid(value:unknown,name:string):string { const v=optionalUuid(value,name);if(!v)throw new BadRequestException(`${name} is required`);return v; }
export function assertFacility(routeFacilityId:string,contextFacilityId:string):void { requiredUuid(routeFacilityId,'facilityId'); if(routeFacilityId!==contextFacilityId)throw new ForbiddenException('Route facility does not match authenticated facility context'); }
