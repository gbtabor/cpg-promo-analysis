-- =============================================================================
-- 11_promo_value.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Are promotions worth it? For each promo type, compare the cost of
--          the discount with the revenue the promotion added.
--          - discount_dollars: what shoppers would have paid at base price,
--            minus what they actually paid (SUM(base_price * units) - spend).
--          - incremental_revenue: promo-week revenue minus normal-week
--            revenue (spend - baseline_units * base_price). Positive means
--            the promotion brought in more money than a normal week, even
--            after the discount.
--          - revenue_per_discount_dollar: incremental_revenue divided by
--            discount_dollars; how much extra revenue each $1 of discount
--            brought back.
--          - Same promo-week rules as 10_lift.sql (no holidays, no
--            bulk-purchase outliers), plus rows with a missing price or
--            base price are left out (see 06_check_clean.sql, check #6).
--
-- Limitations: revenue, not profit (no product cost data). Spend is what
--              shoppers paid the store; a brand's own return depends on its
--              terms with the retailer, and features and displays usually
--              carry retailer fees not in this data. Treat as directional.
--
-- Before you run: 09_baseline.sql has been run.
--
-- How to run: Connect to cpg_promo_analysis (pgAdmin Query Tool is fine).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. Discount cost vs. incremental revenue by promo type
--    Expected: revenue_per_discount_dollar: Display only 1.85,
--              Feature + display 1.65, Feature only 1.41, TPR only 0.04
-- -----------------------------------------------------------------------------
SELECT
    s.promo_type,
    COUNT(*) AS promo_weeks,
    ROUND(SUM(s.base_price * s.units) - SUM(s.spend), 0) AS discount_dollars,
    ROUND(SUM(s.spend) - SUM(b.baseline_units * s.base_price), 0) AS incremental_revenue,
    ROUND(
        (SUM(s.spend) - SUM(b.baseline_units * s.base_price))
        / NULLIF(SUM(s.base_price * s.units) - SUM(s.spend), 0),
    2) AS revenue_per_discount_dollar
FROM analysis.v_sales s
JOIN analysis.v_baseline b
    ON s.store_num = b.store_num
   AND s.upc = b.upc
WHERE s.promo_type <> 'No promo'
  AND s.is_holiday = FALSE
  AND s.is_outlier = FALSE
  AND s.price IS NOT NULL
  AND s.base_price IS NOT NULL
GROUP BY s.promo_type
ORDER BY revenue_per_discount_dollar DESC;
