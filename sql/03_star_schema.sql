-- 03_star_schema.sql
-- Builds a star schema from ae_clean:
--   dim_month   one row per month (dates, financial year, 4-hour target)
--   dim_region  one row per NHS England region (7)
--   dim_trust   one row per provider (latest name, provider type)
--   fact_ae_monthly  one row per provider per month (the numbers)

USE nhs_ae;

DROP TABLE IF EXISTS fact_ae_monthly;
DROP TABLE IF EXISTS dim_month;
DROP TABLE IF EXISTS dim_region;
DROP TABLE IF EXISTS dim_trust;

-- ---------------------------------------------------------------
-- DIMENSION 1: month
-- Targets (minimum % within 4 hours by the March at the end of each financial year):
--   2024/25 = 78%, 2025/26 = 78%, 2026/27 = 82%  (NHS England planning guidance)
-- ---------------------------------------------------------------
CREATE TABLE dim_month (
  month_key      INT PRIMARY KEY,          -- e.g. 202404
  month_date     DATE NOT NULL,
  year_num       INT,
  month_num      INT,
  month_name     VARCHAR(10),              -- Apr
  month_label    VARCHAR(10),              -- Apr 2024
  fin_year       VARCHAR(7),               -- 2024/25
  fin_month_num  INT,                      -- April = 1 ... March = 12
  target_pct     DECIMAL(5,2)              -- 78.00
);

INSERT INTO dim_month
SELECT DISTINCT
  YEAR(month_date) * 100 + MONTH(month_date),
  month_date,
  YEAR(month_date),
  MONTH(month_date),
  DATE_FORMAT(month_date, '%b'),
  DATE_FORMAT(month_date, '%b %Y'),
  CASE WHEN MONTH(month_date) >= 4
       THEN CONCAT(YEAR(month_date), '/', RIGHT(YEAR(month_date) + 1, 2))
       ELSE CONCAT(YEAR(month_date) - 1, '/', RIGHT(YEAR(month_date), 2)) END,
  CASE WHEN MONTH(month_date) >= 4 THEN MONTH(month_date) - 3 ELSE MONTH(month_date) + 9 END,
  NULL
FROM ae_clean;

UPDATE dim_month SET target_pct = 78.00 WHERE fin_year IN ('2024/25', '2025/26');
UPDATE dim_month SET target_pct = 82.00 WHERE fin_year = '2026/27';

-- ---------------------------------------------------------------
-- DIMENSION 2: region
-- ---------------------------------------------------------------
CREATE TABLE dim_region (
  region_key   INT AUTO_INCREMENT PRIMARY KEY,
  region_code  VARCHAR(50) NOT NULL UNIQUE,   -- as in the data, e.g. 'NORTH WEST'
  region_name  VARCHAR(50) NOT NULL           -- tidy label, e.g. 'North West'
);

INSERT INTO dim_region (region_code, region_name)
SELECT DISTINCT region,
  CASE region
    WHEN 'EAST OF ENGLAND'             THEN 'East of England'
    WHEN 'LONDON'                      THEN 'London'
    WHEN 'MIDLANDS'                    THEN 'Midlands'
    WHEN 'NORTH EAST AND YORKSHIRE'    THEN 'North East and Yorkshire'
    WHEN 'NORTH WEST'                  THEN 'North West'
    WHEN 'SOUTH EAST'                  THEN 'South East'
    WHEN 'SOUTH WEST'                  THEN 'South West'
    ELSE region END
FROM ae_clean
ORDER BY region;

-- ---------------------------------------------------------------
-- DIMENSION 3: trust (provider)
-- Name = the name used in the provider's most recent month.
-- provider_type: 'Type 1' if it ever reported major A&E (Type 1) attendances,
-- otherwise 'Other' (urgent treatment centres, minor injury units, independent sector).
-- ---------------------------------------------------------------
CREATE TABLE dim_trust (
  trust_key      INT AUTO_INCREMENT PRIMARY KEY,
  org_code       VARCHAR(10) NOT NULL UNIQUE,
  org_name       VARCHAR(200),
  provider_type  VARCHAR(20)
);

INSERT INTO dim_trust (org_code, org_name, provider_type)
SELECT c.org_code,
       (SELECT c2.org_name FROM ae_clean c2
         WHERE c2.org_code = c.org_code
         ORDER BY c2.month_date DESC LIMIT 1),
       CASE WHEN SUM(c.att_type1 + c.att_booked_type1) > 0 THEN 'Type 1' ELSE 'Other' END
FROM ae_clean c
GROUP BY c.org_code
ORDER BY c.org_code;

-- ---------------------------------------------------------------
-- FACT: one row per provider per month
-- region_key sits on the fact (not just the trust) so that a provider's
-- region is recorded as it was in that month.
-- ---------------------------------------------------------------
CREATE TABLE fact_ae_monthly (
  month_key            INT NOT NULL,
  trust_key            INT NOT NULL,
  region_key           INT NOT NULL,
  att_type1            INT, att_type2 INT, att_other INT,
  att_booked_type1     INT, att_booked_type2 INT, att_booked_other INT,
  over4_type1          INT, over4_type2 INT, over4_other INT,
  over4_booked_type1   INT, over4_booked_type2 INT, over4_booked_other INT,
  total_att            INT,      -- all attendances incl. booked appointments
  total_over4          INT,      -- all attendances over 4 hours incl. booked
  type1_att            INT,      -- Type 1 incl. booked (major A&E only)
  type1_over4          INT,
  dta_4_12hrs          INT,      -- waited 4-12 hrs from decision to admit
  dta_12plus_hrs       INT,      -- waited 12+ hrs from decision to admit
  adm_via_ae           INT,      -- emergency admissions via A&E (all types)
  adm_other_emergency  INT,
  PRIMARY KEY (month_key, trust_key),
  FOREIGN KEY (month_key)  REFERENCES dim_month(month_key),
  FOREIGN KEY (trust_key)  REFERENCES dim_trust(trust_key),
  FOREIGN KEY (region_key) REFERENCES dim_region(region_key)
);

INSERT INTO fact_ae_monthly
SELECT
  m.month_key, t.trust_key, r.region_key,
  c.att_type1, c.att_type2, c.att_other,
  c.att_booked_type1, c.att_booked_type2, c.att_booked_other,
  c.over4_type1, c.over4_type2, c.over4_other,
  c.over4_booked_type1, c.over4_booked_type2, c.over4_booked_other,
  c.total_att, c.total_over4,
  c.att_type1 + c.att_booked_type1,
  c.over4_type1 + c.over4_booked_type1,
  c.dta_4_12hrs, c.dta_12plus_hrs,
  c.adm_type1 + c.adm_type2 + c.adm_other,
  c.adm_other_emergency
FROM ae_clean c
JOIN dim_month  m ON m.month_date  = c.month_date
JOIN dim_trust  t ON t.org_code    = c.org_code
JOIN dim_region r ON r.region_code = c.region;

-- ---------------------------------------------------------------
-- CHECKS
-- ---------------------------------------------------------------

-- C1: table sizes (expect 31 months, 7 regions; fact rows = ae_clean rows)
SELECT 'dim_month' AS tbl, COUNT(*) AS n FROM dim_month
UNION ALL SELECT 'dim_region', COUNT(*) FROM dim_region
UNION ALL SELECT 'dim_trust',  COUNT(*) FROM dim_trust
UNION ALL SELECT 'fact_ae_monthly', COUNT(*) FROM fact_ae_monthly
UNION ALL SELECT 'ae_clean', COUNT(*) FROM ae_clean;

-- C2: nothing lost - totals match between ae_clean and the fact (expect both differences 0)
SELECT (SELECT SUM(total_att)   FROM ae_clean) - (SELECT SUM(total_att)   FROM fact_ae_monthly) AS att_diff,
       (SELECT SUM(total_over4) FROM ae_clean) - (SELECT SUM(total_over4) FROM fact_ae_monthly) AS over4_diff;

-- C3: providers that changed region during the period (information, not an error)
SELECT c.org_code, MIN(c.region) AS region_a, MAX(c.region) AS region_b
FROM ae_clean c GROUP BY c.org_code HAVING COUNT(DISTINCT c.region) > 1;

-- C4: providers that changed name during the period (information, not an error)
SELECT org_code, COUNT(DISTINCT org_name) AS names FROM ae_clean
GROUP BY org_code HAVING names > 1;

-- C5: provider types
SELECT provider_type, COUNT(*) AS providers FROM dim_trust GROUP BY provider_type;

-- C6: the star schema gives the same England 4-hour % as before (spot check)
SELECT m.month_label, m.target_pct,
       ROUND(100 * (1 - SUM(f.total_over4) / SUM(f.total_att)), 1) AS pct_within_4hrs
FROM fact_ae_monthly f
JOIN dim_month m ON m.month_key = f.month_key
GROUP BY m.month_key, m.month_label, m.target_pct
ORDER BY m.month_key;
