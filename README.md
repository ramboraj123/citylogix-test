# Citylogix Backend Engineer Technical Assessment

## Overview
This repository contains the database schema, sample data, and minimal Node.js/Express API implementation for the Citylogix backend technical test. The focus is on designing an efficient PostgreSQL schema for assets, inspections, and work orders, along with raw SQL queries and indexing optimizations.

---

## Schema Design

### Tables and Relationships

- **assets**: Represents physical or virtual assets such as hydrants, street lights, valves, etc.
- **inspections**: Records periodic inspections of each asset, including inspection results.
- **work_orders**: Represents work orders linked to inspections and assets, describing maintenance or fixes done.

### Relationships:

- One-to-many: An asset can have multiple inspections.
- One-to-many: An asset can have multiple work orders.
- Optional link: A work order can be linked to one inspection (if applicable).

### Primary Keys and Data Types

- All primary keys use UUIDs (with `uuid_generate_v4()` default) for scalability and uniqueness across distributed systems.
- Timestamps are stored with time zone awareness (`TIMESTAMPTZ`) for accurate time tracking.
- Flexible metadata stored as `JSONB` to allow extensibility without altering schema frequently.

### Constraints

- Foreign keys enforce relational integrity (`asset_id` on inspections and work_orders; `inspection_id` on work_orders).
- CHECK constraints validate enumerated status values (`pass|fail|warning` for inspections, `open|in_progress|closed|cancelled` for work orders).
- Unique constraints and not-null column definitions help maintain data correctness and prevent duplicates.

---

## Indexing Justification

Efficient access and query performance were critical, so indexes were created thoughtfully:

- **Composite indexes on `(asset_id, performed_at DESC)`** in inspections speed up queries filtered by asset and ordered by most recent inspection date, essential for fetching latest inspections quickly.
- **Partial index on failed inspections:** `idx_inspections_failed_asset_performed_at` covers queries focused on failed inspection counts within time ranges, reducing scan costs by limiting index size to relevant rows.
- Indexes on **status and performed_at** enable efficient filtering by status and date.
- Similar indexes on **work_orders (asset_id, created_at DESC)** speed up queries for latest work orders related to assets.
- Indexes on asset attributes like **asset_type** and **city_district** improve filtering and aggregation queries by those columns (e.g., computing averages grouped by city district).

This indexing strategy balances read performance optimization (important for the inspection and work order queries) and acceptable write overhead.


---

## Project Files Explanation

- **01_schema.sql**  
  Defines the full database schema for `assets`, `inspections`, and `work_orders` tables including constraints, primary and foreign keys, and indexes.

- **02_sample_data.sql**  
  Contains deterministic sample data inserts for assets, inspections, and work orders with valid UUIDs and relationships, ensuring the database can be populated to test all queries.

- **03_queries.sql**  
  Includes the four required SQL queries:  
  a) Latest inspection per asset  
  b) Assets with more than two failed inspections in last 6 months  
  c) Top 5 assets by recent work orders plus last order date  
  d) Average inspection score for a given asset type by city district

These files are structured to be loaded and executed in order to setup the database, populate it with sample data, and allow easy verification of required queries.

---

---

## Setup and Usage Instructions

### Prerequisites

- Docker and Docker Compose installed
- Optional: pgAdmin for database management and query testing

### Starting the Environment

1. Clone this repository.
2. Run the following command to start PostgreSQL and pgAdmin containers: docker-compose up -d
3. Access pgAdmin at [http://localhost:5050](http://localhost:5050), login with:
- Email: `admin@citylogix.com`
- Password: `admin`
4. Register a new server in pgAdmin with:
- Name: `citylogix_db`
- Hostname/address: `localhost`
- Port: `5432`
- Maintenance database: `citylogix`
- Username: `postgres`
- Password: `postgres`

### Database Initialization

- The schema and sample data files are executed automatically on first container startup through mounted SQL scripts located at `/docker-entrypoint-initdb.d`.
- If you update SQL scripts, remember to remove the existing Docker volume to reinitialize the database:
docker-compose down -v docker-compose up -d


---

## Summary

This submission emphasizes maintainability, data integrity, and query performance through:

- Clear table separation and relationships
- UUID primary keys for global uniqueness
- Strategic indexing to speed complex queries while balancing write cost
- Use of JSONB for extensible metadata fields
- Proper constraints to maintain data quality

Please inspect the schema and queries using pgAdmin as described above. The Node.js/Express API implementation is available in the `/backend` folder.

---

Thank you for reviewing this assessment. Feel free to reach out with any questions.

