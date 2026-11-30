import type { EncounterId, FacilityId, PatientId, QueueTicketId, UUID } from './identifiers.js';
export interface RequestContext { correlationId: UUID; facilityId: FacilityId; actorId: UUID; purpose?: string; }
export interface PatientRecord { id: PatientId; facilityId: FacilityId; mrn: string; status: 'active'|'merged'|'inactive'|'deceased'; rowVersion: number; }
export interface EncounterRecord { id: EncounterId; facilityId: FacilityId; patientId: PatientId; encounterNo: string; type: 'OPD'|'ER'|'INPATIENT'|'DIAGNOSTIC'|'OTHER'; status: string; }
export interface QueueTicketRecord { id: QueueTicketId; facilityId: FacilityId; publicToken: string; patientId?: PatientId; encounterId?: EncounterId; status: string; }

