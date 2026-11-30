# PSGC Q3 2026 import evidence

The registration address master data was loaded from the attached PSA publication workbook:

- `PSGC-3Q-2026-Publication-Datafile.xlsx` — normalized import source.
- `PSGC-3Q-2026-National-and-Provincial-Summary.xlsx` — summary cross-check.

The active database version is `PSGC-Q3-2026`. Imported records are:

| Level | Records |
|---|---:|
| Regions | 18 |
| Provinces | 82 |
| Cities/municipalities | 1,642 |
| Barangays | 42,010 |

The PSA summary separately reports 1,493 municipalities and 149 cities (33 highly urbanized and 116 other cities); the application stores both under the `CITY_MUNICIPALITY` level for a single cascading selector.

Source: [Philippine Statistics Authority PSGC](https://psa.gov.ph/classification/psgc). This is reference master data only; production use requires controlled refresh, reconciliation, and approval.
