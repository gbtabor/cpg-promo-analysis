-- =============================================================================
-- 13_export_for_excel.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Build one row per promo week, joined to its baseline, for the
--          Excel workbook. Same promo-week rules as 10_lift.sql (no holidays,
--          no bulk-purchase outliers). Excel pivots then compute lift and
--          promo value from totals, so they should match 10 and 11.
--          - discount_dollars and incremental_revenue are left NULL when
--            price or base_price is missing, matching 11_promo_value.sql.
--
-- Before you run: 09_baseline.sql has been run.
--
-- How to run: 1. Run this file in pgAdmin to create the view.
--             2. Export from SQL Shell (psql), from the project folder:
--                \copy (SELECT * FROM analysis.v_promo_weeks) TO 'data/working/promo_weeks.csv' WITH (FORMAT csv, HEADER true)
-- =============================================================================

DROP VIEW IF EXISTS analysis.v_promo_weeks;

CREATE VIEW analysis.v_promo_weeks AS
SELECT
    s.week_end_date,
    s.store_num,
    s.store_segment,
    s.category,
    s.manufacturer,
    s.upc,
    s.promo_type,
    s.units,
    b.baseline_units,
    s.spend,
    s.price,
    s.base_price,
    CASE WHEN s.price IS NOT NULL AND s.base_price IS NOT NULL
         THEN s.base_price * s.units - s.spend
    END AS discount_dollars,
    CASE WHEN s.price IS NOT NULL AND s.base_price IS NOT NULL
         THEN s.spend - b.baseline_units * s.base_price
    END AS incremental_revenue
FROM analysis.v_sales s
JOIN analysis.v_baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE;
