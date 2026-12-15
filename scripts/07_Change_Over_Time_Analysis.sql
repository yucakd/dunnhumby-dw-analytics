-- 07 Change Over Time | Monthly sales trend (study months, normalized per day)
USE DunnhumbyAnalytics;

WITH monthly AS (
    SELECT
        d.study_year,
        d.study_month,
        COUNT(DISTINCT f.day_no)                      AS days_in_data,
        SUM(f.sales_value)                            AS total_sales,
        COUNT(DISTINCT f.basket_id)                   AS baskets,
        COUNT(DISTINCT f.household_key)               AS active_households
    FROM dbo.fact_sales f
    JOIN dbo.dim_date d
        ON d.day_no = f.day_no
    WHERE f.is_sale = 1
    GROUP BY d.study_year, d.study_month
)
SELECT
    study_year,
    study_month,
    days_in_data,
    CAST(total_sales AS DECIMAL(18,2))                          AS total_sales,
    CAST(total_sales / days_in_data AS DECIMAL(18,2))           AS sales_per_day,
    baskets,
    active_households,
    CAST(total_sales / baskets AS DECIMAL(18,2))                AS avg_basket_value,
    CAST(100.0 * (total_sales / days_in_data
          - LAG(total_sales / days_in_data) OVER (ORDER BY study_month))
          / NULLIF(LAG(total_sales / days_in_data) OVER (ORDER BY study_month), 0)
          AS DECIMAL(6,2))                                      AS pct_change_sales_per_day
FROM monthly
ORDER BY study_month;

-- 07 Change Over Time | When did each household first appear in the data? (explains the ramp-up)
USE DunnhumbyAnalytics;

WITH first_purchase AS (
    SELECT
        household_key,
        MIN(day_no) AS first_day
    FROM dbo.fact_sales
    WHERE is_sale = 1
    GROUP BY household_key
)
SELECT
    d.study_month,
    COUNT(*)                                                          AS new_households,
    SUM(COUNT(*)) OVER (ORDER BY d.study_month)                       AS cumulative_households,
    CAST(100.0 * SUM(COUNT(*)) OVER (ORDER BY d.study_month)
         / SUM(COUNT(*)) OVER () AS DECIMAL(5,2))                     AS cumulative_pct
FROM first_purchase fp
JOIN dbo.dim_date d
    ON d.day_no = fp.first_day
GROUP BY d.study_month
ORDER BY d.study_month;

