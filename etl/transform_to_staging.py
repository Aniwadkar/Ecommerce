import os
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

load_dotenv()

HOST=os.getenv("PGHOST"); PORT=os.getenv("PGPORT","5432")
DB=os.getenv("PGDATABASE"); USER=os.getenv("PGUSER"); PWD=os.getenv("PGPASSWORD")
url = f"postgresql+psycopg2://{USER}:{PWD}@{HOST}:{PORT}/{DB}"
engine = create_engine(url, future=True)

sql = """
CREATE SCHEMA IF NOT EXISTS staging;

DO $$
DECLARE
  qty_col text := (
    SELECT CASE
             WHEN EXISTS (
               SELECT 1 FROM information_schema.columns
               WHERE table_schema='raw' AND table_name='amazon_sales' AND column_name='qty'
             ) THEN 'qty' ELSE 'quantity'
           END
  );
  design_col text := (
    SELECT CASE
             WHEN EXISTS (
               SELECT 1 FROM information_schema.columns
               WHERE table_schema='raw' AND table_name='inventory' AND column_name='design_no_'
             ) THEN 'design_no_' ELSE 'design_no'
           END
  );
BEGIN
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
      ship_service_level,
      style,
      TRIM(LOWER(sku)) AS sku,
      category,
      CASE WHEN %I ~ '^[0-9.]+$' THEN %I::NUMERIC ELSE NULL END AS quantity,
      CASE WHEN amount ~ '^[0-9.]+$' THEN amount::NUMERIC ELSE NULL END AS amount,
      currency,
      ship_city,
      ship_state,
      ship_postal_code,
      ship_country,
      CASE WHEN b2b ~ '^[0-9.]+$' THEN b2b::NUMERIC ELSE NULL END AS b2b,
      fulfilled_by,
      promotion_ids
    FROM raw.amazon_sales;
  $sql$, qty_col, qty_col);

  EXECUTE format($sql$
    DROP TABLE IF EXISTS staging.stg_inventory;
    CREATE TABLE staging.stg_inventory AS
    SELECT
      TRIM(LOWER(sku)) AS sku,
      COALESCE(NULLIF(%I,'')) AS design_no,
      CASE WHEN stock ~ '^[0-9.]+$' THEN stock::NUMERIC ELSE NULL END AS stock,
      category, size, color
    FROM raw.inventory;
  $sql$, design_col);
END $$;
"""

with engine.begin() as conn:
    conn.execute(text(sql))

print("Created staging.stg_sales and staging.stg_inventory")
