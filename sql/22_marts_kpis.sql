CREATE SCHEMA IF NOT EXISTS marts;

CREATE OR REPLACE VIEW marts.kpi_sales AS
SELECT
  d.full_date,
  SUM(fs.revenue) AS revenue,
  SUM(fs.quantity) AS units,
  COUNT(DISTINCT fs.order_id) AS orders,
  CASE WHEN COUNT(DISTINCT fs.order_id)=0 THEN 0
       ELSE SUM(fs.revenue)::NUMERIC / COUNT(DISTINCT fs.order_id) END AS aov
FROM dwh.fact_sales fs
JOIN dwh.dim_date d ON fs.date_key = d.date_key
GROUP BY d.full_date;

CREATE OR REPLACE VIEW marts.kpi_products AS
SELECT dp.sku, dp.category, dp.size, dp.color,
       SUM(fs.quantity) AS units, SUM(fs.revenue) AS revenue
FROM dwh.fact_sales fs
JOIN dwh.dim_products dp ON fs.product_key = dp.product_key
GROUP BY dp.sku, dp.category, dp.size, dp.color
ORDER BY revenue DESC;

CREATE OR REPLACE VIEW marts.kpi_geo AS
SELECT dg.ship_country, dg.ship_state, dg.ship_city,
       SUM(fs.revenue) AS revenue, SUM(fs.quantity) AS units,
       SUM(CASE WHEN fs.delivered_flag THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0) AS delivered_rate,
       SUM(CASE WHEN fs.cancel_flag THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)     AS cancel_rate
FROM dwh.fact_sales fs
JOIN dwh.dim_customer_geo dg ON fs.geo_key = dg.geo_key
GROUP BY dg.ship_country, dg.ship_state, dg.ship_city;

CREATE OR REPLACE VIEW marts.kpi_fulfilment AS
SELECT df.sales_channel, df.fulfilment, df.ship_service_level,
       SUM(fs.revenue) AS revenue, SUM(fs.quantity) AS units,
       SUM(CASE WHEN fs.delivered_flag THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0) AS delivered_rate,
       SUM(CASE WHEN fs.cancel_flag THEN 1 ELSE 0 END)::NUMERIC/NULLIF(COUNT(*),0)     AS cancel_rate
FROM dwh.fact_sales fs
JOIN dwh.dim_fulfilment df ON fs.fulfilment_key = df.fulfilment_key
GROUP BY df.sales_channel, df.fulfilment, df.ship_service_level
ORDER BY revenue DESC;