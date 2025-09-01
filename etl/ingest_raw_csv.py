import os
import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.types import Text
from dotenv import load_dotenv

load_dotenv()

if "@" in (os.getenv("PGHOST") or ""):
    raise SystemExit("PGHOST contains '@'. Host must be just the hostname (e.g., 'localhost'). Put the username in PGUSER.")

HOST=os.getenv("PGHOST"); PORT=os.getenv("PGPORT","5432")
DB=os.getenv("PGDATABASE"); USER=os.getenv("PGUSER"); PWD=os.getenv("PGPASSWORD")
RAW=os.getenv("RAW_SCHEMA","raw")
engine = create_engine(f"postgresql+psycopg2://{USER}:{PWD}@{HOST}:{PORT}/{DB}", future=True)

orders_csv = os.path.join("data","Amazon Sale Report.csv")
inventory_csv = os.path.join("data","Sale Report.csv")

def normcols(df):
    df = df.copy()
    df.columns = (df.columns.str.strip().str.lower()
                  .str.replace(r"[^a-z0-9]+","_",regex=True).str.strip("_"))
    return df

def load_csv_as_text_table(csv_path, schema, table):
    df = pd.read_csv(csv_path, dtype=str, keep_default_na=False, na_values=[])
    df = normcols(df)
    for c in ("index","unnamed_0","unnamed_22"):
        if c in df.columns: df = df.drop(columns=[c])
    if "sku_code" in df.columns and "sku" not in df.columns:
        df = df.rename(columns={"sku_code":"sku"})
    dtypes = {col: Text() for col in df.columns}
    with engine.begin() as conn:
        conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {schema}"))
        df.to_sql(table, conn, schema=schema, if_exists="replace", index=False, dtype=dtypes)
    print(f"Loaded {schema}.{table}: {len(df):,} rows, {len(df.columns)} cols.")

def main():
    load_csv_as_text_table(orders_csv, RAW, "amazon_sales")
    load_csv_as_text_table(inventory_csv, RAW, "inventory")

if __name__ == "__main__":
    main()
