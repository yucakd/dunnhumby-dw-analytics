-- 12 Report | Household report: demographics, spend, frequency, recency and campaign behavior in one view
USE DunnhumbyAnalytics;
GO

IF OBJECT_ID('dbo.report_households', 'V') IS NOT NULL
    DROP VIEW dbo.report_households;
GO

CREATE VIEW dbo.report_households AS
WITH sales AS (
    SELECT
        household_key,
        SUM(sales_value)                                                    AS total_sales,
        COUNT(DISTINCT basket_id)                                           AS total_baskets,
        COUNT(DISTINCT day_no)                                              AS shopping_days,
        MIN(day_no)                                                         AS first_day,
        MAX(day_no)                                                         AS last_day,
        COUNT(DISTINCT CASE WHEN is_coupon_used = 1 THEN basket_id END)     AS coupon_baskets
    FROM dbo.fact_sales
    WHERE is_sale = 1
    GROUP BY household_key
),
camp AS (
    SELECT
        household_key,
        COUNT(*)               AS campaigns_received,
        SUM(coupons_redeemed)  AS coupons_redeemed
    FROM dbo.fact_campaign_performance
    GROUP BY household_key
),
seg AS (
    SELECT *, NTILE(5) OVER (ORDER BY total_sales DESC) AS spend_quintile
    FROM sales
)
SELECT
    h.household_id,
    h.age_group,
    h.income_range,
    h.household_size,
    h.has_kids,
    h.homeowner_status,
    h.has_demographics,
    s.total_sales,
    s.total_baskets,
    CAST(s.total_sales / s.total_baskets AS DECIMAL(10,2))                  AS avg_basket_value,
    s.shopping_days,
    s.first_day,
    s.last_day,
    (SELECT MAX(day_no) FROM dbo.fact_sales) - s.last_day                   AS recency_days,
    CAST(100.0 * s.coupon_baskets / s.total_baskets AS DECIMAL(5,2))        AS pct_baskets_with_coupon,
    COALESCE(c.campaigns_received, 0)                                       AS campaigns_received,
    COALESCE(c.coupons_redeemed, 0)                                         AS coupons_redeemed,
    s.spend_quintile,
    CASE s.spend_quintile
        WHEN 1 THEN 'Top 20%'
        WHEN 2 THEN 'High'
        WHEN 3 THEN 'Medium'
        WHEN 4 THEN 'Low'
        ELSE        'Minimal'
    END                                                                     AS spend_segment
FROM seg s
JOIN dbo.dim_households h
    ON h.household_key = s.household_key
LEFT JOIN camp c
    ON c.household_key = s.household_key;
GO