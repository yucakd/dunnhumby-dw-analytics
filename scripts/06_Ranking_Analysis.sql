-- 06 Ranking Analysis | Top 10 commodities by sales, excluding non-merchandise
USE DunnhumbyAnalytics;

SELECT *
FROM (
    SELECT
        p.department,
        p.commodity,
        CAST(SUM(f.sales_value) AS DECIMAL(18,2))   AS total_sales,
        RANK() OVER (ORDER BY SUM(f.sales_value) DESC) AS rank_sales
    FROM dbo.fact_sales f
    JOIN dbo.dim_products p
        ON p.product_key = f.product_key
    WHERE f.is_sale = 1
      AND p.is_non_merchandise = 0
    GROUP BY p.department, p.commodity
) t
WHERE rank_sales <= 10;

-- 06 Ranking Analysis | Top 10 households by sales 
USE DunnhumbyAnalytics;

SELECT *
FROM (
    SELECT
        h.household_id,
        h.has_demographics,
        CAST(SUM(f.sales_value) AS DECIMAL(18,2))                             AS total_sales,
        COUNT(DISTINCT f.basket_id)                                           AS baskets,
        CAST(100.0 * SUM(f.sales_value) 
             / SUM(SUM(f.sales_value)) OVER () AS DECIMAL(5,2))               AS pct_of_total_sales,
        RANK() OVER (ORDER BY SUM(f.sales_value) DESC)                        AS rank_sales
    FROM dbo.fact_sales f
    JOIN dbo.dim_households h
        ON h.household_key = f.household_key
    WHERE f.is_sale = 1
    GROUP BY h.household_id, h.has_demographics
) t
WHERE rank_sales <= 10;



-- 06 Ranking Analysis | Household sales concentration by decile 
USE DunnhumbyAnalytics;

WITH household_sales AS (
    SELECT
        household_key,
        SUM(sales_value) AS total_sales
    FROM dbo.fact_sales
    WHERE is_sale = 1
    GROUP BY household_key
),
ranked AS (
    SELECT
        total_sales,
        NTILE(10) OVER (ORDER BY total_sales DESC) AS decile   -- 1 = highest spenders (en çok harcayanlar)
    FROM household_sales
)
SELECT
    decile,
    COUNT(*)                                                                        AS households,
    CAST(SUM(total_sales) AS DECIMAL(18,2))                                         AS total_sales,
    CAST(100.0 * SUM(total_sales) / SUM(SUM(total_sales)) OVER () AS DECIMAL(5,2))  AS pct_of_total_sales,
    CAST(100.0 * SUM(SUM(total_sales)) OVER (ORDER BY decile)
         / SUM(SUM(total_sales)) OVER () AS DECIMAL(5,2))                           AS cumulative_pct
FROM ranked
GROUP BY decile
ORDER BY decile;