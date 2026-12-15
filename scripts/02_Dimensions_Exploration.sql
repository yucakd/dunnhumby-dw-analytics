-- 02 Dimensions Exploration | Explore the product hierarchy by department 
USE DunnhumbyAnalytics;

SELECT 
    department,
    COUNT(DISTINCT commodity)     AS commodities,
    COUNT(DISTINCT sub_commodity) AS sub_commodities,
    COUNT(*)                      AS products
FROM dbo.dim_products
GROUP BY department
ORDER BY products DESC;

-- 02 Dimensions Exploration | Explore campaigns by type 
USE DunnhumbyAnalytics;

SELECT 
    campaign_type,
    COUNT(*)                 AS campaigns,
    MIN(duration_days)       AS min_duration_days,
    MAX(duration_days)       AS max_duration_days,
    AVG(coupons_available)   AS avg_coupons_available,
    AVG(products_covered)    AS avg_products_covered
FROM dbo.dim_campaigns
GROUP BY campaign_type
ORDER BY campaign_type;