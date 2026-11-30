# Controlled Data Migration Protocol

Status: proposed protocol. No real patient data migration is authorized or evidenced by this package.

Inventory the source, lawful basis, owner, retention obligations, data quality and approved scope. Version every source-to-target mapping and terminology dependency. Rehearse with synthetic data first. Preserve provenance, rejection reasons and immutable evidence; never silently coerce invalid clinical, identity, financial or consent values.

Reconcile source totals into accepted plus rejected totals and require target totals to equal accepted totals. Perform targeted semantic checks for identities, encounters, allergies, medications, diagnostics, signed notes, coding versions, balances, consents and facility ownership. Independent approval, explicit real-data authorization and a tested rollback/archive strategy are required before real-data execution.
