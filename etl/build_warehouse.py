import os
from sqlalchemy import create_engine, text
from dotenv import load_dotenv

load_dotenv()
url = f"postgresql+psycopg2://{os.getenv('PGUSER')}:{os.getenv('PGPASSWORD')}@{os.getenv('PGHOST')}:{os.getenv('PGPORT','5432')}/{os.getenv('PGDATABASE')}"
engine = create_engine(url, future=True)

def run(path):
    with open(path, "r", encoding="utf-8") as f:
        sql = f.read()
    with engine.begin() as conn:
        conn.execute(text(sql))
    print(f"Executed {path}")

# --- Pipeline execution order ---
run("sql/20_warehouse_ddl.sql")    # create schemas + tables
run("sql/21b_fix_products.sql")    # ensure Unknown product exists
run("sql/21_warehouse_load.sql")   # load dims + facts

# optional: run DQ checks
if os.path.exists("sql/30_data_quality.sql"):
    run("sql/30_data_quality.sql")
