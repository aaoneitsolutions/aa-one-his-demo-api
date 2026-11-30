# Capacity and Service-Level Baseline

No production SLO or capacity claim is established yet. Proposed pilot indicators are availability, 5xx rate, average and percentile latency, database pool utilization/waiting, PostgreSQL availability/replication lag, storage utilization, backup age, restore success, queue depth and critical workflow completion.

Before pilot, measure representative synthetic workloads on target hardware, approve peak concurrency and growth assumptions, set alert thresholds from evidence, define maintenance windows and error budgets, and verify dashboards/notifications during exercises. Average latency alone is insufficient; percentile histograms are planned after selection of the production metrics library.
