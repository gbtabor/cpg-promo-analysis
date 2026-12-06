-- =============================================================================
-- 05_build_clean.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Build the clean star schema from the raw tables:
--          dim_store, dim_product, holiday_calendar, dim_week and fact_sales.
--          - Columns renamed and converted from TEXT to real types.
--          - Primary and foreign keys enforced.
--          - Duplicate stores (17627, 4503) kept as one row each,
--            with store_segment = 'UNKNOWN' (see 04_check_raw.sql).
--          - holiday_calendar is a reference table of holiday dates.
--          - dim_week is built from the distinct week_end_date values;
--            a week is a holiday week if a holiday falls within it.
--
-- Before you run: 03_load_raw.sql has been run, and the checks in
--                 04_check_raw.sql return their expected results.
--
-- WARNING: Rerunning this file drops and rebuilds every clean table.
--
-- How to run: Connect to cpg_promo_analysis and run the whole file
--             (pgAdmin Query Tool is fine).
--
-- Expected row counts: dim_store 77, dim_product 58, holiday_calendar 24,
--                      dim_week 156, fact_sales 524,950
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS clean;

-- Drop in dependency order: fact_sales first, because it has foreign
-- keys pointing to the dimension tables. Dropping a dimension first
-- would fail while fact_sales still references it.
DROP TABLE IF EXISTS clean.fact_sales;
DROP TABLE IF EXISTS clean.dim_store;
DROP TABLE IF EXISTS clean.dim_product;
DROP TABLE IF EXISTS clean.holiday_calendar;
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

-- -----------------------------------------------------------------------------
-- dim_product
-- -----------------------------------------------------------------------------
CREATE TABLE clean.dim_product (
    upc TEXT PRIMARY KEY,
    description TEXT,
    manufacturer TEXT,
    category TEXT,
    sub_category TEXT,
    product_size TEXT
);

INSERT INTO clean.dim_product (
    upc,
    description,
    manufacturer,
    category,
    sub_category,
    product_size
)
SELECT
    upc,
    description,
    manufacturer,
    category,
    sub_category,
    product_size
FROM raw.products_lookup;

-- -----------------------------------------------------------------------------
-- holiday_calendar
-- Reference table of holiday dates. dim_week looks up holidays here instead
-- of hard-coding them, so adding a holiday means adding a row, not editing SQL.
-- -----------------------------------------------------------------------------
CREATE TABLE clean.holiday_calendar (
    holiday_date DATE PRIMARY KEY,
    holiday_name TEXT
);

INSERT INTO clean.holiday_calendar (holiday_date, holiday_name)
VALUES
    ('2009-02-01', 'Super Bowl'),
    ('2009-04-12', 'Easter'),
    ('2009-05-25', 'Memorial Day'),
    ('2009-07-04', 'July 4'),
    ('2009-09-07', 'Labor Day'),
    ('2009-11-26', 'Thanksgiving'),
    ('2009-12-25', 'Christmas'),
    ('2010-01-01', 'New Year''s Day'),
    ('2010-02-07', 'Super Bowl'),
    ('2010-04-04', 'Easter'),
    ('2010-05-31', 'Memorial Day'),
    ('2010-07-04', 'July 4'),
    ('2010-09-06', 'Labor Day'),
    ('2010-11-25', 'Thanksgiving'),
    ('2010-12-25', 'Christmas'),
    ('2011-01-01', 'New Year''s Day'),
    ('2011-02-06', 'Super Bowl'),
    ('2011-04-24', 'Easter'),
    ('2011-05-30', 'Memorial Day'),
    ('2011-07-04', 'July 4'),
    ('2011-09-05', 'Labor Day'),
    ('2011-11-24', 'Thanksgiving'),
    ('2011-12-25', 'Christmas'),
    ('2012-01-01', 'New Year''s Day');

-- -----------------------------------------------------------------------------
-- dim_week
-- -----------------------------------------------------------------------------
CREATE TABLE clean.dim_week (
    week_end_date DATE PRIMARY KEY,
    year INTEGER,
    month INTEGER,
    month_name TEXT,
    season TEXT,
    holiday_name TEXT
);

INSERT INTO clean.dim_week (
    week_end_date,
    year,
    month,
    month_name,
    season,
    holiday_name
)
WITH weeks AS (
    SELECT DISTINCT week_end_date::DATE AS week_end_date
    FROM raw.transaction_data
)
SELECT
    w.week_end_date,
    EXTRACT(YEAR FROM w.week_end_date)::INTEGER,
    EXTRACT(MONTH FROM w.week_end_date)::INTEGER,
    TO_CHAR(w.week_end_date, 'FMMonth'),
    CASE
        WHEN EXTRACT(MONTH FROM w.week_end_date) IN (12, 1, 2) THEN 'Winter'
        WHEN EXTRACT(MONTH FROM w.week_end_date) IN (3, 4, 5) THEN 'Spring'
        WHEN EXTRACT(MONTH FROM w.week_end_date) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END,
    h.holiday_name
FROM weeks w
LEFT JOIN clean.holiday_calendar h
    ON h.holiday_date BETWEEN w.week_end_date - 6 AND w.week_end_date;

-- -----------------------------------------------------------------------------
-- fact_sales
-- -----------------------------------------------------------------------------
CREATE TABLE clean.fact_sales (
    week_end_date DATE,
    store_num INTEGER,
    upc TEXT,
    units INTEGER,
    visits INTEGER,
    households INTEGER,
    spend NUMERIC(10,2),
    price NUMERIC(10,2),
    base_price NUMERIC(10,2),
    feature BOOLEAN,
    display BOOLEAN,
    tpr_only BOOLEAN,
    PRIMARY KEY (week_end_date, store_num, upc),
    FOREIGN KEY (week_end_date) REFERENCES clean.dim_week (week_end_date),
    FOREIGN KEY (store_num) REFERENCES clean.dim_store (store_num),
    FOREIGN KEY (upc) REFERENCES clean.dim_product (upc)
);

INSERT INTO clean.fact_sales (
    week_end_date,
    store_num,
    upc,
    units,
    visits,
    households,
    spend,
    price,
    base_price,
    feature,
    display,
    tpr_only
)
SELECT 
    week_end_date::DATE,
    store_num::INTEGER,
    upc,
    units::INTEGER,
    visits::INTEGER,
    hhs::INTEGER,
    spend::NUMERIC(10,2),
    price::NUMERIC(10,2),
    base_price::NUMERIC(10,2),
    feature::BOOLEAN,
    display::BOOLEAN,
    tpr_only::BOOLEAN
FROM raw.transaction_data;