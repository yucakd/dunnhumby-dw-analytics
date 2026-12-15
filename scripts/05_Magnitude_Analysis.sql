-- 05 Magnitude Analysis | Total sales and share by department 
USE DunnhumbyAnalytics;

SELECT TOP 15
    p.department,
    COUNT(DISTINCT p.product_key)                                   AS products_sold,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                       AS total_sales,
    CAST(100.0 * SUM(f.sales_value) 
         / SUM(SUM(f.sales_value)) OVER () AS DECIMAL(5,2))         AS pct_of_total_sales
FROM dbo.fact_sales f
JOIN dbo.dim_products p
    ON p.product_key = f.product_key
WHERE f.is_sale = 1
GROUP BY p.department
ORDER BY total_sales DESC;


-- 05 Magnitude Analysis | Sales per household by income range 
USE DunnhumbyAnalytics;

SELECT
    h.income_range,
    COUNT(DISTINCT f.household_key)                                         AS households,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                               AS total_sales,
    CAST(SUM(f.sales_value) / COUNT(DISTINCT f.household_key) AS DECIMAL(18,2)) AS sales_per_household
FROM dbo.fact_sales f
JOIN dbo.dim_households h
    ON h.household_key = f.household_key
WHERE f.is_sale = 1
GROUP BY h.income_range
ORDER BY CASE h.income_range
            WHEN 'Under 15K' THEN 1  WHEN '15-24K'   THEN 2
            WHEN '25-34K'    THEN 3  WHEN '35-49K'   THEN 4
            WHEN '50-74K'    THEN 5  WHEN '75-99K'   THEN 6
            WHEN '100-124K'  THEN 7  WHEN '125-149K' THEN 8
            WHEN '150-174K'  THEN 9  WHEN '175-199K' THEN 10
            WHEN '200-249K'  THEN 11 WHEN '250K+'    THEN 12
            ELSE 13
         END;


-- 05 Magnitude Analysis | Sales per household by household size 
USE DunnhumbyAnalytics;

SELECT
    h.household_size,
    COUNT(DISTINCT f.household_key)                                             AS households,
    CAST(SUM(f.sales_value) AS DECIMAL(18,2))                                   AS total_sales,
    CAST(SUM(f.sales_value) / COUNT(DISTINCT f.household_key) AS DECIMAL(18,2)) AS sales_per_household
FROM dbo.fact_sales f
JOIN dbo.dim_households h
    ON h.household_key = f.household_key
WHERE f.is_sale = 1
GROUP BY h.household_size
ORDER BY CASE h.household_size
            WHEN '1' THEN 1 WHEN '2' THEN 2 WHEN '3' THEN 3
            WHEN '4' THEN 4 WHEN '5+' THEN 5 ELSE 6
         END;