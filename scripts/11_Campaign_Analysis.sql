-- 11 Campaign Analysis | Spend before vs during campaign, by campaign type and coupon redemption
USE DunnhumbyAnalytics;

SELECT
    c.campaign_type,
    CASE WHEN f.is_redeemer = 1 THEN 'Redeemed coupon' ELSE 'No redemption' END AS group_name,
    COUNT(*)                                                                    AS household_campaign_rows,
    CAST(AVG(f.sales_before) AS DECIMAL(10,2))                                  AS avg_sales_before,
    CAST(AVG(f.sales_during) AS DECIMAL(10,2))                                  AS avg_sales_during,
    CAST(100.0 * (SUM(f.sales_during) - SUM(f.sales_before))
         / NULLIF(SUM(f.sales_before), 0) AS DECIMAL(6,2))                      AS pct_change
FROM dbo.fact_campaign_performance f
JOIN dbo.dim_campaigns c
    ON c.campaign_key = f.campaign_key
WHERE f.has_full_campaign_window = 1
GROUP BY c.campaign_type,
         CASE WHEN f.is_redeemer = 1 THEN 'Redeemed coupon' ELSE 'No redemption' END
ORDER BY c.campaign_type, group_name DESC;

-- 11 Campaign Analysis | Same comparison, restricted to households active in BOTH periods (removes survivorship bias)
USE DunnhumbyAnalytics;

SELECT
    c.campaign_type,
    CASE WHEN f.is_redeemer = 1 THEN 'Redeemed coupon' ELSE 'No redemption' END AS group_name,
    COUNT(*)                                                                    AS household_campaign_rows,
    CAST(AVG(f.sales_before) AS DECIMAL(10,2))                                  AS avg_sales_before,
    CAST(AVG(f.sales_during) AS DECIMAL(10,2))                                  AS avg_sales_during,
    CAST(100.0 * (SUM(f.sales_during) - SUM(f.sales_before))
         / NULLIF(SUM(f.sales_before), 0) AS DECIMAL(6,2))                      AS pct_change
FROM dbo.fact_campaign_performance f
JOIN dbo.dim_campaigns c
    ON c.campaign_key = f.campaign_key
WHERE f.has_full_campaign_window = 1
  AND f.sales_before > 0
  AND f.sales_during > 0
GROUP BY c.campaign_type,
         CASE WHEN f.is_redeemer = 1 THEN 'Redeemed coupon' ELSE 'No redemption' END
ORDER BY c.campaign_type, group_name DESC;

-- 11 Campaign Analysis | Diagnostic: how are sales lines distributed across promotion groups?
USE DunnhumbyAnalytics;

SELECT
    CASE WHEN display_desc = 'No Promotion Record'                              THEN 'No record'
         WHEN display_desc <> 'Not on Display' AND mailer_desc <> 'Not on Ad'   THEN 'Both'
         WHEN display_desc <> 'Not on Display'                                  THEN 'Display only'
         WHEN mailer_desc  <> 'Not on Ad'                                       THEN 'Ad only'
         ELSE 'Neither (recorded as not promoted)' END                          AS promo_group,
    COUNT(*)                                                                    AS sales_lines,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2))              AS pct_of_lines,
    CAST(SUM(sales_value) AS DECIMAL(18,2))                                     AS total_sales
FROM dbo.fact_sales
WHERE is_sale = 1
GROUP BY
    CASE WHEN display_desc = 'No Promotion Record'                              THEN 'No record'
         WHEN display_desc <> 'Not on Display' AND mailer_desc <> 'Not on Ad'   THEN 'Both'
         WHEN display_desc <> 'Not on Display'                                  THEN 'Display only'
         WHEN mailer_desc  <> 'Not on Ad'                                       THEN 'Ad only'
         ELSE 'Neither (recorded as not promoted)' END
ORDER BY sales_lines DESC;

-- 11 Campaign Analysis | Promotion lift: same product + same store, promoted weeks vs weeks with no promotion record
USE DunnhumbyAnalytics;

WITH psw AS (
    SELECT
        f.product_key,
        f.store_id,
        f.week_no,
        MAX(CASE WHEN f.display_desc = 'No Promotion Record'                            THEN 'No record'
                 WHEN f.display_desc <> 'Not on Display' AND f.mailer_desc <> 'Not on Ad' THEN 'Both'
                 WHEN f.display_desc <> 'Not on Display'                                THEN 'Display only'
                 WHEN f.mailer_desc  <> 'Not on Ad'                                     THEN 'Ad only'
                 ELSE 'Neither' END)                                                    AS promo_group,
        SUM(f.quantity)                                                                 AS units
    FROM dbo.fact_sales f
    JOIN dbo.dim_products p
        ON p.product_key = f.product_key
    WHERE f.is_sale = 1
      AND p.department NOT IN ('KIOSK-GAS', 'MISC SALES TRAN')
    GROUP BY f.product_key, f.store_id, f.week_no
),
ps AS (
    SELECT product_key, store_id, promo_group, AVG(units * 1.0) AS avg_units
    FROM psw
    GROUP BY product_key, store_id, promo_group
)
SELECT
    p.promo_group,
    COUNT(*)                                                    AS product_store_pairs,
    CAST(SUM(p.avg_units) / SUM(n.avg_units) AS DECIMAL(6,2))   AS lift_vs_no_record
FROM ps p
JOIN ps n
    ON  n.product_key = p.product_key
    AND n.store_id    = p.store_id
    AND n.promo_group = 'No record'
WHERE p.promo_group IN ('Ad only', 'Display only', 'Both')
GROUP BY p.promo_group
ORDER BY lift_vs_no_record DESC;