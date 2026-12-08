-- =============================================================================
-- 09_baseline.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Create analysis.v_baseline: normal weekly unit sales for each
--          store-product pair, used as the comparison point for lift.
--          - Normal weeks only: promo_type = 'No promo', not a holiday week,
--            not a bulk-purchase outlier (see 08_create_analysis_view.sql).
--          - Weeks with no sales record are not filled in as zero, so
--            baseline and promo weeks are measured the same way.
--          - Requires at least 13 normal weeks (one retail quarter);
--            pairs with fewer are left out.
--
-- Limitation: averages normal weeks across all seasons; a seasonal or
--             rolling baseline is future work.
--
-- Before you run: 08_create_analysis_view.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis and run the whole file.
-- =============================================================================

DROP VIEW IF EXISTS analysis.v_baseline;

CREATE VIEW analysis.v_baseline AS
SELECT
    store_num,
    upc,
    ROUND(AVG(units), 2) AS baseline_units,
    COUNT(*) AS baseline_weeks
FROM analysis.v_sales
WHERE promo_type = 'No promo'
  AND is_holiday = FALSE
  AND is_outlier = FALSE
GROUP BY store_num, upc
HAVING COUNT(*) >= 13;

-- -----------------------------------------------------------------------------
-- Checks
-- -----------------------------------------------------------------------------

-- 1. Store-product pairs with a baseline. Expected: 3,815
--    (3,904 with any normal week, minus 89 with fewer than 13)
SELECT COUNT(*) FROM analysis.v_baseline;