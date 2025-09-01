CREATE SCHEMA IF NOT EXISTS dwh;

DROP TABLE IF EXISTS dwh.dim_products CASCADE;
CREATE TABLE dwh.dim_products(
  product_key BIGSERIAL PRIMARY KEY,
  sku TEXT NOT NULL,
  design_no TEXT,
  category TEXT,
  size TEXT,
  color TEXT,
  stock NUMERIC,
  valid_from TIMESTAMP DEFAULT now(),
  valid_to TIMESTAMP,
  is_current BOOLEAN DEFAULT TRUE
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_dim_products_sku ON dwh.dim_products(sku) WHERE is_current;

DROP TABLE IF EXISTS dwh.dim_customer_geo CASCADE;
CREATE TABLE dwh.dim_customer_geo(
  geo_key BIGSERIAL PRIMARY KEY,
  ship_city TEXT,
  ship_state TEXT,
  ship_postal_code TEXT,
  ship_country TEXT
);

DROP TABLE IF EXISTS dwh.dim_fulfilment CASCADE;
CREATE TABLE dwh.dim_fulfilment(
  fulfilment_key BIGSERIAL PRIMARY KEY,
  sales_channel TEXT,
  fulfilment TEXT,
  ship_service_level TEXT
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_dim_fulfilment
  ON dwh.dim_fulfilment(COALESCE(sales_channel,''), COALESCE(fulfilment,''), COALESCE(ship_service_level,''));

DROP TABLE IF EXISTS dwh.dim_date CASCADE;
CREATE TABLE dwh.dim_date(
  date_key INTEGER PRIMARY KEY,  -- yyyymmdd
  full_date DATE NOT NULL UNIQUE,
  year INTEGER,
  quarter INTEGER,
  month INTEGER,
  month_name TEXT,
  day INTEGER,
  dow INTEGER,
  dow_name TEXT,
  week INTEGER
);

DROP TABLE IF EXISTS dwh.fact_sales CASCADE;
CREATE TABLE dwh.fact_sales(
  fact_key BIGSERIAL PRIMARY KEY,
  order_id TEXT,
  date_key INTEGER REFERENCES dwh.dim_date(date_key),
  product_key BIGINT REFERENCES dwh.dim_products(product_key),
  geo_key BIGINT REFERENCES dwh.dim_customer_geo(geo_key),
  fulfilment_key BIGINT REFERENCES dwh.dim_fulfilment(fulfilment_key),
  quantity NUMERIC,
  revenue NUMERIC,
  currency TEXT,
  status TEXT,
  delivered_flag BOOLEAN,
  cancel_flag BOOLEAN,
  b2b NUMERIC,
  fulfilled_by TEXT,
  promotion_ids TEXT
);

CREATE INDEX IF NOT EXISTS ix_fact_sales_date   ON dwh.fact_sales(date_key);
CREATE INDEX IF NOT EXISTS ix_fact_sales_prod   ON dwh.fact_sales(product_key);
CREATE INDEX IF NOT EXISTS ix_fact_sales_geo    ON dwh.fact_sales(geo_key);
CREATE INDEX IF NOT EXISTS ix_fact_sales_fulfil ON dwh.fact_sales(fulfilment_key);