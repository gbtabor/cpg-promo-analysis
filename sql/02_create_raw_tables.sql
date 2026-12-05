-- =============================================================================
-- 02_create_raw_tables.sql
-- Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
-- Purpose: Create the raw schema and three raw tables that mirror
--          the source Excel sheets exactly.
--          - Column names match the source (lowercased).
--          - All columns are TEXT so nothing is rejected on load.
--          - No primary/foreign keys; those are enforced in the clean layer.
--
-- Note: This file only creates EMPTY tables. Data is loaded in the next step.
--
-- WARNING: Rerunning this file drops the raw tables and deletes any
--          data already loaded into them. Reload the data afterward.
--
-- How to run:
--   Connect to the cpg_promo_analysis database and run the whole file.
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS raw;

-- Source: "dh Store Lookup" sheet (79 rows expected; 77 unique stores, deduplicated in the clean layer)
DROP TABLE IF EXISTS raw.store_lookup;

CREATE TABLE raw.store_lookup (
    store_id TEXT,
    store_name TEXT,
    address_city_name TEXT,
    address_state_prov_code TEXT,
    msa_code TEXT,
    seg_value_name TEXT,
    parking_space_qty TEXT,
    sales_area_size_num TEXT,
    avg_weekly_baskets TEXT
);

-- Source: "dh Products Lookup" sheet (58 rows expected)
DROP TABLE IF EXISTS raw.products_lookup;

CREATE TABLE raw.products_lookup (
    upc TEXT,
    description TEXT,
    manufacturer TEXT,
    category TEXT,
    sub_category TEXT,
    product_size TEXT
);

-- Source: "dh Transaction Data" sheet (524,950 rows expected)
DROP TABLE IF EXISTS raw.transaction_data;

CREATE TABLE raw.transaction_data (
    week_end_date TEXT,
    store_num TEXT,
    upc TEXT,
    units TEXT,
    visits TEXT,
    hhs TEXT,
    spend TEXT,
    price TEXT,
    base_price TEXT,
    feature TEXT,
    display TEXT,
    tpr_only TEXT
);