-- 04 Measures Exploration | Generate a report of the key business metrics 
USE DunnhumbyAnalytics;

SELECT 'Total Sales'                AS measure_name, CAST(SUM(sales_value) AS DECIMAL(18,2)) AS measure_value FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Total Quantity',            SUM(quantity)                  FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Average Sales per Line',    CAST(AVG(sales_value) AS DECIMAL(18,2)) FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Total Baskets',             COUNT(DISTINCT basket_id)      FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Total Households',          COUNT(DISTINCT household_key)  FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Total Products Sold',       COUNT(DISTINCT product_key)    FROM dbo.fact_sales WHERE is_sale = 1
UNION ALL
SELECT 'Total Products in Catalog', COUNT(*)                       FROM dbo.dim_products
UNION ALL
SELECT 'Total Coupon Redemptions',  COUNT(*)                       FROM dbo.fact_coupon_redemptions
UNION ALL
SELECT 'Total Coupon Discount',     CAST(ABS(SUM(coupon_disc)) AS DECIMAL(18,2)) FROM dbo.fact_sales;

-- 04 Measures Exploration | Find which departments inflate total quantity 
USE DunnhumbyAnalytics;

SELECT TOP 10
    p.department,
    SUM(f.quantity)                                                   AS total_quantity,
    CAST(100.0 * SUM(f.quantity) 
         / (SELECT SUM(quantity) FROM dbo.fact_sales WHERE is_sale = 1) AS DECIMAL(5,2)) AS pct_of_total_quantity,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                         AS total_sales
FROM dbo.fact_sales f
JOIN dbo.dim_products p
    ON p.product_key = f.product_key
WHERE f.is_sale = 1
GROUP BY p.department
ORDER BY total_quantity DESC;