-- =============================================================================
-- 03_load_raw.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Load the three exported CSVs from data/working/ into the
--          raw tables. Each table is truncated first, so this file can be
--          rerun without doubling the rows.
--
-- Before you run:
--   - 01_create_database.sql and 02_create_raw_tables.sql have been run.
--   - The three CSVs are exported to data/working/ (title row removed,
--     dates formatted yyyy-mm-dd, no blank rows or extra columns).
--
-- How to run (psql, NOT the pgAdmin Query Tool; \copy is a psql command):
--   1. Open "SQL Shell (psql)" from Windows search.
--   2. Press Enter through Server/Port/Username; at Database, type
--      cpg_promo_analysis; then enter your password.
--   3. Move to the project folder so the relative paths work:
--        \cd 'C:/Users/b_tab/dev/cpg-promo-analysis'
--   4. Run this file:
--        \i sql/03_load_raw.sql
--
-- Expected row counts: store_lookup 79, products_lookup 58,
--                      transaction_data 524,950
-- =============================================================================

-- Source: store_lookup.csv (79 rows expected; 77 unique stores, deduplicated in the clean layer)
TRUNCATE raw.store_lookup;
\copy raw.store_lookup FROM 'data/working/store_lookup.csv' WITH (FORMAT csv, HEADER true)

-- Source: products_lookup.csv (58 rows expected)
TRUNCATE raw.products_lookup;
\copy raw.products_lookup FROM 'data/working/products_lookup.csv' WITH (FORMAT csv, HEADER true)

-- Source: transaction_data.csv (524,950 rows expected)
TRUNCATE raw.transaction_data;
\copy raw.transaction_data FROM 'data/working/transaction_data.csv' WITH (FORMAT csv, HEADER true)
