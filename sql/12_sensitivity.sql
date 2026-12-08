-- =============================================================================
-- 12_sensitivity.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Check whether the analysis decisions drove the results. Each check
--          reruns lift by promo type with ONE rule changed on both sides
--          (baseline and promo weeks), everything else the same as
--          10_lift.sql. A CTE builds a one-time baseline for each variation.
--          Main result for comparison (10_lift.sql, query #1):
--          Feature + display 3.287, Feature only 1.861,
--          Display only 0.689, TPR only 0.248
--
-- Before you run: 08_create_analysis_view.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine)
--             and run each check, comparing it to the main result.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Holiday weeks included
--    Expected: Feature + display 3.145, Feature only 1.758,
--              Display only 0.706, TPR only 0.254
-- -----------------------------------------------------------------------------
WITH baseline AS (
    SELECT
        store_num,
        upc,
        ROUND(AVG(units), 2) AS baseline_units
    FROM analysis.v_sales
    WHERE promo_type = 'No promo'
      AND is_outlier = FALSE
    GROUP BY store_num, upc
    HAVING COUNT(*) >= 13
)
SELECT
    s.promo_type,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_outlier = FALSE
GROUP BY s.promo_type
ORDER BY lift DESC;


-- -----------------------------------------------------------------------------
-- 2. Bulk-purchase outliers included
--    Expected: Feature + display 3.283, Feature only 1.859,
--              Display only 0.680, TPR only 0.248
-- -----------------------------------------------------------------------------
WITH baseline AS (
    SELECT
        store_num,
        upc,
        ROUND(AVG(units), 2) AS baseline_units
    FROM analysis.v_sales
    WHERE promo_type = 'No promo'
      AND is_holiday = FALSE
    GROUP BY store_num, upc
    HAVING COUNT(*) >= 13
)
SELECT
    s.promo_type,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
GROUP BY s.promo_type
ORDER BY lift DESC;


-- -----------------------------------------------------------------------------
-- 3. Baseline minimum of 5 normal weeks instead of 13
--    Expected: Feature + display 3.285, Feature only 1.861,
--              Display only 0.669, TPR only 0.248
-- -----------------------------------------------------------------------------
WITH baseline AS (
    SELECT
        store_num,
        upc,
        ROUND(AVG(units), 2) AS baseline_units
    FROM analysis.v_sales
    WHERE promo_type = 'No promo'
      AND is_holiday = FALSE
      AND is_outlier = FALSE
    GROUP BY store_num, upc
    HAVING COUNT(*) >= 5
)
SELECT
    s.promo_type,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
GROUP BY s.promo_type
ORDER BY lift DESC;


-- -----------------------------------------------------------------------------
-- 4. Baseline minimum of 10 normal weeks instead of 13
--    Expected: Feature + display 3.287, Feature only 1.861,
--              Display only 0.689, TPR only 0.248
--    Same as the main result: the 13-week rule doesn't drive the findings.
-- -----------------------------------------------------------------------------
WITH baseline AS (
    SELECT
        store_num,
        upc,
        ROUND(AVG(units), 2) AS baseline_units
    FROM analysis.v_sales
    WHERE promo_type = 'No promo'
      AND is_holiday = FALSE
      AND is_outlier = FALSE
    GROUP BY store_num, upc
    HAVING COUNT(*) >= 10
)
SELECT
    s.promo_type,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
GROUP BY s.promo_type
ORDER BY lift DESC;
