-- Products
INSERT INTO dwh.dim_products (sku, design_no, category, size, color, stock)
SELECT DISTINCT i.sku, i.design_no, i.category, i.size, i.color, i.stock
FROM staging.stg_inventory i
ON CONFLICT DO NOTHING;

-- Geo
INSERT INTO dwh.dim_customer_geo (ship_city, ship_state, ship_postal_code, ship_country)
SELECT DISTINCT s.ship_city, s.ship_state, s.ship_postal_code, s.ship_country
FROM staging.stg_sales s
ON CONFLICT DO NOTHING;

-- Fulfilment
INSERT INTO dwh.dim_fulfilment (sales_channel, fulfilment, ship_service_level)
SELECT DISTINCT s.sales_channel, s.fulfilment, s.ship_service_level
FROM staging.stg_sales s
ON CONFLICT DO NOTHING;

-- Date
WITH bounds AS (
  SELECT MIN(order_date) dmin, MAX(order_date) dmax
  FROM staging.stg_sales WHERE order_date IS NOT NULL
),
series AS (
  SELECT generate_series(dmin, dmax, interval '1 day')::date AS d FROM bounds
)
INSERT INTO dwh.dim_date(date_key, full_date, year, quarter, month, month_name, day, dow, dow_name, week)
SELECT
  (EXTRACT(YEAR FROM d)*10000 + EXTRACT(MONTH FROM d)*100 + EXTRACT(DAY FROM d))::int,
  d, EXTRACT(YEAR FROM d)::int, EXTRACT(QUARTER FROM d)::int,
  EXTRACT(MONTH FROM d)::int, TO_CHAR(d,'Mon'),
  EXTRACT(DAY FROM d)::int, EXTRACT(DOW FROM d)::int, TO_CHAR(d,'Dy'),
  EXTRACT(WEEK FROM d)::int
FROM series
ON CONFLICT DO NOTHING;

-- Fact
WITH s AS (
  SELECT
    order_id, order_date, status, fulfilment, sales_channel, ship_service_level,
    sku, category, quantity, amount AS revenue, currency,
    ship_city, ship_state, ship_postal_code, ship_country,
    b2b, fulfilled_by, promotion_ids,
    (status ILIKE '%Delivered%') AS delivered_flag,
    (status ILIKE '%Cancel%')    AS cancel_flag
  FROM staging.stg_sales
)
INSERT INTO dwh.fact_sales (
  order_id, date_key, product_key, geo_key, fulfilment_key,
  quantity, revenue, currency, status, delivered_flag, cancel_flag,
  b2b, fulfilled_by, promotion_ids
)
SELECT
  s.order_id,
  d.date_key,
  p.product_key,
  g.geo_key,
  f.fulfilment_key,
  s.quantity,
  s.revenue,
  s.currency,
  s.status,
  s.delivered_flag,
  s.cancel_flag,
  s.b2b,
  s.fulfilled_by,
  s.promotion_ids
FROM s
LEFT JOIN dwh.dim_date d ON s.order_date = d.full_date
LEFT JOIN dwh.dim_products p ON s.sku = p.sku
LEFT JOIN dwh.dim_customer_geo g ON s.ship_city=g.ship_city
                                AND s.ship_state=g.ship_state
                                AND s.ship_postal_code=g.ship_postal_code
                                AND s.ship_country=g.ship_country
LEFT JOIN dwh.dim_fulfilment f ON s.sales_channel=f.sales_channel
                              AND s.fulfilment=f.fulfilment
                              AND s.ship_service_level=f.ship_service_level;    