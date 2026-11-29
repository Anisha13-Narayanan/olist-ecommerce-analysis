# Olist E-commerce Performance Analysis
SQL (PostgreSQL) + Power BI. Status: SQL analysis complete (7 queries); Power BI dashboard next.

## Business problem
An online marketplace wants to know where revenue comes from, why some customers leave poor reviews, and which sellers or regions need attention.

## Data source and license
Olist Brazilian E-Commerce dataset (Kaggle), about 9 linked tables. Data is not included in this repo; download it from Kaggle and check the license on the dataset page.

## Tools
PostgreSQL 15, pgAdmin 4, Power BI Desktop.

## Method
1. Loaded the 9 CSV files into PostgreSQL (schema in `sql/00_schema.sql`).
2. Validated row counts, nulls and duplicate risks (`docs/data_checks.md`).
3. Wrote numbered SQL queries (`sql/`) and saved outputs in `results/`.
4. Built a Power BI dashboard (`dashboard/`).

## Definitions
- Revenue = sum of item price on delivered orders, by purchase month (BRL, excludes freight).
- Repeat customer = customer_unique_id with more than one order (customer_id is per order).
- Trend analysis uses Jan 2017 to Aug 2018 (full months only).

## Key results
- Revenue grew about 141% year over year (Jan-Aug 2018 vs 2017) but has been flat since March 2018.
- Top 10 categories = 62.4% of revenue; no category above 9.3%.
- Late orders (about 6.7%) average 1.7-3.3 stars vs 4.29 for on-time orders.
- Only about 3.0% of customers bought more than once.
- Late-delivery rate is highest in AL (21.4%), MA (17.4%) and SE (15.2%); RJ has the largest impact by volume (12.1% late).
- 10 of the top 100 sellers are flagged for review (about 539k BRL of revenue).
Full details in `insights.md`.

## Recommendations
1. Treat customer retention as the main growth gap.
2. Reduce long delays (4+ days) first, and set delivery estimates by region.
3. Review logistics for RJ and the north-east states.
4. Start a seller review with the 10 flagged top sellers.

## Limitations
- Data covers Sep 2016 to Aug 2018; 2016 months are incomplete.
- 8 delivered orders have no delivery date and are excluded from delay analysis.

## How to reproduce
1. `CREATE DATABASE olist;` then run `sql/00_schema.sql`.
2. Import the CSVs in the order: customers, sellers, category_translation, products, orders, order_items, order_payments, order_reviews, geolocation.
3. Run the numbered SQL files in order.

## Folder structure
sql/, results/, docs/ (data_checks.md, er_diagram.png), dashboard/, screenshots/, insights.md
