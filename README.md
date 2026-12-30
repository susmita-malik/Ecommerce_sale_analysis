# 🛒 Amazon E-Commerce Sales Analysis

## 📌 Project Overview
This project analyzes 2022 Amazon sales data to understand sales performance, product trends, cancellations and delivery operations. Raw data is turned into business insights using **Excel, SQL Server and Power BI**.

## 🛠️ Tools & Technologies
- **Microsoft Excel (Power Query):** Data cleaning and transformation
- **SQL Server (SSMS):** Data querying and business analysis
- **Power BI:** Interactive dashboards and data visualization

## 📊 Dashboard

### Sales Overview
![Sales Overview](images/02_Amazon_sales%20overview_dashboard.png)

### Product Insights
![Product Insights](images/03_Amazon_product_insights_dashboard.png)

### Operations & Delivery
![Operations and Delivery](images/04_Amazon_operations%20%26%20delivery_dashboard.png)

[⬇️ Download the Power BI file](powerbi/Amazonsales_dashboard.pbix)

## 📂 Project Workflow

**1. Data Cleaning (Excel)**
- Imported and explored raw Amazon sales data
- Handled missing and inconsistent values
- Cleaned and transformed data using Power Query

**2. Data Analysis (SQL Server)**
- Calculated total sales and quantity
- Identified top-performing categories and products
- Analyzed monthly sales trends
- Examined shipping and fulfilment performance
- Compared B2B and non-B2B orders
- Analyzed promotional and non-promotional orders

**3. Data Visualization (Power BI)**
- Built a three-page interactive dashboard

## ❓ Key Business Questions

**1. Which categories drive revenue?**
Set (₹35M) and Kurta (₹19M) contribute about 77% of ₹70.29M net sales.

**2. How did sales change from April to June?**
Net sales fell about 18%, from ₹25.7M to ₹21.1M.

**3. How many orders were cancelled?**
14.3% of orders (about 17K).

**4. Who has more cancellations: Merchant or Amazon?**
Merchant orders, at about 18% compared with about 13% for Amazon.

**5. Which fulfilment method brings more sales?**
Amazon, with 72% of net sales.

**6. Which styles and sizes are most in demand?**
JNE3797 is the top style by net sales. M and L lead with about 20K units each.

## ✅ Recommendations
- Investigate why merchant orders are cancelled more often
- Check stock, promotions and demand behind the sales decline
- Keep Set and Kurta stocked in popular sizes

> **Note:** Net sales exclude cancelled and returned orders. Order and quantity counts include all orders.

## 💡 Key Learnings
- Practical experience in data cleaning and transformation
- Improved SQL querying, including CTEs and window functions
- Experience developing interactive Power BI dashboards
- Ability to turn business questions into data-driven insights

## 📁 Repository Structure
```

├── data/
├── excel/
│   ├── Amazon _sales_clean_powerquery.xlsx
│   └── Data_cleaning.md
├── sql/
│   ├── 01_business_performance_fundamentals.sql
│   ├── 02_product_and_customer_demand_analysis.sql
│   ├── 03_shipping_and_operations_analysis.sql
│   ├── 04_advanced_sales_analysis.sql
│   ├── 05_business_insights_and_risk_analysis.sql
│   └── sql_analysis.md
├── powerbi/
│   ├── Amazonsales_dashboard.pbix
│   └── Dashboards_insights.md
├── images/
└── README.md

```


## 📚 Project Documentation

Detailed documentation of each stage of this project is available below:

| Section | Documentation | Description |
|---|---|---|
| Excel | [Data Cleaning & Preparation](https://github.com/susmita-malik/Ecommerce_sale_analysis/blob/main/excel/Data_cleaning.md) | Data cleaning, missing value handling and data preparation using Power Query. |
| SQL | [SQL Analysis](https://github.com/susmita-malik/Ecommerce_sale_analysis/blob/main/sql/sql_analysis.md) | Five levels of SQL analysis, business queries and advanced SQL techniques. |
| Power BI | [Dashboard Insights](https://github.com/susmita-malik/Ecommerce_sale_analysis/blob/main/powerbi/Dashboards_insights.md) | Dashboard analysis, key business insights, metrics and recommendations. |
## 🗂️ Dataset
The full raw file is not included because of its size. A small raw sample and the cleaned data are in the `data` folder.

Source: [E-Commerce Sales Dataset on Kaggle](https://www.kaggle.com/datasets/thedevastator/unlock-profits-with-e-commerce-sales-data)


## 👩‍💻 About Me
**Susmita Malik**
Aspiring Data Analyst | Excel | SQL | Power BI | Python (learning)

I enjoy working with data, solving business problems and turning raw data into meaningful insights.

📧 [susmitamalikp@gmail.com](mailto:susmitamalikp@gmail.com)  
🔗 [LinkedIn](https://www.linkedin.com/in/susmita-malik-9206322a1/)






