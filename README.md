# NHS England A&E: 4-Hour Performance vs Target

An end-to-end analyst project using official NHS England data: **SQL → Excel → Power BI**.
It answers one question for an NHS manager: *which trusts and regions are furthest from the 4-hour A&E target, and is performance getting better or worse?*

![Power BI dashboard](docs/Overview.png)

## Key findings (October 2026)

- **74.0%** of A&E patients in England were seen within 4 hours, **8.0 pp below** the 82% target for 2026/27.
- Performance has been **flat at about 75%** for two years (75.2% April–October 2026 vs 75.3% a year earlier), while attendances rose **3.6%**.
- **No region** met the target. London was closest (76.9%); the North West (71.6%) and South West (71.9%) were furthest away.
- Only **6 of 120** major A&E (Type 1) trusts met 82%. **7 trusts** were below 65% in every month of 2026/27.
- **Bed flow is the clearest link:** trusts with the fewest 12-hour trolley waits scored 77.2%, against 70–73% for the rest. England's 12-hour waits rose **17%** year on year.
- **The link holds within trusts too (follow-up test):** when a trust's 12-hour waits fell by 2+ per 100 admissions vs the same month a year earlier, its 4-hour performance rose **2.1 points** on average and improved in **65%** of cases, against **−0.1 points** and **43%** when they rose.

## Data

- **Source:** [NHS England – A&E Attendances and Emergency Admissions](https://www.england.nhs.uk/statistics/statistical-work-areas/ae-waiting-times-and-activity/), monthly provider-level CSVs
- **Period:** April 2024 – October 2026 (31 files, revised versions used where published)
- **Licence:** Contains public sector information licensed under the Open Government Licence v3.0
- **Measure:** % within 4 hours = 1 − (attendances over 4 hours ÷ total attendances), all A&E types including booked appointments – NHS England's headline method

## What I built

### 1. SQL (MySQL)
| Script | What it does |
|---|---|
| `sql/01_staging_load.sql` | Loads 31 CSVs into a text-only staging table with `LOAD DATA`; tags each row with its source file; discards 6 extra columns in one inconsistent file |
| `sql/02_clean.sql` | Converts text to numbers and dates, trims region names, removes hidden line-ending characters and England total rows; runs 7 data-quality checks |
| `sql/03_star_schema.sql` | Builds a star schema: `fact_ae_monthly` (grain: one provider per month) with `dim_month`, `dim_trust`, `dim_region`; primary and foreign keys; reconciliation checks |
| `sql/04_excel_export.sql` | Flat view of the star schema for Excel |

**Data-quality checks:** valid dates, 31 months present, 7 regions, no duplicate trust-months, no impossible values, every month reconciled to NHS England's own total row, England % matched to published figures.

**Issue found and fixed:** in the February 2026 file the England total row was labelled with a normal month instead of "Total", so it passed the first filter and doubled that month's attendances. The region-count check caught it; I added a second filter on the org code and re-ran.

### 2. Excel
`excel/ae_4hr_analysis.xlsx`
- Target-vs-actual variance tables by region and by Type 1 trust, driven by a month selector (`SUMIFS`, `EDATE`)
- Month-on-month and year-on-year change in percentage points, with a trust rank
- Pivot tables, including a calculated field for the 4-hour %

### 3. Power BI
`powerbi/nhs_ae_dashboard.pbix` · DAX in `powerbi/dax_measures.tmdl`
- Star-schema model with one-to-many relationships; month labels sorted by key
- **29 DAX measures**, including:
  - `% Within 4 Hours` – sums first, then divides; blank when there are no attendances
  - "Latest month" measures – `MAX(month_key)` + `CALCULATE`, so cards show the latest month in any selection
  - MoM / YoY – `EDATE` with `REMOVEFILTERS(dim_month)` (monthly date table)
  - `Trust Rank` – `RANKX` across Type 1 trusts; Best/Worst 10 measures that return blank outside the top/bottom 10
- **Overview page:** KPI cards, trend vs target, regional comparison, best and worst 10 trusts
- **Trust detail page:** all Type 1 trusts with colour-scaled variance to target

**DAX lessons:** `1 − DIVIDE(blank)` returns 100% for trusts with no data, and DAX treats blank as 0 in comparisons (`blank <= 10` is true). Both were fixed with explicit blank checks.

### 4. Follow-up: does better bed flow lift a trust's own 4-hour performance?
`scripts/within_trust_12hr_vs_4hr.py` · suggested in a LinkedIn comment

The original bed-flow finding compared trusts with each other. This test compares each major A&E (Type 1) trust **with itself**, same month one year apart, which removes seasonality and fixed differences between trusts.

- 12-hour waits = decision-to-admit to admission over 12 hours, per 100 emergency admissions via A&E
- 2,171 trust-month pairs across 121 trusts (April 2025 – October 2026 vs a year earlier); 124 pairs excluded where admissions changed by more than 30% (mergers and service changes)

| 12-hour waits vs same month last year | Pairs | Avg change in 4-hour % | Share where 4-hour % improved |
|---|---|---|---|
| Fell by 2+ per 100 admissions | 469 | +2.1 pts | 65% |
| Roughly the same | 968 | +1.0 pts | 59% |
| Rose by 2+ per 100 admissions | 734 | −0.1 pts | 43% |

- 94 of 115 trusts show the expected direction (81 of 115 after removing national month-to-month swings)
- The effect is modest: correlation about −0.15, roughly 0.9 points of 4-hour performance per 10-point change in the 12-hour rate
- Over the full period, trusts that cut 12-hour waits most did **not** improve their 4-hour performance more than others (trust-level correlation 0.05). Flow matters month to month, but it is not the only lever.

![Within-trust test](docs/within_trust_12hr_vs_4hr.png)

## Caveats

- Each financial-year target is set for the following March; it is applied to every month as a benchmark.
- **Mergers:** North Middlesex joined Royal Free London (1 Jan 2025); North Bristol joined UHBW to form Bristol NHS FT (1 Jul 2026). Year-on-year figures for these trusts are not like for like.
- The bed-flow findings are associations (between trusts: correlation −0.33; within trusts: about −0.15), not proof of cause.

## Repository structure

```
nhs-ae-performance/
├── data/raw/            31 monthly CSVs (untouched)
├── sql/                 01–04 scripts
├── scripts/             Python follow-up analysis
├── excel/               analysis workbook + export
├── powerbi/             .pbix, DAX measures, model CSVs
├── docs/                dashboard screenshots, follow-up chart
└── README.md
```

## How to reproduce

1. Download the monthly CSVs from the NHS England page above into `data/raw/` as `ae_YYYY_MM.csv`.
2. In MySQL, enable `local_infile`, update the file path in `01_staging_load.sql`, then run scripts 01–04 in order.
3. Open `excel/ae_4hr_analysis.xlsx`, or refresh it from the export.
4. Open `powerbi/nhs_ae_dashboard.pbix` (data in `powerbi/data/`).
5. Run `python scripts/within_trust_12hr_vs_4hr.py` (needs pandas) for the follow-up test.

## Author

**Saiteja Pariseneni** – MSc Data Science (University of Surrey)
[LinkedIn](https://www.linkedin.com/in/pariseneni-saiteja-4542ab244) · [GitHub](https://github.com/PariseneniSaiTeja)
