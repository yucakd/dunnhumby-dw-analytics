-- 13 Report | Product report: sales, buyers, price, discount and ABC (Pareto) class per product
USE DunnhumbyAnalytics;
GO

IF OBJECT_ID('dbo.report_products', 'V') IS NOT NULL
    DROP VIEW dbo.report_products;
GO

CREATE VIEW dbo.report_products AS
WITH sales AS (
    SELECT
        product_key,
        SUM(sales_value)                                                   AS total_sales,
        SUM(quantity)                                                      AS total_units,
        COUNT(DISTINCT basket_id)                                          AS baskets,
        COUNT(DISTINCT household_key)                                      AS buyers,
        MIN(day_no)                                                        AS first_sale_day,
        MAX(day_no)                                                        AS last_sale_day,
        SUM(sales_value - retail_disc - coupon_match_disc)                 AS shelf_value,
        -SUM(retail_disc)                                                  AS loyalty_disc_amount,
        SUM(CASE WHEN display_desc <> 'No Promotion Record' THEN 1 ELSE 0 END) AS promo_lines,
        COUNT(*)                                                           AS lines
    FROM dbo.fact_sales
    WHERE is_sale = 1
    GROUP BY product_key
),
ranked AS (
    SELECT
        *,
        SUM(total_sales) OVER (ORDER BY total_sales DESC, product_key
                               ROWS UNBOUNDED PRECEDING)
            / SUM(total_sales) OVER ()                                     AS cumulative_share
    FROM sales
)
SELECT
    p.product_id,
    p.department,
    p.commodity,
    p.sub_commodity,
    p.brand,
    p.manufacturer,
    p.package_size,
    r.total_sales,
    r.total_units,
    r.baskets,
    r.buyers,
    CAST(r.shelf_value / NULLIF(r.total_units, 0) AS DECIMAL(10,2))        AS avg_shelf_price,
    CAST(100.0 * r.loyalty_disc_amount / NULLIF(r.shelf_value, 0) AS DECIMAL(5,2)) AS loyalty_disc_rate_pct,
    CAST(100.0 * r.promo_lines / r.lines AS DECIMAL(5,2))                  AS pct_lines_with_promo_record,
    r.first_sale_day,
    r.last_sale_day,
    CAST(100.0 * r.cumulative_share AS DECIMAL(5,2))                       AS cumulative_sales_pct,
    CASE
        WHEN r.cumulative_share <= 0.80 THEN 'A (top 80% of sales)'
        WHEN r.cumulative_share <= 0.95 THEN 'B (next 15%)'
        ELSE                                 'C (last 5%)'
    END                                                                    AS abc_class
FROM ranked r
JOIN dbo.dim_products p
    ON p.product_key = r.product_key
WHERE p.is_coupon_adjustment = 0;
GO


-- 13 Report | Where is the long tail? ABC mix and average sales per product by department (top 10 by sales)
USE DunnhumbyAnalytics;

SELECT TOP 10
    department,
    COUNT(*)                                                                           AS products,
    CAST(SUM(total_sales) AS DECIMAL(18,2))                                            AS total_sales,
    CAST(100.0 * SUM(CASE WHEN abc_class LIKE 'A%' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_a_products,
    CAST(100.0 * SUM(CASE WHEN abc_class LIKE 'C%' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS pct_c_products,
    CAST(SUM(total_sales) / COUNT(*) AS DECIMAL(10,2))                                 AS avg_sales_per_product
FROM dbo.report_products
GROUP BY department
ORDER BY total_sales DESC;


-- 13 Report | Is the long tail persistent or transient? Buyers and selling lifespan by ABC class
USE DunnhumbyAnalytics;

SELECT
    abc_class,
    COUNT(*)                                                                          AS products,
    CAST(AVG(buyers * 1.0) AS DECIMAL(10,1))                                          AS avg_buyers,
    CAST(100.0 * SUM(CASE WHEN buyers = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))
                                                                                      AS pct_single_buyer,
    CAST(100.0 * SUM(CASE WHEN last_sale_day - first_sale_day < 60 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))
                                                                                      AS pct_sold_within_60_days,
    CAST(100.0 * SUM(CASE WHEN last_sale_day - first_sale_day >= 600 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))
                                                                                      AS pct_sold_over_600_days
FROM dbo.report_products
GROUP BY abc_class
ORDER BY abc_class;