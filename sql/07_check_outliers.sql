-- =============================================================================
-- 07_check_outliers.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Outlier checks on clean.fact_sales before building the baseline:
--          zero-sales rows, missing weeks, units per visit, and visits per
--          household. Defines the bulk-purchase outlier rule
--          (more than 5 units per visit) used in the baseline and lift.
--
-- Before you run: 05_build_clean.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine)
--             and run each check, comparing it to the expected result.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Zero-sales rows
--    Expected: 5. All five are among the 23 rows missing a price
--    (see 06_check_clean.sql, check #6).
-- -----------------------------------------------------------------------------
SELECT COUNT(*)
FROM clean.fact_sales
WHERE units = 0;


-- -----------------------------------------------------------------------------
-- 2. Store-product pairs that appear in the data
--    Expected: 3,909 of a possible 4,466 (77 stores x 58 products).
--    Weeks with no sales have no row rather than a 0, so about 14% of weeks
--    are missing within these pairs.
-- -----------------------------------------------------------------------------
SELECT COUNT(DISTINCT (store_num, upc))
FROM clean.fact_sales;


-- -----------------------------------------------------------------------------
-- 3. Units per visit: average and maximum
--    Expected: average 1.12, max 25.50
-- -----------------------------------------------------------------------------
SELECT
    ROUND(MAX(units::NUMERIC / visits), 2) AS max_units_per_visit,
    ROUND(AVG(units::NUMERIC / visits), 2) AS avg_units_per_visit
FROM clean.fact_sales
WHERE visits > 0;


-- -----------------------------------------------------------------------------
-- 4. Top 10 rows by units per visit, with promo flags
--    Expected: 7 of the top 10 are store 13827, PL Mini Twist Pretzels
--    (1111009477), mostly non-promo weeks in Sept-Dec 2010 (bulk buyer).
-- -----------------------------------------------------------------------------
SELECT
    week_end_date,
    store_num,
    upc,
    units,
    visits,
    ROUND(units::NUMERIC / visits, 2) AS units_per_visit,
    feature,
    display,
    tpr_only
FROM clean.fact_sales
WHERE visits > 0
ORDER BY units_per_visit DESC
LIMIT 10;


-- -----------------------------------------------------------------------------
-- 5. 99.9th percentile of units per visit
--    Expected: 3. Supports the outlier cutoff of 5 as conservative.
-- -----------------------------------------------------------------------------
SELECT PERCENTILE_CONT(0.999) WITHIN GROUP (ORDER BY units::NUMERIC / visits)
FROM clean.fact_sales
WHERE visits > 0;


-- -----------------------------------------------------------------------------
-- 6. Bulk-purchase outliers: more than 5 units per visit
--    Expected: 67 rows (0.013%). Kept in fact_sales; excluded from baseline
--    and lift calculations.
-- -----------------------------------------------------------------------------
SELECT COUNT(*)
FROM clean.fact_sales
WHERE visits > 0
  AND units::NUMERIC / visits > 5;


-- -----------------------------------------------------------------------------
-- 7. Visits per household: average and maximum
--    Expected: average 1.02, max 20.00
-- -----------------------------------------------------------------------------
SELECT
    ROUND(MAX(visits::NUMERIC / households), 2) AS max_visits_per_household,
    ROUND(AVG(visits::NUMERIC / households), 2) AS avg_visits_per_household
FROM clean.fact_sales
WHERE households > 0;


-- -----------------------------------------------------------------------------
-- 8. Unusual visits per household: more than 3
--    Expected: 293 rows (0.056%). Documented but not excluded; baseline and
--    lift use units, not visits or households.
-- -----------------------------------------------------------------------------
SELECT COUNT(*)
FROM clean.fact_sales
WHERE households > 0
  AND visits::NUMERIC / households > 3;