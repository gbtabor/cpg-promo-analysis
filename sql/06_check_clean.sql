-- =============================================================================
-- 06_check_clean.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Verify the clean layer built correctly: row counts, the
--          duplicate-store fix, holiday weeks, and that no units were lost
--          converting from raw to clean.
--
-- Before you run: 05_build_clean.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine)
--             and run each check, comparing it to the expected result.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Row counts
--    Expected: dim_store 77, dim_product 58, holiday_calendar 24,
--              dim_week 156, fact_sales 524,950
-- -----------------------------------------------------------------------------
SELECT 'dim_store' AS table_name, COUNT(*) FROM clean.dim_store
UNION ALL
SELECT 'dim_product', COUNT(*) FROM clean.dim_product
UNION ALL
SELECT 'holiday_calendar', COUNT(*) FROM clean.holiday_calendar
UNION ALL
SELECT 'dim_week', COUNT(*) FROM clean.dim_week
UNION ALL
SELECT 'fact_sales', COUNT(*) FROM clean.fact_sales;


-- -----------------------------------------------------------------------------
-- 2. Duplicate-store fix
--    Expected: 2 rows (17627 Flower Mound, 4503 Rockwall), segment UNKNOWN
-- -----------------------------------------------------------------------------
SELECT *
FROM clean.dim_store
WHERE store_segment = 'UNKNOWN';


-- -----------------------------------------------------------------------------
-- 3. Holiday weeks
--    Expected: 24 rows, one per holiday
-- -----------------------------------------------------------------------------
SELECT *
FROM clean.dim_week
WHERE holiday_name IS NOT NULL
ORDER BY week_end_date;


-- -----------------------------------------------------------------------------
-- 4. No units lost from raw to clean
--    Expected: raw_units = clean_units
-- -----------------------------------------------------------------------------
SELECT
    (SELECT SUM(units::INTEGER) FROM raw.transaction_data) AS raw_units,
    (SELECT SUM(units) FROM clean.fact_sales) AS clean_units;


-- -----------------------------------------------------------------------------
-- 5. Promo flag combinations
--    Expected: 5 groups totaling 524,950 (no promo 375,564; TPR only 70,734;
--              display only 34,401; feature + display 23,414;
--              feature only 20,837)
-- -----------------------------------------------------------------------------
SELECT feature, display, tpr_only, COUNT(*)
FROM clean.fact_sales
GROUP BY feature, display, tpr_only
ORDER BY COUNT(*) DESC;