-- =============================================================================
-- 08_create_analysis_view.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Create the analysis schema and the analysis.v_sales view: one row
--          per fact_sales row, labeled for analysis. Every analysis query
--          reads from this view, so the rules below live in one place.
--          - promo_type: Feature + display, Feature only, Display only,
--            TPR only, or No promo (most specific first).
--          - category, manufacturer, store_segment, holiday_name joined
--            from the dimension tables.
--          - Exclusion flags (holiday weeks, bulk-purchase outliers) used to
--            filter the baseline and lift calculations.
--
-- Note: A view stores no data. It reruns its query against clean.fact_sales
--       each time it's used, so it always reflects the current clean layer.
--
-- Before you run: 05_build_clean.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis and run the whole file
--             (pgAdmin Query Tool is fine). Safe to rerun.
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS analysis;

DROP VIEW IF EXISTS analysis.v_sales;

CREATE VIEW analysis.v_sales AS
SELECT
    f.week_end_date,
    f.store_num,
    f.upc,
    f.units,
    f.visits,
    f.spend,
    f.price,
    f.base_price,
    CASE
        WHEN f.feature AND f.display THEN 'Feature + display'
        WHEN f.feature THEN 'Feature only'
        WHEN f.display THEN 'Display only'
        WHEN f.tpr_only THEN 'TPR only'
        ELSE 'No promo'
    END AS promo_type,
    p.category,
    p.manufacturer,
    s.store_segment,
    w.holiday_name,
    (w.holiday_name IS NOT NULL) AS is_holiday,
    CASE
        WHEN f.visits > 0 AND f.units::NUMERIC / f.visits > 5 THEN TRUE
        ELSE FALSE
    END AS is_outlier,
    ROUND((f.base_price - f.price) / NULLIF(f.base_price, 0), 4) AS discount_pct
FROM clean.fact_sales f
JOIN clean.dim_product p ON f.upc = p.upc
JOIN clean.dim_store s   ON f.store_num = s.store_num
JOIN clean.dim_week w    ON f.week_end_date = w.week_end_date;

-- -----------------------------------------------------------------------------
-- Checks
-- -----------------------------------------------------------------------------

-- 1. One row per sales row. Expected: 524,950
SELECT COUNT(*) FROM analysis.v_sales;

-- 2. Bulk-purchase outliers flagged. Expected: 67 (matches 07_check_outliers.sql)
SELECT COUNT(*) FROM analysis.v_sales WHERE is_outlier;