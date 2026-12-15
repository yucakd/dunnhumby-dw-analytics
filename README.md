# Dunnhumby Retail Analysis

SQL exploratory analysis and a 5-page Power BI dashboard on the Dunnhumby *The Complete Journey* star schema: sales trends, household segments, product performance and coupon campaign effectiveness.

The analysis runs on top of the star schema built in the companion repository, [dunnhumby-data-warehouse](https://github.com/yucakd/dunnhumby-data-warehouse) (SQL Server, Bronze → Silver → Gold). The exploratory part follows the structure of the Data With Baraa SQL data analytics series (database, dimensions, date and measures exploration, magnitude and ranking analysis), extended with time, performance, segmentation and campaign analysis.

---

## The Data

Two years of shopping history from **2,500 households** of a retailer: 2.6 million receipt lines, 92,353 products, and the direct-marketing campaigns and coupons the households received. See the warehouse repository for the full source description and the data model.

| Table | Grain |
|---|---|
| `fact_sales` | One row per basket line |
| `fact_coupon_redemptions` | One row per coupon redemption |
| `fact_campaign_performance` | One row per household × campaign received (sales before and during the campaign) |
| `dim_products`, `dim_households`, `dim_campaigns`, `dim_date` | Product, household, campaign and study-day dimensions |

---

## Analysis Scripts

| # | Script | Question it answers |
|---|---|---|
| 01 | `01_Database_Exploration.sql` | Which tables and columns does the analysis database contain? |
| 02 | `02_Dimensions_Exploration.sql` | How is the product hierarchy structured, and what campaign types exist? |
| 03 | `03_Date_Exploration.sql` | What day range do sales, redemptions and campaigns cover? |
| 04 | `04_Measures_Exploration.sql` | What are the key business metrics, and which departments distort quantity? |
| 05 | `05_Magnitude_Analysis.sql` | How do sales split by department, income range and household size? |
| 06 | `06_Ranking_Analysis.sql` | Which commodities and households rank highest, and how concentrated are sales? |
| 07 | `07_Change_Over_Tıme_Analysis.sql` | How do sales, baskets and active households change month by month, and when did households first appear? |
| 08 | `08_Performance_Analysis.sql` | Year-over-year change by department; is growth driven by price or volume; how did discount intensity change? |
| 09 | `09-Part_to_Whole_Analysis.sql` | Where do discounts concentrate, and what is the private-label share by department? |
| 10 | `10_Segmentation_Analysis.sql` | Who are the top spenders (spend quintiles) and how do their demographics and behavior differ? |
| 11 | `11_Campaign_Analysis.sql` | Do households spend more during campaigns, and what is the lift of display and mailer promotions? |
| 12 | `12_Household_Report.sql` | One view per household: demographics, spend, frequency, recency, campaign behavior |
| 13 | `13_Product_Report.sql` | One view per product: sales, buyers, price, discount and ABC class |
| – | `init_database_tables.sql` | Creates `DunnhumbyAnalytics` and copies the Gold views as tables |

Scripts 12 and 13 create the `report_households` and `report_products` views that feed the dashboard.

---

## Dashboard

A 5-page Power BI report on the `DunnhumbyAnalytics` database.




### 01 - Overview
![Overview](dashboard/01-Overview.png)

### 02 - Household Analysis
![Households](dashboard/02-Households.png)

### 03 - Product Analysis
![Products](dashboard/03-Products.png)

### 04 - Time Trend
![Time Trend](dashboard/04-Time_Trend.png)

### 05 - Campaign Analysis
![Campaigns](dashboard/05-Campaigns.png)


| Page | Focus | Main visuals |
|---|---|---|
| **Overview** | How is the business doing? | KPI cards (sales, baskets, households, average basket, loyalty discount %), top-20% households sales share, sales share by spend segment and department, average sales per day by study month |
| **Households** | Who spends how much? | Sales per household by income range and age group, sales share by kids, spend segment profile |
| **Products** | What sells? | Top commodities, brand share (private vs national), ABC class, commodity table |
| **Time Trend** | How do sales evolve? | Sales vs previous year, YoY % by study month, cumulative sales, baskets and average basket value |
| **Campaigns** | Do campaigns work? | Sales lift redeemers vs non-redeemers by campaign type, coupons redeemed by campaign, coupon basket % by month, sales by promotion group |

<!-- Add dashboard screenshots here, for example: ![Overview](docs/dashboard_overview.png) -->

---

## Key Findings

- **Scale:** about **$8.06M** in sales from 2,500 households and 275,889 baskets. The average basket is about **$29**, with about 9 items per basket, and each household made roughly 110 shopping trips in two years.
- **Revenue is concentrated in a few departments:** `GROCERY` accounts for about 51% of sales and `DRUG GM` for about 13%. The ten largest commodities (soft drinks, beef, milk, cheese and similar staples) make up about 26% of merchandise sales.
- **Sales are concentrated in a minority of households:** the top 10% of households generate about **34%** of sales, the top 20% about **53%** and the bottom 50% only about 16%. No single household is critical though: the top spender represents under 0.5% of sales.
- **Household size matters more than income.** Spend per household rises steadily with household size ($5,032 for one person to $6,699 for five or more), while spend per person falls. Higher-income households (125K+) spend more, but those groups are small.
- **Households with demographic data spend about 2.7× more** than households without ($5,615 vs $2,095 per household). Demographic findings therefore describe a more active part of the customer base.
- **Fuel distorts unit counts.** `KIOSK-GAS` and `MISC SALES TRAN` make up about 99% of all units but only about 8% of sales, so quantity and basket-size metrics exclude them.
- **Promotion records are sparse:** only about 22% of sales lines match a weekly display or mailer record, and every record contains at least one promotion, so a missing record most likely means the product was not promoted that week.

---

## Methodology Notes

- **Sales analysis uses `is_sale = 1`** (quantity > 0). Rows with quantity 0 are coupon adjustment records.
- **Quantity-based metrics exclude fuel and miscellaneous transactions** (`is_non_merchandise`); revenue metrics keep them.
- **The source has no calendar dates**, only study days (1–711). `study_month` is an approximation (365/12-day blocks), and the first months are excluded from year-over-year and segmentation analysis because households were still joining the data.
- **Demographics exist for 801 of 2,500 households.** Households without them appear as `n/a`.
- **Campaign analysis compares each household's spend during a campaign with an equally long period before it.** Campaigns whose window extends past the end of the data are excluded, and campaign periods overlap, so absolute campaign sales are never summed across campaigns. Households that redeem coupons are self-selected (typically more engaged), so the redeemer vs non-redeemer gap is not a causal effect.
- **Promotion lift compares the same product in the same store** across weeks with and without a promotion record. It is observational and does not control for price changes or seasonality.

---

## How to Run

Requirements: SQL Server, SQL Server Management Studio and Power BI Desktop.

1. Build the warehouse by following the [dunnhumby-data-warehouse](https://github.com/yucakd/dunnhumby-data-warehouse) repository.
2. Run `init_database_tables.sql` to create `DunnhumbyAnalytics` and copy the Gold views as tables.
3. Run scripts `01` to `11` in any order, and `12` and `13` to create the report views.
4. Open the Power BI file. The data source is the `DunnhumbyAnalytics` database on a local SQL Server instance, so refreshing the report requires the database from step 2.

---

## Tech Stack

SQL Server · T-SQL · Power BI (DAX)


---

## Connect with Me

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-blue?logo=linkedin)](https://www.linkedin.com/in/do%C4%9Fukan-yucak-618313434/)
