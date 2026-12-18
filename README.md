# Hospital operations and billing analysis

**[Vikas Pawar](https://github.com/VikasPawar9045) · MySQL 8 · Simulated data as of 2 July 2026**

How much of the billed amount comes from invoices marked as fully paid? I linked bills to admissions and departments, then compared the results with bed occupancy and appointment activity.

[Analysis queries](queries/analytics_queries.sql) · [Reporting views](schema/05_views.sql) · [Sample data](data/sample_data.sql)

## What the bills show

| Issue month | Bills | Invoice value | Value of fully paid invoices |
|---|---:|---:|---:|
| May 2026 | 2 | ₹68,300 | ₹68,300 |
| June 2026 | 3 | ₹42,900 | ₹0 |
| **Total** | **5** | **₹1,11,200** | **₹68,300** |

Two June invoices were pending and one ₹12,300 invoice was partially paid. The sample records payment status only. To calculate the exact balance or cash received by month, I would need instalment amounts and payment dates.

## Operations checks

- **Occupancy** · Four of 26 beds were occupied. ICU and private rooms each used one of four beds. General rooms used two of 12. Query 11 compares each room counter with its active stays and should return zero rows.
- **Length of stay** · Query 3 uses the three completed stays. Four open stays remain separate, keeping the result stable on later runs.
- **Readmissions** · Query 5 checks for a new admission within 30 days after discharge. The sample has none.
- **Appointments** · Three of eight bookings have a recorded outcome. Query 10 excludes scheduled visits from the rate and leaves it blank for doctors without a closed booking.

## How the model works

Each admission connects a patient, doctor and room. The report assigns each linked bill to the admitting doctor’s department. The workload view aggregates admissions and appointments separately to avoid counting visits more than once.

A trigger checks capacity and maintenance status before admission. A discharge releases one bed. I tested the sequence in a two-bed room, including a repeated discharge, and checked that the counter returned to its starting value after rollback.

## Run in MySQL Workbench

Use a local MySQL 8.0.16+ development instance with permission to create databases, tables, indexes, triggers, views and routines. If `hospital_management` already exists, use a fresh name throughout the scripts. Run each file in full once, in this order.

1. [Create the database](schema/01_create_database.sql)
2. [Create the 12 tables](schema/02_create_tables.sql)
3. [Create indexes](schema/03_indexes.sql)
4. [Install admission and audit triggers](schema/04_triggers.sql)
5. [Build the reporting views](schema/05_views.sql)
6. [Create the procedures and functions](schema/06_stored_procedures.sql)
7. [Load the sample records](data/sample_data.sql)
8. [Run the 11 reports and checks](queries/analytics_queries.sql)

I verified the sample on MySQL 8.0.46. These checks should return 4 active stays, 26 beds and ₹68,300 in fully paid bills.

```sql
SELECT COUNT(*) AS active_stays FROM vw_active_admissions;
SELECT SUM(total_beds) AS total_beds FROM vw_bed_occupancy;
SELECT SUM(total_revenue) AS fully_paid_inr FROM vw_department_revenue;
```

This project uses fictional records for analytics practice. [MIT licence](LICENSE)
