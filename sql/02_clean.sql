-- 02_clean.sql
-- Turns the raw staging text into a clean, typed table, then runs data-quality checks.
-- Problems found in the raw files:
--   1. Each file has a 'Total' row (England total) mixed in with the trusts.
--      In ae_2026_02.csv the Total row's period says 'MSitAE-FEBRUARY-2026' (not 'Total'),
--      so we also filter on org_code = 'TOTAL'.
--   2. Region names have stray spaces at the end ('NHS ENGLAND MIDLANDS ').
--   3. Lines end with a hidden carriage return (\r), which sticks to the last column.
--   4. The month is text like 'MSitAE-APRIL-2024', not a real date.

USE nhs_ae;
SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks UPDATEs without a key in WHERE; we update every row on purpose

-- ---------------------------------------------------------------
-- STEP 1: Build the clean table (one row per trust per month)
-- ---------------------------------------------------------------
DROP TABLE IF EXISTS ae_clean;
CREATE TABLE ae_clean AS
SELECT
  STR_TO_DATE(CONCAT('01-', SUBSTRING_INDEX(period, '-', -2)), '%d-%M-%Y') AS month_date,
  TRIM(org_code)                                   AS org_code,
  TRIM(org_name)                                   AS org_name,
  TRIM(REPLACE(TRIM(parent_org), 'NHS ENGLAND ', '')) AS region,
  CAST(att_type1          AS UNSIGNED) AS att_type1,
  CAST(att_type2          AS UNSIGNED) AS att_type2,
  CAST(att_other          AS UNSIGNED) AS att_other,
  CAST(att_booked_type1   AS UNSIGNED) AS att_booked_type1,
  CAST(att_booked_type2   AS UNSIGNED) AS att_booked_type2,
  CAST(att_booked_other   AS UNSIGNED) AS att_booked_other,
  CAST(over4_type1        AS UNSIGNED) AS over4_type1,
  CAST(over4_type2        AS UNSIGNED) AS over4_type2,
  CAST(over4_other        AS UNSIGNED) AS over4_other,
  CAST(over4_booked_type1 AS UNSIGNED) AS over4_booked_type1,
  CAST(over4_booked_type2 AS UNSIGNED) AS over4_booked_type2,
  CAST(over4_booked_other AS UNSIGNED) AS over4_booked_other,
  CAST(dta_4_12hrs        AS UNSIGNED) AS dta_4_12hrs,
  CAST(dta_12plus_hrs     AS UNSIGNED) AS dta_12plus_hrs,
  CAST(adm_type1          AS UNSIGNED) AS adm_type1,
  CAST(adm_type2          AS UNSIGNED) AS adm_type2,
  CAST(adm_other          AS UNSIGNED) AS adm_other,
  CAST(TRIM(REPLACE(adm_other_emergency, '\r', '')) AS UNSIGNED) AS adm_other_emergency,
  source_file
FROM stg_ae_monthly
WHERE period LIKE 'MSitAE-%'
  AND UPPER(TRIM(org_code)) <> 'TOTAL';   -- drops the England 'Total' rows

-- Totals used for the 4-hour measure (NHS England includes booked appointments)
ALTER TABLE ae_clean
  ADD COLUMN total_att   INT,
  ADD COLUMN total_over4 INT;

UPDATE ae_clean
SET total_att   = att_type1 + att_type2 + att_other + att_booked_type1 + att_booked_type2 + att_booked_other,
    total_over4 = over4_type1 + over4_type2 + over4_other + over4_booked_type1 + over4_booked_type2 + over4_booked_other;

-- ---------------------------------------------------------------
-- STEP 2: Data-quality checks
-- ---------------------------------------------------------------

-- DQ1: every month converted to a real date? (expect 0)
SELECT COUNT(*) AS bad_dates FROM ae_clean WHERE month_date IS NULL;

-- DQ2: 31 months, with trust counts per month
SELECT month_date, COUNT(*) AS trusts FROM ae_clean GROUP BY month_date ORDER BY month_date;

-- DQ3: exactly 7 regions? (expect 7 rows)
SELECT region, COUNT(DISTINCT org_code) AS trusts FROM ae_clean GROUP BY region ORDER BY region;

-- DQ4: any trust appearing twice in the same month? (expect 0 rows)
SELECT month_date, org_code, COUNT(*) AS n FROM ae_clean GROUP BY month_date, org_code HAVING n > 1;

-- DQ5: impossible values - more patients over 4 hours than attended? (expect 0)
SELECT COUNT(*) AS over4_more_than_att FROM ae_clean WHERE total_over4 > total_att;

-- DQ6: reconciliation - do the trusts add up to NHS England's own Total row? (expect 31 rows, all difference 0)
SELECT c.month_date,
       SUM(c.total_att) AS sum_of_trusts,
       t.england_total,
       CAST(SUM(c.total_att) AS SIGNED) - CAST(t.england_total AS SIGNED) AS difference
FROM ae_clean c
JOIN (
  SELECT source_file,
         CAST(att_type1 AS UNSIGNED) + CAST(att_type2 AS UNSIGNED) + CAST(att_other AS UNSIGNED)
       + CAST(att_booked_type1 AS UNSIGNED) + CAST(att_booked_type2 AS UNSIGNED) + CAST(att_booked_other AS UNSIGNED) AS england_total
  FROM stg_ae_monthly
  WHERE period NOT LIKE 'MSitAE-%' OR UPPER(TRIM(org_code)) = 'TOTAL'
) t ON t.source_file = c.source_file
GROUP BY c.month_date, t.england_total
ORDER BY c.month_date;

-- DQ7: England 4-hour % by month (check against NHS England: April 2024 revised = 74.5%)
SELECT month_date,
       SUM(total_att) AS attendances,
       ROUND(100 * (1 - SUM(total_over4) / SUM(total_att)), 1) AS pct_within_4hrs
FROM ae_clean
GROUP BY month_date
ORDER BY month_date;
