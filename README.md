# Hospital Management System — MySQL Database Project

A full-featured relational database for managing hospital operations: patients,
doctors, departments, admissions, appointments, prescriptions, lab tests,
billing, and insurance. Built to demonstrate advanced MySQL concepts —
**triggers, stored procedures, functions, views, indexing, and analytical
SQL (CTEs + window functions)** — for a real-world healthcare scenario.

## Entity Relationship Diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : employs
    DEPARTMENTS ||--o{ STAFF : employs
    DEPARTMENTS ||--o{ ROOMS : contains
    DOCTORS ||--o{ ADMISSIONS : treats
    DOCTORS ||--o{ APPOINTMENTS : conducts
    DOCTORS ||--o{ PRESCRIPTIONS : writes
    DOCTORS ||--o{ LAB_TESTS : orders
    PATIENTS ||--o{ ADMISSIONS : has
    PATIENTS ||--o{ APPOINTMENTS : books
    PATIENTS ||--o{ PRESCRIPTIONS : receives
    PATIENTS ||--o{ LAB_TESTS : undergoes
    PATIENTS ||--o{ BILLING : pays
    PATIENTS ||--o{ INSURANCE : holds
    ROOMS ||--o{ ADMISSIONS : houses
    ADMISSIONS ||--o| BILLING : generates
    APPOINTMENTS ||--o{ PRESCRIPTIONS : results_in
```

## Features

**Schema design** — 12 normalized tables covering the full patient journey
from registration through admission, treatment, billing, and discharge, with
proper foreign keys and constraints throughout.

**Triggers** — automatic room/bed occupancy management on admission and
discharge, capacity checks that block over-admission, and an audit log that
records every new patient, patient update, admission, and bill.

**Stored procedures & functions** — `sp_admit_patient`, `sp_discharge_patient`,
`sp_generate_bill`, `sp_book_appointment` (with clash detection),
`sp_get_patient_history`, plus `fn_calculate_age` and `fn_department_revenue`.

**Views** — ready-made views for active admissions, doctor workload,
department revenue, full patient history, and bed occupancy by room type.

**Indexing** — targeted indexes on frequently filtered/joined columns
(patient name/phone, doctor specialization, appointment dates, billing
status) plus a full-text index for searching lab results.

**Analytics queries** — ten portfolio-ready queries using CTEs and window
functions: monthly revenue trend with running totals, doctor ranking by
admissions per department, average length of stay, bed occupancy rate,
readmission detection, revenue share by department, and more.

## Project Structure

```
hospital-management-mysql/
├── schema/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_indexes.sql
│   ├── 04_triggers.sql
│   ├── 05_views.sql
│   └── 06_stored_procedures.sql
├── data/
│   └── sample_data.sql
├── queries/
│   └── analytics_queries.sql
└── README.md
```

## Setup

Requires MySQL 8.0+ (uses window functions, CTEs, and generated columns).

```bash
git clone https://github.com/<your-username>/hospital-management-mysql.git
cd hospital-management-mysql

mysql -u root -p < schema/01_create_database.sql
mysql -u root -p < schema/02_create_tables.sql
mysql -u root -p < schema/03_indexes.sql
mysql -u root -p < schema/04_triggers.sql
mysql -u root -p < schema/05_views.sql
mysql -u root -p < schema/06_stored_procedures.sql
mysql -u root -p < data/sample_data.sql
```

Then try the analytics queries:

```bash
mysql -u root -p hospital_management < queries/analytics_queries.sql
```

## Example Usage

```sql
-- Admit a patient
CALL sp_admit_patient(3, 5, 5, 'Pediatric Pneumonia');

-- Discharge a patient (automatically frees the room via trigger)
CALL sp_discharge_patient(8);

-- Book an appointment (rejects clashing doctor slots automatically)
CALL sp_book_appointment(1, 1, '2026-07-10', '10:00:00', 'Follow-up checkup');

-- Check current bed occupancy
SELECT * FROM vw_bed_occupancy;

-- See a patient's full medical history
CALL sp_get_patient_history(1);
```

## Tech

MySQL 8.0 · Triggers · Stored Procedures · Window Functions · CTEs · Views · Indexing

## Author

Built by Vikas as a portfolio project for Data Analyst / SDET roles.

## License

MIT — free to use and modify.
