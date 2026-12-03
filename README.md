# Olist E-Commerce End-to-End Business & Operations Analytics

An end-to-end Data Analytics project analyzing **99,433 orders** (`R$13.59M` total revenue) from the Brazilian E-Commerce Public Dataset by Olist. Built using **T-SQL (SQL Server)** for data cleaning, star-schema modeling, and customer/SLA metric engineering, and **Power BI** for interactive executive reporting.

[Download Power BI (.pbix) via Google Drive][https://drive.google.com/drive/folders/1v5H5ZyE8G3hHpdUoDpUPRZ3gVQ7JWzbA?usp=sharing]
---

## 1. Business Objectives
* **Executive Sales Performance:** Track revenue growth, order volume, Average Order Value (AOV), seasonal peaks, and top-performing product categories and states.
* **Customer Segmentation & Retention:** Identify high-value and at-risk customer segments using RFM modeling and evaluate long-term repeat purchase behavior via Cohort Analysis.
* **Logistics SLA & Customer Satisfaction:** Quantify how delivery delays impact customer review scores and pinpoint geographic logistics bottlenecks.

---

## 2. Data Pipeline & Architecture
1. **Data Cleaning & Star Schema Modeling (T-SQL / SQL Server):**
   * Built modular analytical views (`vw_fact_orders`, `vw_fact_orders_items`, `vw_dim_customers`, `vw_dim_products`) separating order-level and item-level granularity to prevent revenue double-counting.
   * Deduplicated multi-review orders and standardized customer identity using `customer_unique_id` for accurate retention tracking.
2. **Advanced Analytical Engineering (T-SQL):**
   * **RFM Segmentation (`vw_customer_rfm`):** Scored customers using `NTILE(5)` across Recency, Frequency, and Monetary metrics into 5 actionable segments.
   * **Cohort Retention (`vw_cohort_retention`):** Calculated monthly acquisition cohorts (`2017-01` to `2018-06`) and retention rates using `FIRST_VALUE` and `DATEDIFF`.
   * **Delivery SLA (`vw_order_reviews_sla`):** Categorized orders into 5 SLA tiers comparing actual delivery timestamps against estimated delivery dates.
3. **Interactive Visualization (Power BI):**
   * Designed a 3-page interactive report with custom DAX measures, dynamic slicers (`Date`, `Brazil State`), and conditional formatting heatmaps.

---

## 3. Key Insights & Business Recommendations

### Page 1: Executive Analytics
![Executive Analytics](images/page1_executive_analytics.png)
* **Key Findings:** Generated **R$13.59M** in revenue across **99,433 orders** (`96,096` unique customers) with an AOV of **R$136.68** and an average review score of **4.16**. Monthly sales grew steadily and peaked during **Black Friday (Nov 2017)** at `R$1.01M`. Revenue is heavily concentrated in Southeast states (`SP`: `R$5.2M`, `RJ`: `R$1.8M`, `MG`: `R$1.6M`) and top categories (*Health & Beauty*, *Watches & Gifts*, *Bed, Bath & Table*).
* **Recommendation:** Allocate peak-season marketing budgets ahead of Q4 (October–November) and bundle high-margin accessories in top Southeast hubs to lift AOV.

### Page 2: Customer Segmentation & Cohort Retention
![Customer Segmentation & Cohort Retention](images/page2_rfm_cohort_retention.png)
* **Key Findings:** **Champions** (`16.80%` of customers) and **At Risk** (`15.83%` of customers) together account for **62.47% of total revenue** (`31.74%` and `30.73%`, respectively). However, monthly cohort retention drops sharply below **1%** (`0.18% – 0.72%`) after Month 0, confirming an acquisition-heavy marketplace model.
* **Recommendation:** Launch automated win-back campaigns (targeted vouchers/reminders) for the **At Risk** segment to protect `30.73%` of revenue, while introducing loyalty incentives after the first purchase to improve Month 1–3 repeat rates.

### Page 3: SLA & Customer Satisfaction
![SLA & Customer Satisfaction](images/page3_sla_customer_satisfaction.png)
* **Key Findings:** While **91.89%** of orders arrived early or on time (`12.46` average delivery days), the **8.11%** late deliveries severely damaged customer satisfaction: average review scores dropped from **4.30** (*Early >3 days*) and **4.03** (*On-time*) down to **3.29** (*Late 1–3 days*) and **1.85** (*Late >3 days*). Delays are heavily concentrated in North/Northeast states such as **AL** (~24% late rate, `3.85` score) and **MA** (~20% late rate, `3.83` score).
* **Recommendation:** Partner with regional 3PL carriers in Northeast Brazil (`AL`, `MA`, `SE`, `BA`) to shorten line-haul transit times and flag high-risk delayed orders proactively for customer support intervention.

---

## 4. Repository Structure
```text
├── sql/            # T-SQL scripts for Star Schema, RFM, Cohort, and SLA views
├── powerbi/        # 3-page exported PDF report
├── images/         # High-resolution dashboard screenshots
└── README.md       # Project documentation and business findings
```
