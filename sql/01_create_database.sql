-- ===================================================================================
-- 01_create_database.sql
-- Project: CPG Promotion Effectiveness (dunnhumby's Breakfast at the Frat)
-- Purpose: Creates the project's database from scratch.
--
-- WARNING: Running this file DELETES the entire cpg_promo_analysis database,
--          including all schemas, tables, and loaded data.
--
-- How to run:
--  1. Connect to the default "postgres" database, NOT cpg_promo_analysis
--      (PostgreSQL can't drop a database while you're connected to it).
--  2. Run each statement separately (highlight the section and press F5).
--     CREATE DATABASE can't run in the same batch as the other statements.
-- ===================================================================================

DROP DATABASE IF EXISTS cpg_promo_analysis;

CREATE DATABASE cpg_promo_analysis;