-- =============================================================================
-- 05_build_clean.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Build the clean star schema from the raw tables:
--          dim_store, dim_product, dim_week and fact_sales.
--          - Columns renamed and converted from TEXT to real types.
--          - Primary and foreign keys enforced.
--          - Duplicate stores (17627, 4503) kept as one row each,
--            with store_segment = 'UNKNOWN' (see 04_check_raw.sql).
--          - dim_week is built from the distinct week_end_date values.
--
-- Before you run: 03_load_raw.sql has been run, and the checks in
--                 04_check_raw.sql return their expected results.
--
-- WARNING: Rerunning this file drops and rebuilds every clean table.
--
-- How to run: Connect to cpg_promo_analysis and run the whole file
--             (pgAdmin Query Tool is fine).
--
-- Expected row counts: dim_store 77, dim_product 58, dim_week 156,
--                      fact_sales 524,950
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS clean;

-- Drop in dependency order: fact_sales first, because it has foreign
-- keys pointing to the dimension tables. Dropping a dimension first
-- would fail while fact_sales still references it.
DROP TABLE IF EXISTS clean.fact_sales;
DROP TABLE IF EXISTS clean.dim_store;
DROP TABLE IF EXISTS clean.dim_product;
DROP TABLE IF EXISTS clean.dim_week;

-- -----------------------------------------------------------------------------
-- dim_store
-- -----------------------------------------------------------------------------
CREATE TABLE clean.dim_store (
    store_num INTEGER PRIMARY KEY,
    store_name TEXT,
    city TEXT,
    state CHAR(2),
    msa_code CHAR(5),
    store_segment TEXT,
    parking_spaces INTEGER,
    sales_area_sqft INTEGER,
    avg_weekly_baskets NUMERIC(10,2)
);

INSERT INTO clean.dim_store (
    store_num,
    store_name,
    city,
    state,
    msa_code,
    store_segment,
    parking_spaces,
    sales_area_sqft,
    avg_weekly_baskets
)
SELECT 
    store_id::INTEGER,
    MAX(store_name),
    MAX(address_city_name),
    MAX(address_state_prov_code),
    MAX(msa_code),
    CASE
        WHEN COUNT(DISTINCT seg_value_name) > 1 THEN 'UNKNOWN'
        ELSE MAX(seg_value_name)
    END,
    MAX(parking_space_qty)::INTEGER,
    MAX(sales_area_size_num)::INTEGER,
    MAX(avg_weekly_baskets)::NUMERIC(10,2)
FROM raw.store_lookup
GROUP BY store_id;

