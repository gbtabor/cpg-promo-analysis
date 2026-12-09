# CPG Promotion Effectiveness: Breakfast at the Frat

Which in-store promotions actually sell extra product, where do they work best, and do they pay for themselves?

This project analyzes 156 weeks of retail sales data (dunnhumby's *Breakfast at the Frat*) the way a category or revenue-management analyst at a food or consumer-goods company would: build a clean data model, measure promotion lift against a normal-week baseline, test whether the results hold up, and turn them into recommendations.

**Tools:** PostgreSQL (data model and analysis), Python/pandas (data export), Excel (pivot tables, XLOOKUP, SUMIFS, Power Query), Power BI (DAX measures, dashboard connected directly to PostgreSQL)

![Power BI dashboard](docs/images/powerbi_dashboard.png)

---

## Key findings

**1. The ad drives the lift, not the price cut.** Compared with a normal week, unit sales rose:

| Promo type | Store-product promo weeks | Lift vs. normal week | Avg. discount |
|---|---:|---:|---:|
| Feature + display | 19,865 | **+329%** | 25.6% |
| Feature only (circular ad) | 17,542 | **+186%** | 23.3% |
| Display only | 28,715 | **+69%** | 11.5% |
| TPR only (shelf price cut) | 59,147 | **+25%** | 21.7% |

A store-product promo week is one product at one store in one promotion week, so the counts are far larger than the 156 calendar weeks. Feature-only and price-cut-only promotions have nearly the same discount (about 22 to 23%), but feature lift is about 7 times higher. Overall, promotions roughly doubled unit sales (+102%).

**2. The ranking holds in every category, but categories respond differently.** Cold cereal responds most to feature + display (+367%). Frozen pizza responds best to lighter promotions (display +156%, price cut +58%). Bag snacks responds least to everything: it ran 12,241 display-only weeks, far more than any other category, yet had the lowest display lift (+37%), which suggests promotion fatigue.

**3. Store segment matters less than it first appears.** The ranking holds in Mainstream, Value and Upscale stores. Value stores show the highest overall lift (+127% vs. +82% for Upscale), but **within each category, Value stores perform close to average** (for example, frozen pizza display: +155% in Value stores vs. +156% across all stores). Most of the Value-store advantage comes from *which categories* they promote, a mix effect. Upscale stores, by contrast, stay below average even within categories (cold cereal feature + display: +281% vs. +367%).

**4. Shelf price cuts alone barely pay back the discount.**

| Promo type | Discount given | Extra revenue | Extra revenue per $1 of discount |
|---|---:|---:|---:|
| Display only | $413,855 | $764,880 | **$1.85** |
| Feature + display | $1,376,737 | $2,275,659 | **$1.65** |
| Feature only | $625,540 | $884,051 | **$1.41** |
| TPR only | $672,928 | $28,411 | **$0.04** |

A price cut alone brings about 25% more units at about 22% off, so the discount nearly cancels the extra volume. Feature + display adds the most revenue in total; displays return the most per dollar.

## Recommendations

1. **Shift money away from shelf-price-cut-only (TPR) promotions.** They return 4 cents of extra revenue per dollar of discount.
2. **Lead with feature + display for volume growth. Where the budget is tight, use displays in the categories that respond to them** (frozen pizza +156%, cold cereal +145%).
3. **Cut back bag snack displays.** They run more often than any other category's displays and return the least.

## How the analysis holds up

The ranking of promo types never changed under any of these checks (`sql/12_sensitivity.sql`):

| Variation | Feature + display | Feature only | Display only | TPR only |
|---|---:|---:|---:|---:|
| Main result | 3.287 | 1.861 | 0.689 | 0.248 |
| Holiday weeks included | 3.145 | 1.758 | 0.706 | 0.254 |
| Bulk-purchase outliers included | 3.283 | 1.859 | 0.680 | 0.248 |
| 5-week baseline minimum | 3.285 | 1.861 | 0.669 | 0.248 |
| 10-week baseline minimum | 3.287 | 1.861 | 0.689 | 0.248 |

Including holiday weeks lowers feature-driven lift, because holiday spikes inflate the baseline. That is why holidays are excluded from the main result. Every number in the Excel workbook and the Power BI dashboard was checked against the SQL results and matches.

---

## Method

**Lift** = total units in promo weeks ÷ total baseline units for the same store-product pairs − 1.

**Baseline** = a store-product pair's average weekly units in *normal* weeks: no promotion, not a holiday week, not a bulk-purchase outlier, with at least 13 such weeks (one retail quarter). 3,815 of 3,909 store-product pairs qualify.

Lift is calculated from totals, not by averaging row-level percentages, so low-volume items (about 1 unit a week) can't dominate the result.

**Promo types.** The source has three overlapping flags (feature, display, TPR). Feature and display often run together, so the analysis uses four promo groups plus "no promo".

### Data model

Three layers in PostgreSQL: **raw** (an untouched copy of the source, all text) → **clean** (typed star schema with keys enforced) → **analysis** (views).

![Star schema](docs/erd.png)

`fact_sales` (one product, at one store, for one week: 524,950 rows) links to `dim_store`, `dim_product` and `dim_week`. `dim_week` adds year, month, season and holiday, taken from a small holiday calendar table.

### Data quality decisions

| Issue | Decision |
|---|---|
| 2 stores listed twice with different segments | Kept once each with segment "UNKNOWN"; counted in overall results, left out of segment comparisons |
| 208 rows (0.04%) missing price or base price | Kept for unit lift; excluded only from dollar calculations |
| 67 rows with more than 5 units per visit (bulk purchases) | Kept in the data, excluded from baseline and lift (tested both ways) |
| Holiday weeks (8 holidays) | Excluded from baseline and lift (tested both ways) |
| Weeks with no sales have no row (not a zero) | Left as is, so baseline and promo weeks are measured the same way |
| UPCs appear to have lost leading zeros | Stored as text, as is |
| User guide labels the store key differently from the data | Documented; one name (`store_num`) used throughout |

Full details are in the comments of each SQL file.

---

## Excel workbook

Built on one row per store-product promo week (`analysis.v_promo_weeks`, 125,269 rows), loaded with Power Query. Pivot calculated fields reproduce the SQL lift method from totals.

- **Summary:** key numbers, chart, findings and recommendations, all linked live to the pivots with GETPIVOTDATA
- **Lift pivots:** lift by promo type, by category and by store segment, each column shaded separately
- **Explorer:** pick a category, store segment and promo type (data validation dropdowns); SUMIFS and COUNTIFS return the results next to the all-segments benchmark
- **promo_weeks / products:** the data, with product names added by XLOOKUP

![Excel summary](docs/images/summary.png)

![Lift pivots](docs/images/lift_pivots.png)

![Explorer](docs/images/explorer.png)

## Power BI dashboard

Connected directly to the PostgreSQL view (Import mode), with eight DAX measures. Lift and return per $1 are calculated from totals with `DIVIDE`. The matrix is shaded by each cell's distance from its promo type's average, using `CALCULATE` with `REMOVEFILTERS`, so the coloring compares categories within each promo type. Promo types are sorted by a custom order column added in Power Query. Category and store-segment slicers filter the whole page.

*(The workbook and the .pbix file contain dunnhumby's data, so they are not in this repo. The screenshots show the results.)*

---

## Reproduce it

1. **Get the data:** download *Breakfast at the Frat* from [dunnhumby Source Files](https://www.dunnhumby.com/source-files/) (free, registration required) and save it in `data/raw/`.
2. **Export the three CSVs** with the Python script (needs pandas and openpyxl: `pip install -r requirements.txt`). From the project folder:
   ```
   python scripts/export_csvs.py
   ```
   It reads the original workbook, skips each sheet's title row, drops blank rows and columns, keeps every value as text (so UPCs keep their exact form) and writes ISO dates. Expected output: 79, 58 and 524,950 rows. Don't open the CSVs in Excel afterward, because Excel reformats UPCs and dates. The script reproduces the original manual export exactly: same row counts and the same unit total (10,293,354) after loading.
3. **Run the SQL scripts in order** (PostgreSQL). `01` runs from the default `postgres` database. `03` and the export in `13` use psql's `\copy`, so run them in SQL Shell from the project folder (`\cd` to the folder, then `\i sql/03_load_raw.sql`).

| Script | What it does |
|---|---|
| `01_create_database.sql` | Creates the database |
| `02_create_raw_tables.sql` | Raw schema: three all-text tables mirroring the source |
| `03_load_raw.sql` | Loads the CSVs (79 / 58 / 524,950 rows) |
| `04_check_raw.sql` | Duplicate and orphan checks |
| `05_build_clean.sql` | Star schema: dimensions, holiday calendar, fact table with keys |
| `06_check_clean.sql` | Row counts, totals and NULL checks on the clean layer |
| `07_check_outliers.sql` | Outlier checks (units per visit, visits per household) |
| `08_create_analysis_view.sql` | Analysis view: promo type, holiday and outlier flags, discount % |
| `09_baseline.sql` | Normal-week baseline per store-product pair |
| `10_lift.sql` | Lift by promo type, category and store segment |
| `11_promo_value.sql` | Discount given vs. extra revenue |
| `12_sensitivity.sql` | Four sensitivity checks |
| `13_export_for_excel.sql` | One-row-per-promo-week view and CSV export for Excel and Power BI |

Each script lists its expected results in comments, so you can check every step.

## Limitations

- **Revenue, not profit.** There is no product cost data, and the fees retailers charge for features and displays aren't in the data, so the true return on features and displays is lower than shown.
- **Association, not proven cause.** Promotions weren't randomly assigned; other factors (season, competitor activity) may play a part.
- **One baseline across all seasons.** Seasonal demand can mix into lift. A seasonal or rolling baseline is a natural next step.
- **2009 to 2012 data** from one dataset; results describe these stores and categories, not the market as a whole.

## Repo structure

```
cpg-promo-analysis/
├── scripts/        export_csvs.py: workbook → the three CSVs
├── sql/            numbered scripts, run in order (01–13)
├── docs/
│   ├── erd.drawio  editable data model diagram
│   ├── erd.png
│   └── images/     workbook and dashboard screenshots
├── requirements.txt  Python packages for the export script
└── data/           not in Git (dunnhumby's data; see "Reproduce it")
```

---

*Brian Tabor · [github.com/gbtabor](https://github.com/gbtabor)*
