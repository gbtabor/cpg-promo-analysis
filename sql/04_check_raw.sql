-- =============================================================================
-- 04_check_raw.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Data-quality checks on the raw tables before building the clean
--          layer. Confirms primary keys are unique and foreign keys have
--          no orphans, so the keys in the clean tables will hold.
--
-- Before you run: 03_load_raw.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine)
--             and run each check, comparing it to the expected result.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Duplicate check: transaction key (week + store + upc)
--    Expected: 0 rows
-- -----------------------------------------------------------------------------
SELECT week_end_date, store_num, upc, COUNT(*)
FROM raw.transaction_data
GROUP BY week_end_date, store_num, upc
HAVING COUNT(*) > 1;


-- -----------------------------------------------------------------------------
-- 2. Duplicate check: store key
--    Expected: 2 rows (17627 Flower Mound, 4503 Rockwall), each listed twice
--    with different segments. Handled in the clean layer (segment = UNKNOWN).
-- -----------------------------------------------------------------------------
SELECT store_id, COUNT(*)
FROM raw.store_lookup
GROUP BY store_id
HAVING COUNT(*) > 1;


-- -----------------------------------------------------------------------------
-- 3. Duplicate check: product key
--    Expected: 0 rows
-- -----------------------------------------------------------------------------
SELECT upc, COUNT(*)
FROM raw.products_lookup
GROUP BY upc
HAVING COUNT(*) > 1;


-- -----------------------------------------------------------------------------
-- 4. Orphan check: store numbers in transactions missing from store_lookup
--    Expected: 0 rows
-- -----------------------------------------------------------------------------
SELECT DISTINCT t.store_num
FROM raw.transaction_data t
LEFT JOIN raw.store_lookup s
    ON t.store_num = s.store_id
WHERE s.store_id IS NULL;


-- -----------------------------------------------------------------------------
-- 5. Orphan check: UPCs in transactions missing from products_lookup
--    Expected: 0 rows
-- -----------------------------------------------------------------------------
SELECT DISTINCT t.upc
FROM raw.transaction_data t
LEFT JOIN raw.products_lookup p
    ON t.upc = p.upc
WHERE p.upc IS NULL;