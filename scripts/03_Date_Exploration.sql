-- 03 Date Exploration | Find the day range of sales, redemptions and campaigns 
USE DunnhumbyAnalytics;

SELECT 'fact_sales' AS source, 
       MIN(day_no) AS first_day, 
       MAX(day_no) AS last_day, 
       COUNT(DISTINCT day_no) AS distinct_days
FROM dbo.fact_sales
UNION ALL
SELECT 'fact_coupon_redemptions', 
       MIN(day_no), 
       MAX(day_no), 
       COUNT(DISTINCT day_no)
FROM dbo.fact_coupon_redemptions
UNION ALL
SELECT 'dim_campaigns', 
       MIN(start_day), 
       MAX(end_day), 
       NULL
FROM dbo.dim_campaigns;


-- 03 Date Exploration | Campaigns that end after the sales data ends 
USE DunnhumbyAnalytics;

SELECT 
    campaign_id,
    campaign_type,
    start_day,
    end_day,
    end_day - (SELECT MAX(day_no) FROM dbo.fact_sales) AS days_beyond_data
FROM dbo.dim_campaigns
WHERE end_day > (SELECT MAX(day_no) FROM dbo.fact_sales)
ORDER BY start_day;