-- 09 Part-to-Whole | Where do the discounts concentrate? Discount rate and share by department (all rows, incl. coupon carrier lines)
USE DunnhumbyAnalytics;

SELECT TOP 10
    p.department,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                                    AS total_sales,
    CAST(100.0 * SUM(f.sales_value)
         / SUM(SUM(f.sales_value)) OVER () AS DECIMAL(5,2))                      AS pct_of_sales,
    CAST(100.0 * -SUM(f.retail_disc)
         / NULLIF(SUM(f.sales_value - f.retail_disc - f.coupon_match_disc), 0)
         AS DECIMAL(5,2))                                                        AS loyalty_disc_rate_pct,
    CAST(100.0 * SUM(f.retail_disc)
         / SUM(SUM(f.retail_disc)) OVER () AS DECIMAL(5,2))                      AS pct_of_all_loyalty_disc,
    CAST(100.0 * SUM(f.coupon_disc)
         / SUM(SUM(f.coupon_disc)) OVER () AS DECIMAL(5,2))                      AS pct_of_all_coupon_disc
FROM dbo.fact_sales f
JOIN dbo.dim_products p
    ON p.product_key = f.product_key
GROUP BY p.department
ORDER BY total_sales DESC;

-- 09 Part-to-Whole | Private label share and discount rate by department (top 10 by sales)
USE DunnhumbyAnalytics;

SELECT TOP 10
    p.department,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                                  AS total_sales,
    CAST(100.0 * SUM(CASE WHEN p.brand = 'Private' THEN f.sales_value END)
         / SUM(f.sales_value) AS DECIMAL(5,2))                                 AS pct_private_sales,
    CAST(100.0 * -SUM(CASE WHEN p.brand = 'Private' THEN f.retail_disc END)
         / NULLIF(SUM(CASE WHEN p.brand = 'Private'
                           THEN f.sales_value - f.retail_disc - f.coupon_match_disc END), 0)
         AS DECIMAL(5,2))                                                      AS private_disc_rate_pct,
    CAST(100.0 * -SUM(CASE WHEN p.brand = 'National' THEN f.retail_disc END)
         / NULLIF(SUM(CASE WHEN p.brand = 'National'
                           THEN f.sales_value - f.retail_disc - f.coupon_match_disc END), 0)
         AS DECIMAL(5,2))                                                      AS national_disc_rate_pct
FROM dbo.fact_sales f
JOIN dbo.dim_products p
    ON p.product_key = f.product_key
WHERE f.is_sale = 1
  AND p.department <> 'n/a'
GROUP BY p.department
ORDER BY total_sales DESC;