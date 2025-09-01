# 🛒 E-commerce Analytics Platform

A mini end-to-end analytics project where raw e-commerce sales data is ingested into **Postgres**, modeled for reporting, and visualized in **Metabase** (and optionally Power BI).  
The goal: practice building a real-world **data engineering + BI workflow** to answer key business questions like revenue growth, top products, and customer trends.

---

## 📌 Features
- **Postgres database** (via Docker) to store Amazon Sales data.  
- **Data modeling in Metabase**: defining fields (Date, Currency, Category) for clean dashboards.  
- **KPI dashboards** answering questions such as:
  - Total Revenue
  - Revenue Over Time (monthly/weekly)
  - Top Categories / Products
  - Revenue by City
  - Impact of Cancellations
- **Extensible design**: ready for more schemas (`raw`, `staging`, `marts`) and ETL pipelines.  
- Optional **Power BI** integration for richer dashboards & DAX measures.

---

## 🛠️ Tech Stack
- **Docker Compose** – container orchestration  
- **Postgres** – relational database for structured storage  
- **Metabase** – lightweight BI tool for modeling & visualization  
- **SQL (Postgres)** – schema design & sample data insertion  
- **Power BI** *(optional)* – advanced BI dashboards and business metrics  

---

## 🚀 Getting Started

### 1. Clone this repo
```bash
git clone https://github.com/<your-username>/ecom-analytics.git
cd ecom-analytics
