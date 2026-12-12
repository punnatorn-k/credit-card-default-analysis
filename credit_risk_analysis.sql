--Data check
SELECT 'education' AS col, education::int AS value, COUNT(*) AS n FROM credit_default GROUP BY education
UNION ALL
SELECT 'marriage', marriage::int, COUNT(*) FROM credit_default GROUP BY marriage
UNION ALL
SELECT 'pay_0', pay_0::int, COUNT(*) FROM credit_default GROUP BY pay_0
ORDER BY 1, 2;
--Default rate by delay bucket
SELECT
  CASE WHEN pay_0 <= 0 THEN '0 - on time'
       WHEN pay_0 = 1  THEN '1 - 1 month late'
       WHEN pay_0 = 2  THEN '2 - 2 months late'
       ELSE '3 - 3+ months late' END AS bucket,
  COUNT(*) AS clients,
  ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct
FROM credit_default
GROUP BY 1
ORDER BY 1;
--Default rate by credit limit band and age band
SELECT
  CASE WHEN limit_bal < 50000 THEN '1 - under 50k'
       WHEN limit_bal < 100000 THEN '2 - 50k to 100k'
       WHEN limit_bal < 200000 THEN '3 - 100k to 200k'
       ELSE '4 - 200k+' END AS limit_band,
  CASE WHEN age < 30 THEN '<30'
       WHEN age < 40 THEN '30-39'
       WHEN age < 50 THEN '40-49'
       ELSE '50+' END AS age_band,
  COUNT(*) AS clients,
  ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct
FROM credit_default
GROUP BY 1, 2
ORDER BY 1, 2;
--Roll rates (August bucket to September bucket)
WITH b AS (
  SELECT
    CASE WHEN pay_2 <= 0 THEN '0 current' WHEN pay_2 = 1 THEN '1 month'
         WHEN pay_2 = 2 THEN '2 months' ELSE '3+ months' END AS aug_bucket,
    CASE WHEN pay_0 <= 0 THEN '0 current' WHEN pay_0 = 1 THEN '1 month'
         WHEN pay_0 = 2 THEN '2 months' ELSE '3+ months' END AS sep_bucket
  FROM credit_default
)
SELECT aug_bucket, sep_bucket, COUNT(*) AS clients,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY aug_bucket), 1) AS pct_of_aug_bucket
FROM b
GROUP BY aug_bucket, sep_bucket
ORDER BY aug_bucket, sep_bucket;
--Payment behavior of defaulters vs. non-defaulters
SELECT default_next_month,
       COUNT(*) AS clients,
       ROUND(AVG(limit_bal)) AS avg_limit,
       ROUND(AVG(bill_amt1)) AS avg_bill,
       ROUND(AVG(pay_amt1)) AS avg_payment,
       ROUND(100.0 * SUM(pay_amt1) / NULLIF(SUM(bill_amt1), 0), 1) AS payment_to_bill_pct
FROM credit_default
GROUP BY default_next_month;




SELECT pay_2, COUNT(*) AS clients
FROM credit_default
GROUP BY pay_2
ORDER BY pay_2;

SELECT pay_0, COUNT(*) AS clients,
       ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct
FROM credit_default
WHERE pay_0 <= 0
GROUP BY pay_0
ORDER BY pay_0;

CREATE VIEW credit_dashboard AS
SELECT
  id, limit_bal, age, bill_amt1, pay_amt1, default_next_month,
  CASE WHEN pay_0 <= 0 THEN '0 - on time'
       WHEN pay_0 = 1  THEN '1 - 1 month late'
       WHEN pay_0 = 2  THEN '2 - 2 months late'
       ELSE '3 - 3+ months late' END AS bucket,
  CASE WHEN limit_bal < 50000 THEN '1 - under 50k'
       WHEN limit_bal < 100000 THEN '2 - 50k to 100k'
       WHEN limit_bal < 200000 THEN '3 - 100k to 200k'
       ELSE '4 - 200k+' END AS limit_band,
  CASE WHEN age < 30 THEN '<30' WHEN age < 40 THEN '30-39'
       WHEN age < 50 THEN '40-49' ELSE '50+' END AS age_band,
  CASE WHEN education = 1 THEN 'Graduate school'
       WHEN education = 2 THEN 'University'
       WHEN education = 3 THEN 'High school'
       ELSE 'Others' END AS education_level
FROM credit_default;