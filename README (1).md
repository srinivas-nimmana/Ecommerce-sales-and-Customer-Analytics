# E-Commerce Sales & Customer Analytics Dashboard

End-to-end analytics project on real marketplace data: SQL aggregation, a Python cleaning workflow, regional trend analysis, RFM customer segmentation, and an interactive 6-KPI Power BI dashboard.

**Tools:** Python (Pandas, NumPy, Matplotlib, SciPy), SQL (MySQL), Power BI, Excel

![Dashboard](dashboard_screenshot.png)

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). The raw files are not included in this repo because of their size and the dataset's license. Download them from Kaggle to reproduce the project.

**Analysis scope:** delivered orders purchased between 2017-01-01 and 2017-06-30, which gives **13,933 orders** from **13,594 unique customers** across **5 regional markets**. The filter only selects rows. No values were edited or invented.

Brazil's 27 states were mapped to the 5 official regions: North, Northeast, Central-West, Southeast, South.

## Project workflow

1. **Filter** the dataset to the analysis window (13,933 delivered orders, plus their customers, items and payments).
2. **Load into MySQL** and build a state-to-region table and an `order_summary` view (one row per order). Aggregation queries cover revenue by region, monthly revenue by region and month-over-month growth.
3. **Clean with Python** using a repeatable script that fixes or flags each data-quality issue found in the window.
4. **Analyze trends** with a 7-day moving average on daily revenue, a weekday pattern, monthly revenue by region and a significance test on regional order values.
5. **Segment customers** with RFM analysis into 3 cohorts.
6. **Build the dashboard** in Power BI with 6 KPIs, region and month slicers, and supporting charts.

## Data cleaning

| Issue found | Rows affected | Treatment |
|---|---|---|
| Zip code prefixes missing leading zeros | 2,918 | Padded to 5 characters |
| Orders with no approval timestamp | 14 | Flagged, not dropped |
| Orders with no delivery date | 1 | Flagged, not dropped |
| Payments with a value of 0 or less | 2 | Removed |
| Orders where the payment total differs from items plus freight by more than 1 BRL | 67 | Flagged |
| Product categories in Portuguese | all | Translated to English, missing set to `unknown` |

The cleaning script processes the full window in about **6 seconds**. Doing the same tasks manually in Excel took about **[X minutes: fill in your measured time]**.

## Key findings

- **Revenue:** R$ 2.26M total (payment value, including freight) across 13,933 orders, with an average order value of R$ 162.31.
- **Regional concentration:** the Southeast generates about two thirds of orders (9,272) and revenue (R$ 1.42M).
- **Order value differs by region:** Northeast, Central-West and North have higher average orders than the Southeast and South. A Welch t-test comparing the Southeast and Northeast gives p ≈ 1.6e-8. Part of the gap may come from higher freight costs to distant regions, since revenue includes freight.
- **Growth:** monthly revenue rose from about R$ 128K in January 2017 to about R$ 490K in June, and the Southeast grew from about R$ 78K to R$ 320K per month.
- **Low repeat rate:** only 2.28% of customers (310) ordered more than once, which is typical for this marketplace.
- **Delivery:** 95.3% of delivered orders arrived on or before Olist's estimated delivery date.

| Region | Orders | Revenue (R$) | Avg order (R$) |
|---|---|---|---|
| Southeast | 9,272 | 1,421,696 | 153.33 |
| South | 2,169 | 343,215 | 158.24 |
| Northeast | 1,367 | 268,686 | 196.55 |
| Central-West | 761 | 150,546 | 197.83 |
| North | 364 | 77,315 | 212.40 |

## RFM segmentation

Customers are grouped by `customer_unique_id` (Olist assigns a new `customer_id` to every order, so grouping by it would hide repeat buyers). Recency and Monetary value are each split into 3 bands. Frequency is scored as repeat buyer or not, because 97.7% of customers ordered once. The three scores are summed and cut into 3 cohorts.

| Cohort | Customers | Avg days since last order | Avg spend (R$) | Revenue (R$) |
|---|---|---|---|---|
| High | 1,732 | 28 | 331 | 574,009 |
| Mid | 7,447 | 60 | 187 | 1,390,833 |
| Low | 4,415 | 106 | 67 | 296,616 |

## Dashboard

The Power BI dashboard (`ecommerce_dashboard.pbix`) has 6 KPI cards: revenue (incl. freight), total orders, average order value, unique customers, repeat customer rate and on-time delivery. It also includes revenue by region, customers by RFM cohort, monthly revenue by region, and slicers for region and month.

## Repository contents

| File | Description |
|---|---|
| `analysis.ipynb` | Cleaning, trend analysis, significance test, RFM and dashboard export |
| `Ecommerce_project_resume.sql` | Table creation, data load, region mapping, `order_summary` view and aggregation queries |
| `orders_clean.csv`, `customers_clean.csv`, `items_clean.csv`, `payments_clean.csv` | Cleaned tables for the analysis window |
| `order_master.csv` | One row per order, with region, revenue, delivery metrics and RFM cohort (feeds the dashboard) |
| `rfm_customers.csv` | One row per customer with recency, frequency, monetary value and cohort |
| `ecommerce_dashboard.pbix` | Power BI dashboard |
| `dashboard_screenshot.png` | Dashboard preview |

## How to reproduce

1. Download the Olist dataset from Kaggle and place the CSVs in a `data/raw/` folder.
2. Run the notebook from the top. Update the file paths at the start of each section to match your machine.
3. Optionally load the tables into MySQL with the SQL file.
4. Open `ecommerce_dashboard.pbix` in Power BI Desktop, or load `order_master.csv` to rebuild it.

## Limitations

- The window covers six months, so yearly seasonality can't be measured. The trend reflects marketplace growth during 2017.
- Revenue is total payment value and includes freight.
- On-time delivery compares against Olist's estimated delivery date, and excludes one order with no delivery date.
- RFM is a segmentation method, not a predictive model. The cohort thresholds are a design choice, not a statistical result.
- The significance test shows that average order values differ between the two regions tested. It does not say why.

## Author

Nimmana Sri Gowrav Srinivas, B.Tech in Electrical Engineering, IIT (ISM) Dhanbad
