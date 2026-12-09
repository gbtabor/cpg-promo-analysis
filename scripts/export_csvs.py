"""
export_csvs.py
Project: CPG Promotion Effectiveness (dunnhumby Breakfast at the Frat)
Purpose: Read the original dunnhumby workbook and write the three CSVs that
         sql/03_load_raw.sql loads. Replaces the manual Excel export.
         - Skips each sheet's title row (headers are in row 2)
         - Drops blank rows and columns
         - Reads every value as text, so UPCs and IDs keep their exact form
         - Writes dates as ISO (YYYY-MM-DD)

Run from the project folder:  python scripts/export_csvs.py
Expected rows: store_lookup 79, products_lookup 58, transaction_data 524,950
"""
from pathlib import Path

import pandas as pd

SOURCE = Path("data/raw/breakfast_at_the_frat.xlsx")
OUT_DIR = Path("data/working")
OUT_DIR.mkdir(parents=True, exist_ok=True)

# sheet name in the workbook -> CSV file name
SHEETS = {
    "dh Store Lookup": "store_lookup.csv",
    "dh Products Lookup": "products_lookup.csv",
    "dh Transaction Data": "transaction_data.csv",
}

for sheet, file_name in SHEETS.items():
    df = pd.read_excel(SOURCE, sheet_name=sheet, header=1, dtype=str)

    # drop rows and columns that are completely empty
    df = df.dropna(how="all")
    df = df.dropna(axis=1, how="all")

    # ISO dates (only the transaction sheet has a date column)
    if "WEEK_END_DATE" in df.columns:
        df["WEEK_END_DATE"] = pd.to_datetime(df["WEEK_END_DATE"]).dt.strftime("%Y-%m-%d")

    df.to_csv(OUT_DIR / file_name, index=False)
    print(f"{file_name}: {len(df):,} rows")
