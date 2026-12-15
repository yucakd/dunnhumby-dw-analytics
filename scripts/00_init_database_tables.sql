-- DunnhumbyAnalytics | Create analysis database and materialize gold views as tables
CREATE DATABASE DunnhumbyAnalytics;
GO
USE DunnhumbyAnalytics;
GO

-- Dimensions 
SELECT * INTO dbo.dim_products   FROM DunnhumbyDataWarehouse.gold.dim_products;
SELECT * INTO dbo.dim_households FROM DunnhumbyDataWarehouse.gold.dim_households;
SELECT * INTO dbo.dim_campaigns  FROM DunnhumbyDataWarehouse.gold.dim_campaigns;
SELECT * INTO dbo.dim_date       FROM DunnhumbyDataWarehouse.gold.dim_date;

-- Facts (olgular), fact_sales and fact_campaign_performance may take a few minutes
SELECT * INTO dbo.fact_sales                FROM DunnhumbyDataWarehouse.gold.fact_sales;
SELECT * INTO dbo.fact_coupon_redemptions   FROM DunnhumbyDataWarehouse.gold.fact_coupon_redemptions;
SELECT * INTO dbo.fact_campaign_performance FROM DunnhumbyDataWarehouse.gold.fact_campaign_performance;