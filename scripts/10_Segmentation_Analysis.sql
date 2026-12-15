-- 10 Segmentation | Household spending quintiles (months 5-24): who drives sales and how do they behave?
USE DunnhumbyAnalytics;

WITH hh AS (
    SELECT
        f.household_key,
        SUM(f.sales_value)                                                       AS total_sales,
        COUNT(DISTINCT f.basket_id)                                              AS baskets,
        COUNT(DISTINCT CASE WHEN f.is_coupon_used = 1 THEN f.basket_id END)      AS coupon_baskets
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    WHERE f.is_sale = 1
      AND d.study_month BETWEEN 5 AND 24
    GROUP BY f.household_key
),
seg AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY total_sales DESC) AS quintile   -- 1 = top spenders
    FROM hh
)
SELECT
    quintile,
    COUNT(*)                                                           AS households,
    CAST(MIN(total_sales) AS DECIMAL(18,2))                            AS min_spend,
    CAST(MAX(total_sales) AS DECIMAL(18,2))                            AS max_spend,
    CAST(AVG(total_sales) AS DECIMAL(18,2))                            AS avg_spend_per_household,
    CAST(100.0 * SUM(total_sales)
         / SUM(SUM(total_sales)) OVER () AS DECIMAL(5,2))              AS pct_of_total_sales,
    CAST(AVG(baskets * 1.0) AS DECIMAL(10,1))                          AS avg_baskets,
    CAST(SUM(total_sales) / SUM(baskets) AS DECIMAL(10,2))             AS avg_basket_value,
    CAST(100.0 * SUM(coupon_baskets) / SUM(baskets) AS DECIMAL(5,2))   AS pct_baskets_with_coupon
FROM seg
GROUP BY quintile
ORDER BY quintile;

-- 10 Segmentation | Demographic profile of each spending quintile (only households with demographics)
USE DunnhumbyAnalytics;

WITH hh AS (
    SELECT
        f.household_key,
        SUM(f.sales_value) AS total_sales
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    WHERE f.is_sale = 1
      AND d.study_month BETWEEN 5 AND 24
    GROUP BY f.household_key
),
seg AS (
    SELECT household_key, NTILE(5) OVER (ORDER BY total_sales DESC) AS quintile
    FROM hh
)
SELECT
    s.quintile,
    COUNT(*)                                                                            AS households,
    CAST(100.0 * SUM(CASE WHEN h.has_demographics = 'Yes' THEN 1 ELSE 0 END)
         / COUNT(*) AS DECIMAL(5,1))                                                    AS pct_with_demographics,
    CAST(100.0 * SUM(CASE WHEN h.has_kids = 'Has Kids' THEN 1 ELSE 0 END)
         / NULLIF(SUM(CASE WHEN h.has_kids <> 'n/a' THEN 1 ELSE 0 END), 0)
         AS DECIMAL(5,1))                                                               AS pct_with_kids,
    CAST(100.0 * SUM(CASE WHEN h.homeowner_status LIKE '%owner%' THEN 1 ELSE 0 END)
         / NULLIF(SUM(CASE WHEN h.homeowner_status <> 'n/a' THEN 1 ELSE 0 END), 0)
         AS DECIMAL(5,1))                                                               AS pct_homeowner,
    CAST(100.0 * SUM(CASE WHEN h.income_range IN ('75-99K','100-124K','125-149K',
                                                  '150-174K','175-199K','200-249K','250K+')
                          THEN 1 ELSE 0 END)
         / NULLIF(SUM(CASE WHEN h.income_range <> 'n/a' THEN 1 ELSE 0 END), 0)
         AS DECIMAL(5,1))                                                               AS pct_income_75k_plus
FROM seg s
JOIN dbo.dim_households h
    ON h.household_key = s.household_key
GROUP BY s.quintile
ORDER BY s.quintile;