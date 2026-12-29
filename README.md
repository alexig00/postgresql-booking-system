# PostgreSQL Booking System

A relational database backend for managing sports facility reservations, built in **PostgreSQL** and **PL/pgSQL**.

## Features
* **Schema & Integrity:** Normalized tables (`users`, `resources`, `bookings`, `booking_audit_log`) with `NUMERIC(10,2)` pricing and `TIMESTAMPTZ` scheduling.
* **No Double-Booking:** Database-level `EXCLUDE` constraint (`btree_gist` + `tstzrange`) preventing overlapping active reservations.
* **Automated Auditing:** `AFTER UPDATE` trigger logging all booking status changes automatically.
* **Transactional Logic:** Stored functions (`create_booking`, `reschedule_booking`) with automatic price calculation and ACID rollback on conflicts.
* **Performance:** Composite B-Tree index (`user_id, start_time DESC`) verified with `EXPLAIN ANALYZE` across 10,000+ test records.

## How to Run
Create a PostgreSQL database and execute the scripts in order:
1. `01_schema.sql`
2. `02_constraints_and_create_booking.sql`
3. `03_audit_trigger.sql`
4. `04_reschedule_and_benchmark.sql`
