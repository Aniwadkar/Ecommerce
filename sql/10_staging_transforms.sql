CREATE SCHEMA IF NOT EXISTS staging;

DO $$
DECLARE
  -- detect which quantity column exists in raw.amazon_sales
  qty_col text := (
    SELECT CASE
             WHEN EXISTS (
               SELECT 1 FROM information_schema.columns
               WHERE table_schema='raw' AND table_name='amazon_sales' AND column_name='qty'
             ) THEN 'qty' ELSE 'quantity'
           END
  );
  -- detect which design column exists in raw.inventory
  design_col text := (
    SELECT CASE
             WHEN EXISTS (
               SELECT 1 FROM information_schema.columns
               WHERE table_schema='raw' AND table_name='inventory' AND column_name='design_no_'
             ) THEN 'design_no_' ELSE 'design_no'
           END
  );
BEGIN
  -- Orders → staging.stg_sales
  EXECUTE format($sql$
    DROP TABLE IF EXISTS staging.stg_sales;
    CREATE TABLE staging.stg_sales AS
    SELECT
      order_id,
      COALESCE(
        to_date(date, 'MM-DD-YY'),
        to_date(date, 'DD-MM-YY'),
        to_date(date, 'YYYY-MM-DD')
      ) AS order_date,
      status,
      fulfilment,
      sales_channel,
      CASE WHEN qty ~ '^[0-9.]+$' THEN qty::NUMERIC ELSE NULL END AS quantity,
      CASE WHEN amount ~ '^[0-9.]+$' THEN amount::NUMERIC ELSE NULL END AS amount,
      TRIM(LOWER(sku)) AS sku,
      category,
      NULLIF(%I,'')::NUMERIC AS quantity,
      NULLIF(amount,'')::NUMERIC AS amount,
      currency,
      CASE WHEN b2b ~ '^[0-9.]+$' THEN b2b::NUMERIC ELSE NULL END AS b2b,
      ship_state,
      ship_postal_code,
      ship_country,
      NULLIF(b2b,'')::NUMERIC AS b2b,
      fulfilled_by,
      promotion_ids
    FROM raw.amazon_sales;
  $sql$, qty_col);

  -- Inventory → staging.stg_inventory
  EXECUTE format($sql$
    DROP TABLE IF EXISTS staging.stg_inventory;
    CREATE TABLE staging.stg_inventory AS
    SELECT
      TRIM(LOWER(sku)) AS sku,
      COALESCE(NULLIF(%I,'')) AS design_no,
      NULLIF(stock,'')::NUMERIC AS stock,
      category, size, color
    FROM raw.inventory;
  $sql$, design_col);
END $$;


