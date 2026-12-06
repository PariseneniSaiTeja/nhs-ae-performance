-- 01_staging_load.sql
-- Loads 31 monthly NHS England A&E CSVs (Apr 2024 - Oct 2026) into one staging table.
-- Everything is loaded as text first; we clean and convert types in the next step.
-- @x1..@x6 catch the 6 extra empty columns that only appear in ae_2024_09.csv.

USE nhs_ae;

DROP TABLE IF EXISTS stg_ae_monthly;
CREATE TABLE stg_ae_monthly (
  period VARCHAR(50), org_code VARCHAR(10), parent_org VARCHAR(100), org_name VARCHAR(200),
  att_type1 VARCHAR(20), att_type2 VARCHAR(20), att_other VARCHAR(20),
  att_booked_type1 VARCHAR(20), att_booked_type2 VARCHAR(20), att_booked_other VARCHAR(20),
  over4_type1 VARCHAR(20), over4_type2 VARCHAR(20), over4_other VARCHAR(20),
  over4_booked_type1 VARCHAR(20), over4_booked_type2 VARCHAR(20), over4_booked_other VARCHAR(20),
  dta_4_12hrs VARCHAR(20), dta_12plus_hrs VARCHAR(20),
  adm_type1 VARCHAR(20), adm_type2 VARCHAR(20), adm_other VARCHAR(20), adm_other_emergency VARCHAR(20),
  source_file VARCHAR(30)
);

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_04.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_04.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_05.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_05.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_06.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_06.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_07.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_07.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_08.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_08.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_09.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_09.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_10.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_10.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_11.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_11.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2024_12.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2024_12.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_01.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_01.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_02.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_02.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_03.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_03.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_04.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_04.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_05.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_05.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_06.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_06.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_07.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_07.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_08.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_08.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_09.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_09.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_10.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_10.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_11.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_11.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2025_12.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2025_12.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_01.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_01.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_02.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_02.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_03.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_03.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_04.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_04.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_05.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_05.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_06.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_06.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_07.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_07.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_08.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_08.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_09.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_09.csv';

LOAD DATA LOCAL INFILE 'C:/Users/sai teja/OneDrive/Desktop/nhs-ae-performance/data/raw/ae_2026_10.csv'
INTO TABLE stg_ae_monthly FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(period, org_code, parent_org, org_name, att_type1, att_type2, att_other, att_booked_type1, att_booked_type2, att_booked_other, over4_type1, over4_type2, over4_other, over4_booked_type1, over4_booked_type2, over4_booked_other, dta_4_12hrs, dta_12plus_hrs, adm_type1, adm_type2, adm_other, adm_other_emergency, @x1, @x2, @x3, @x4, @x5, @x6)
SET source_file = 'ae_2026_10.csv';

-- Check: one row per file with its row count (should be 31 rows, ~191-202 each)
SELECT source_file, COUNT(*) AS row_count
FROM stg_ae_monthly
GROUP BY source_file
ORDER BY source_file;
