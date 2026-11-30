import { Module } from '@nestjs/common';
import { DatabaseModule } from './common/database/database.module.js';
import { FacilityModule } from './modules/facility/facility.module.js';
import { PatientModule } from './modules/patient/patient.module.js';
import { EncounterModule } from './modules/encounter/encounter.module.js';
import { QmsModule } from './modules/qms/qms.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { ClinicalModule } from './modules/clinical/clinical.module.js';
import { InpatientModule } from './modules/inpatient/inpatient.module.js';
import { PharmacyModule } from './modules/pharmacy/pharmacy.module.js';
import { InventoryModule } from './modules/inventory/inventory.module.js';
import { BillingModule } from './modules/billing/billing.module.js';
import { ClaimsModule } from './modules/claims/claims.module.js';
import { SharingModule } from './modules/sharing/sharing.module.js';
import { ControlModule } from './modules/control/control.module.js';
import { ResilienceModule } from './modules/resilience/resilience.module.js';
import { AssuranceModule } from './modules/assurance/assurance.module.js';
import { SecurityModule } from './modules/security/security.module.js';
import { MonitoringModule } from './modules/monitoring/monitoring.module.js';
import { OperationsModule } from './modules/operations/operations.module.js';
import { ReadinessModule } from './modules/readiness/readiness.module.js';
import { SoaModule } from './modules/soa/soa.module.js';
import { RecordsModule } from './modules/records/records.module.js';
import { ReportsModule } from './modules/reports/reports.module.js';
import { AdministrationModule } from './modules/administration/administration.module.js';
import { MasterDataModule } from './modules/master-data/master-data.module.js';

@Module({ imports: [DatabaseModule, MonitoringModule, AuthModule, FacilityModule, PatientModule, EncounterModule, QmsModule, ClinicalModule, InpatientModule, PharmacyModule, InventoryModule, BillingModule, ClaimsModule, SharingModule, ControlModule, ResilienceModule, AssuranceModule, SecurityModule, OperationsModule, ReadinessModule, SoaModule, RecordsModule, ReportsModule, AdministrationModule, MasterDataModule] })
export class AppModule {}
