-- 08 Performance | Year-over-year change by department (same months: 5-11 vs 17-23)
USE DunnhumbyAnalytics;

WITH dept AS (
    SELECT
        p.department,
        SUM(CASE WHEN d.study_month BETWEEN 5  AND 11 THEN f.sales_value END) AS sales_year1,
        SUM(CASE WHEN d.study_month BETWEEN 17 AND 23 THEN f.sales_value END) AS sales_year2
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    JOIN dbo.dim_products p
        ON p.product_key = f.product_key
    WHERE f.is_sale = 1
      AND (d.study_month BETWEEN 5 AND 11 OR d.study_month BETWEEN 17 AND 23)
    GROUP BY p.department
)
SELECT
    department,
    CAST(sales_year1 AS DECIMAL(18,2))                                      AS sales_year1,
    CAST(sales_year2 AS DECIMAL(18,2))                                      AS sales_year2,
    CAST(sales_year2 - sales_year1 AS DECIMAL(18,2))                        AS change_amount,
    CAST(100.0 * (sales_year2 - sales_year1) / sales_year1 AS DECIMAL(6,2)) AS pct_change,
    CAST(100.0 * (sales_year2 - sales_year1)
         / SUM(sales_year2 - sales_year1) OVER () AS DECIMAL(6,2))          AS share_of_total_change
FROM dept
WHERE sales_year1 >= 1000
ORDER BY change_amount DESC;

-- 08 Performance | Is the growth price or volume? Fixed-basket price change (periods: months 5-11 vs 17-23)
USE DunnhumbyAnalytics;

WITH prod AS (
    SELECT
        f.product_key,
        SUM(CASE WHEN d.study_month BETWEEN 5  AND 11 THEN f.quantity END) AS qty1,
        SUM(CASE WHEN d.study_month BETWEEN 17 AND 23 THEN f.quantity END) AS qty2,
        SUM(CASE WHEN d.study_month BETWEEN 5  AND 11
                 THEN f.sales_value - f.retail_disc - f.coupon_match_disc END) AS shelf1,
        SUM(CASE WHEN d.study_month BETWEEN 17 AND 23
                 THEN f.sales_value - f.retail_disc - f.coupon_match_disc END) AS shelf2
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    JOIN dbo.dim_products p
        ON p.product_key = f.product_key
    WHERE f.is_sale = 1
      AND p.department NOT IN ('KIOSK-GAS', 'MISC SALES TRAN')
      AND (d.study_month BETWEEN 5 AND 11 OR d.study_month BETWEEN 17 AND 23)
    GROUP BY f.product_key
)
SELECT
    COUNT(*)                                                              AS products_in_both_periods,
    CAST(100.0 * (CAST(SUM(shelf2) AS FLOAT) / SUM(shelf1) - 1)
         AS DECIMAL(6,2))                                                 AS nominal_growth_pct,
    CAST(100.0 * (SUM(CAST(shelf2 AS FLOAT) / qty2 * qty1) / SUM(shelf1) - 1)
         AS DECIMAL(6,2))                                                 AS price_change_pct
FROM prod
WHERE qty1 > 0 AND qty2 > 0;

-- 08 Performance | Discount intensity: year 1 vs year 2 (months 5-11 vs 17-23, % of shelf value)
USE DunnhumbyAnalytics;

WITH lines AS (
    SELECT
        CASE WHEN d.study_month BETWEEN 5 AND 11 THEN 'Year 1 (months 5-11)'
             ELSE 'Year 2 (months 17-23)' END                               AS period,
        f.sales_value - f.retail_disc - f.coupon_match_disc                 AS shelf_value,
        f.retail_disc,
        f.coupon_disc,
        f.coupon_match_disc,
        f.is_coupon_used
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    JOIN dbo.dim_products p
        ON p.product_key = f.product_key
    WHERE f.is_sale = 1
      AND p.department NOT IN ('KIOSK-GAS', 'MISC SALES TRAN')
      AND (d.study_month BETWEEN 5 AND 11 OR d.study_month BETWEEN 17 AND 23)
)
SELECT
    period,
    CAST(SUM(shelf_value) AS DECIMAL(18,2))                              AS shelf_value,
    CAST(100.0 * -SUM(retail_disc)       / SUM(shelf_value) AS DECIMAL(5,2)) AS loyalty_disc_pct,
    CAST(100.0 * -SUM(coupon_disc)       / SUM(shelf_value) AS DECIMAL(5,2)) AS coupon_disc_pct,
    CAST(100.0 * -SUM(coupon_match_disc) / SUM(shelf_value) AS DECIMAL(5,2)) AS coupon_match_pct,
    CAST(100.0 * SUM(CAST(is_coupon_used AS INT)) / COUNT(*) AS DECIMAL(5,2)) AS pct_lines_with_coupon
FROM lines
GROUP BY period
ORDER BY period;    