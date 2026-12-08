-- =============================================================================
-- 10_lift.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Measure lift by promo type, and broken down by category and
--          by store segment: how many more units sell in promo weeks than
--          in a normal week for the same store and product.
--          - Promo weeks: any promo_type except 'No promo', excluding
--            holiday weeks and bulk-purchase outliers (same rules as the
--            baseline, so both sides are measured alike).
--          - Each promo week is compared with its store-product baseline
--            from analysis.v_baseline.
--          - Lift = SUM(promo units) / SUM(baseline units) - 1. Totals are
--            used instead of averaging each week's percentage, so
--            low-volume items (e.g. mouthwash at ~1 unit a week) don't
--            dominate the result.
--
-- Before you run: 09_baseline.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Lift by promo type
--    Expected: Feature + display 3.287, Feature only 1.861,
--              Display only 0.689, TPR only 0.248
-- -----------------------------------------------------------------------------
SELECT
    s.promo_type,
    COUNT(*) AS promo_weeks,
    SUM(s.units) AS promo_units,
    ROUND(SUM(b.baseline_units), 0) AS baseline_units,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN analysis.v_baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
GROUP BY s.promo_type
ORDER BY lift DESC;

-- -----------------------------------------------------------------------------
-- 2. Lift by category and promo type
--    Expected: 16 rows (4 categories x 4 promo types)
-- -----------------------------------------------------------------------------
SELECT
    s.category,
    s.promo_type,
    COUNT(*) AS promo_weeks,
    SUM(s.units) AS promo_units,
    ROUND(SUM(b.baseline_units), 0) AS baseline_units,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN analysis.v_baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
GROUP BY s.promo_type, s.category
ORDER BY s.category, lift DESC;

-- -----------------------------------------------------------------------------
-- 3. Lift by store segment and promo type
--    Excludes the 2 stores with segment UNKNOWN (17627, 4503).
--    Expected: 12 rows (3 segments x 4 promo types)
-- -----------------------------------------------------------------------------
SELECT
    s.store_segment,
    s.promo_type,
    COUNT(*) AS promo_weeks,
    SUM(s.units) AS promo_units,
    ROUND(SUM(b.baseline_units), 0) AS baseline_units,
    ROUND(SUM(s.units) / SUM(b.baseline_units) - 1, 3) AS lift
FROM analysis.v_sales s
JOIN analysis.v_baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
  AND s.store_segment <> 'UNKNOWN'
GROUP BY s.promo_type, s.store_segment
ORDER BY s.store_segment, lift DESC;
