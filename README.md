# E-Commerce Business Intelligence
### Customer Retention, Revenue Optimization & Operational Analytics

An end-to-end data analytics project analyzing 800K+ transactions from a UK-based online gift retailer (Dec 2009 – Dec 2011) to uncover customer behavior patterns, revenue drivers, and actionable business recommendations.

Built with **Python** · **SQL** · **Power BI** · **DAX**

[**View Live Dashboard →**](https://app.powerbi.com/groups/me/reports/9f5313b6-2979-4cee-9469-050dd540781b/732f34e17d0d89e4f561?experience=power-bi)

---

## The Business Problem

The retailer had no visibility into customer lifetime value, churn risk, or revenue concentration patterns. Key questions:

- Who are our most valuable customers, and how do we retain them?
- Where is revenue being lost to churn?
- Which markets and products should we double down on?
- What operational patterns affect revenue?

## Dataset

**UCI Online Retail II** — 1,067,371 transaction records across 41 countries, 5,861 unique customers, and 4,624 products.

After cleaning (removing cancellations, null customer IDs, non-product stock codes, negative quantities, zero-price items): **802,679 rows** retained for analysis.

## Dashboard Preview

### Page 1 — Executive Overview
<img width="1277" height="726" alt="image" src="https://github.com/user-attachments/assets/404192ee-c8be-4b88-851c-36fc2f4b2d3b" />

### Page 2 — Customer Segmentation
<img width="1325" height="725" alt="image" src="https://github.com/user-attachments/assets/6ce5b949-577a-432c-bef4-e161b18fdd22" />

### Page 3 — Cohort Retention
<img width="1307" height="725" alt="image" src="https://github.com/user-attachments/assets/871c8045-6759-482f-a441-577986d3edb7" />

### Page 4 — Product Performance
<img width="1311" height="716" alt="image" src="https://github.com/user-attachments/assets/489cad21-5996-473c-b0df-50080200ef42" />

## Project Structure

```
├── 01_data_cleaning.ipynb          # Python/Pandas — data cleaning & quick EDA
├── retail_queries.sql              # MySQL — 30+ analytical queries
├── ecommerce_dashboard.pbix       # Power BI — 4-page interactive dashboard
├── Business_Recommendations_Memo.pdf  # 1-page strategic recommendations
├── screenshots/                    # Dashboard page screenshots
├── data/
│   ├── retail_cleaned.csv          # Cleaned dataset (802K rows)
│   ├── rfm_segments.csv            # RFM segmentation output
│   └── cohort_retention.csv        # Cohort retention data
└── README.md
```

## Analysis Layers

### Layer 1: Data Cleaning (Python)

Notebook: `01_data_cleaning.ipynb`

- Removed 19K cancellation records, 243K null customer IDs, non-product stock codes (postage, bank charges, manual adjustments)
- Filtered negative quantities and zero-price items
- Engineered `Revenue` column (Quantity × Price), fixed data types, stripped whitespace
- Quick EDA: monthly revenue trends, country distribution, order value patterns, day/hour analysis

### Layer 2: SQL Analysis (MySQL)

File: `retail_queries.sql` — 30+ queries covering:

**Revenue Analysis**
- Monthly revenue with MoM growth using `LAG()` window functions
- Revenue by country, day of week, and hour of day
- Quarterly YoY comparisons

**Customer Analysis**
- Spend distribution buckets, one-time vs repeat buyer segmentation
- Average days between repeat orders using `LAG()` over customer purchase history
- Top customer identification and new vs returning revenue splits

**RFM Segmentation**
- `NTILE(5)` window functions scoring Recency, Frequency, and Monetary dimensions
- 8 customer segments: Champions, Loyal, Potential Loyalists, New, At Risk, Can't Lose Them, Lost, Others
- Full segment profiling with avg metrics

**Cohort Retention**
- First-purchase cohort assignment via `MIN()` aggregation
- `PERIOD_DIFF()` for month-number calculation
- Retention matrix generation with `FIRST_VALUE()` for baseline percentages

### Layer 3: Power BI Dashboard (4 Pages)

**Page 1 — Executive Overview**
- KPI cards: £17.4M revenue, 5,861 customers, £476 AOV, 36,639 orders
- Monthly revenue trend (chronological), revenue by country (Top 10), revenue by day of week, top products

**Page 2 — Customer Segmentation**
- Donut chart: customer distribution across RFM segments
- Revenue bar chart: revenue contribution by segment
- Full segment breakdown table with recency, frequency, monetary averages

**Page 3 — Cohort Retention**
- Retention heatmap matrix: 25 monthly cohorts × 24 month periods
- Conditional formatting (blue gradient) showing retention decay patterns

**Page 4 — Product Performance**
- Treemap: revenue distribution across top 20 products
- Horizontal bar chart: top 10 products ranked by revenue
- Product breakdown table with SKU, units sold, revenue, unique customers

### Layer 4: Business Recommendations

A 1-page strategic memo with prioritized, data-backed recommendations for stakeholders.

## Key Findings

| Metric | Value |
|--------|-------|
| Total Revenue | £17,438,960 |
| Customers | 5,861 across 41 countries |
| UK Revenue Share | 83.9% |
| Repeat Buyer Rate | 72% (generating 96.8% of revenue) |
| Avg Days Between Orders | 59.3 days |
| Champions (23% of customers) | Drive 69% of revenue (£12M) |
| At-Risk Recoverable Revenue | £1.5M (583 customers) |
| Fastest Growing Market | Australia (+341% YoY) |
| Peak Revenue Month | November |
| Peak Revenue Day | Thursday |

## Strategic Recommendations

1. **Launch At-Risk re-engagement campaign** — Target 583 at-risk customers with personalized win-back offers to recover up to £1.5M
2. **Implement Champion loyalty program** — Protect the 1,340 Champions generating 69% of revenue with tiered rewards
3. **Optimize the 60-day purchase cycle** — Deploy automated sequences timed to the natural 59-day repurchase interval
4. **Expand in high-growth international markets** — Australia (+341%) and Brazil (+326%) show strong momentum
5. **Address Saturday trading gap** — Near-zero Saturday revenue suggests untapped weekend demand

## Tools & Skills Demonstrated

| Tool | Usage |
|------|-------|
| **Python (Pandas)** | Data cleaning, EDA, feature engineering |
| **MySQL** | CTEs, window functions (LAG, NTILE, FIRST_VALUE), cohort analysis, RFM scoring |
| **Power BI** | Multi-page dashboard, DAX measures, conditional formatting, Top N filters |
| **DAX** | Calculated columns, measures (Total Revenue, AOV, Avg Revenue Per Customer) |

## How to Use

1. **Notebook**: Open `01_data_cleaning.ipynb` in Google Colab or Jupyter
2. **SQL**: Import `retail_cleaned.csv` into MySQL, then run `retail_queries.sql`
3. **Dashboard**: Open `ecommerce_dashboard.pbix` in Power BI Desktop (requires the CSV files in `data/`) or [view it online](https://app.powerbi.com/groups/me/reports/9f5313b6-2979-4cee-9469-050dd540781b/732f34e17d0d89e4f561?experience=power-bi)
4. **Memo**: View `Business_Recommendations_Memo.pdf` for the strategic summary

---

*Built as a portfolio project demonstrating end-to-end data analytics workflow — from raw data to business recommendations.*
