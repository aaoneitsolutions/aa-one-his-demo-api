export type UUID = string & { readonly __brand: 'UUID' };
export type FacilityId = UUID & { readonly __facility: unique symbol };
export type PatientId = UUID & { readonly __patient: unique symbol };
export type EncounterId = UUID & { readonly __encounter: unique symbol };
export type QueueTicketId = UUID & { readonly __queueTicket: unique symbol };

