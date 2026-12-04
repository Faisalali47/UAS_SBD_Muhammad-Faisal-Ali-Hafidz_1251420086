-- ============================================================
-- UAS Sistem Basis Data - 4 Des 2026 (Kelas D)
-- Nama : Muhammad Faisal Ali Hafidz
-- NIM : 1251420086
-- ============================================================

-- 1. country_name dan region_id semua negara
SELECT country_name, region_id
FROM wf_countries;
ORDER BY country_name;

-- 2. department_id dan department_name, urut department_id
SELECT department_id, department_name
FROM   departments
ORDER  BY department_id;

-- 3. Negara, ibukota, luas untuk region 9, urut country_name
SELECT country_name, capitol, area
FROM   wf_countries
WHERE  region_id = 9
ORDER  BY country_name;

-- 4. Negara yang diawali huruf 'S'
SELECT country_name
FROM   wf_countries
WHERE  country_name LIKE 'S%'
ORDER  BY country_name;

-- 5. Negara berawalan 'S' + mata uang yang digunakan
SELECT c.country_name, c.currency_code, cu.currency_name
FROM wf_countries c
JOIN wf_currencies cu
  ON cu.currency_code = c.currency_code
WHERE c.country_name LIKE 'S%'
ORDER BY c.country_name;

-- 6. Highest elevation antara 5000 dan 6000, urut tertinggi ke terendah
SELECT country_name, highest_elevation
FROM   wf_countries
WHERE  highest_elevation BETWEEN 5000 AND 6000
ORDER  BY highest_elevation DESC;

-- 7. Semua region_id, tiap region_id hanya sekali
SELECT DISTINCT region_id
FROM wf_countries
ORDER BY region_id;

-- 8. Negara merdeka 1944-1946 + ibukota, dikelompokkan per region (id + nama)
SELECT r.region_id,
       r.region_name,
       c.country_name,
       c.capitol,
       c.date_of_independence
FROM wf_countries c
JOIN wf_world_regions r
  ON r.region_id = c.region_id
WHERE TO_NUMBER(
        REGEXP_SUBSTR(c.date_of_independence, '[0-9]{4}$')
      ) BETWEEN 1944 AND 1946
ORDER BY r.region_id, c.country_name;


-- 9a. TOTAL negara merdeka sebelum 17 Agustus 1945
WITH negara AS (
  SELECT country_name,
         date_of_independence,
         TO_DATE(
           date_of_independence DEFAULT NULL ON CONVERSION ERROR,
           'DD-MON-YYYY',
           'NLS_DATE_LANGUAGE=ENGLISH'
         ) AS tgl
  FROM wf_countries
)
SELECT COUNT(*) AS total_sebelum_indonesia
FROM negara
WHERE tgl < DATE '1945-08-17';


-- 9b. Nama negaranya
-- Menampilkan nama negara
WITH negara AS (
  SELECT country_name,
         date_of_independence,
         TO_DATE(
           date_of_independence DEFAULT NULL ON CONVERSION ERROR,
           'DD-MON-YYYY',
           'NLS_DATE_LANGUAGE=ENGLISH'
         ) AS tgl
  FROM wf_countries
)
SELECT country_name, date_of_independence
FROM negara
WHERE tgl < DATE '1945-08-17'
ORDER BY tgl;

-- 10. Tgl lahir: 4 Juli 2007 -> bulan = Juli (07)
--     Kemerdekaan bulan Juli DAN umur negara sekarang 30-50 tahun
WITH negara AS (
  SELECT country_name,
         date_of_independence,
         TO_DATE(
           date_of_independence DEFAULT NULL ON CONVERSION ERROR,
           'DD-MON-YYYY',
           'NLS_DATE_LANGUAGE=ENGLISH'
         ) AS tgl
  FROM wf_countries
)
SELECT country_name,
       date_of_independence,
       ROUND(MONTHS_BETWEEN(SYSDATE, tgl) / 12, 1) AS umur_tahun
FROM negara
WHERE TO_CHAR(tgl, 'MM') = '07'
  AND MONTHS_BETWEEN(SYSDATE, tgl) / 12 BETWEEN 30 AND 50
ORDER BY tgl;

-- 11. Negara yang memakai EUR
SELECT country_name, currency_code
FROM wf_countries
WHERE currency_code = 'EUR'
ORDER BY country_name;

-- 12. Negara yang datanya (CLIMATE) berisi kata COLD
SELECT country_name, climate
FROM   wf_countries
WHERE  UPPER(climate) LIKE '%COLD%'
ORDER  BY country_name;

-- 13. 5 negara elevasi tertinggi
SELECT country_name, highest_elevation
FROM   wf_countries
ORDER BY highest_elevation DESC, country_name ASC
FETCH FIRST 5 ROWS ONLY;

-- 14. 5 negara elevasi terendah
SELECT country_name, lowest_elevation
FROM   wf_countries
ORDER BY lowest_elevation ASC, country_name ASC
FETCH FIRST 5 ROWS ONLY;

-- 15. Selisih elevasi Estonia vs rata-rata dunia (highest dan lowest elevation)
SELECT e.country_name,
       e.highest_elevation AS estonia_highest,
       ROUND(a.avg_high, 2) AS rata2_highest_dunia,
       ROUND(e.highest_elevation - a.avg_high, 2) AS selisih_highest,
       e.lowest_elevation AS estonia_lowest,
       ROUND(a.avg_low, 2) AS rata2_lowest_dunia,
       ROUND(e.lowest_elevation - a.avg_low, 2) AS selisih_lowest
FROM wf_countries e
CROSS JOIN (
  SELECT AVG(highest_elevation) AS avg_high,
         AVG(lowest_elevation) AS avg_low
  FROM wf_countries
) a
WHERE e.country_name LIKE '%Estonia%';

-- 16. Negara di ASIA
SELECT r.region_name, c.country_name
FROM wf_countries c
JOIN wf_world_regions r
  ON r.region_id = c.region_id
WHERE r.region_name LIKE '%Asia%'
ORDER BY r.region_name, c.country_name;

-- 17. Negara di EROPA
SELECT r.region_name, c.country_name
FROM wf_countries c
JOIN wf_world_regions r
  ON r.region_id = c.region_id
WHERE r.region_name LIKE '%Europe%'
ORDER BY r.region_name, c.country_name;

-- 18. Selisih TOTAL negara Asia vs Eropa
SELECT
  SUM(CASE WHEN r.region_name LIKE '%Asia%' THEN 1 ELSE 0 END) AS total_asia,
  SUM(CASE WHEN r.region_name LIKE '%Europe%' THEN 1 ELSE 0 END) AS total_eropa,
  ABS(
    SUM(CASE WHEN r.region_name LIKE '%Asia%' THEN 1 ELSE 0 END)
    - SUM(CASE WHEN r.region_name LIKE '%Europe%' THEN 1 ELSE 0 END)
  ) AS selisih
FROM wf_countries c
JOIN wf_world_regions r
  ON r.region_id = c.region_id;