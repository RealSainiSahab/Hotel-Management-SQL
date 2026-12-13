# Hotel Management SQL Project

A relational database demonstration for hotel room inventory, guests, reservations and payment analysis. It is a standalone SQL extension of a hotel management project, not a full desktop application. All data is synthetic.

## Scope

- 4 relational tables: guests, rooms, bookings and payments.
- 50 guests, 20 rooms, 100 bookings and 104 payment records.
- 30 read-only queries covering joins, aggregations, subqueries, CTEs, CASE and window functions.
- 1 reusable booking-balance view and 3 explicitly created indexes.
- 1 rollback-safe CRUD demonstration and a local validation script.

![Entity relationship diagram](ER_Diagram.png)

## Run in MySQL Workbench

Use MySQL 8.0.16 or newer. Create an empty database and select it:

```sql
CREATE DATABASE hotel_management_demo;
USE hotel_management_demo;
```

Open and execute `schema.sql`, then `sample_data.sql`, then `queries.sql`. Run `crud_demo.sql` separately; the transaction rolls back the temporary changes. Do not rerun the schema or seed files against an already populated database. Use a fresh database if you want to start again.

## Run a local smoke test without installing MySQL

From this directory, with Python 3 installed:

```bash
python validate.py
```

The test uses an in-memory SQLite database with foreign keys enabled. It checks record counts, foreign keys, date/night consistency, executes all 30 queries, checks for reservation overlaps and payment anomalies, and runs the CRUD transaction. `query_preview.csv` contains the result row counts and first two rows for each query. The portable SQL was tested on SQLite, not on a MySQL server; verify the MySQL run separately before claiming MySQL execution.

## Business logic

Bookings use half-open date intervals: check-in is inclusive, checkout is exclusive. Two active reservations overlap if existing check-in < requested checkout and existing checkout > requested check-in. Cancelled reservations do not block availability. Booked rates are stored separately from current room rates to preserve historical prices. Payments can be split across multiple rows; the balance view aggregates them before calculating the amount due. Booked value and cash collected are different measures. The January occupancy example assumes all included stays fall within that month; production reporting must account for partial overlaps with the reporting period.

## Limitations

This is a learning/demo database, not a production booking service. It detects overlaps but does not enforce cross-row overlap prevention, does not implement refunds, login/authorization or concurrent booking transactions, and stores nights explicitly (validated against dates in the smoke test). The seed data is synthetic; no business performance improvement is claimed. Review, run and understand the code before presenting it as your own project work. See `INTERVIEW_GUIDE.md` for explanations and practice questions.
