-- 04_excel_export.sql
-- A flat view of the star schema (one row per provider per month) for Excel and Power BI checks.
USE nhs_ae;

CREATE OR REPLACE VIEW vw_ae_trust_month AS
SELECT
  m.month_date, m.month_label, m.fin_year, m.fin_month_num, m.target_pct,
  r.region_name,
  t.org_code, t.org_name, t.provider_type,
  f.total_att, f.total_over4,
  f.type1_att, f.type1_over4,
  f.dta_12plus_hrs, f.adm_via_ae
FROM fact_ae_monthly f
JOIN dim_month  m ON m.month_key  = f.month_key
JOIN dim_trust  t ON t.trust_key  = f.trust_key
JOIN dim_region r ON r.region_key = f.region_key;

SELECT * FROM vw_ae_trust_month ORDER BY month_date, region_name, org_name;
