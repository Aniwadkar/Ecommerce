import os
import psycopg2
from dotenv import load_dotenv

# Load from .env
load_dotenv()

conn = psycopg2.connect(
    host=os.getenv("PGHOST"),
    port=os.getenv("PGPORT"),
    dbname=os.getenv("PGDATABASE"),
    user=os.getenv("PGUSER"),
    password=os.getenv("PGPASSWORD")
)

cur = conn.cursor()
with open("sql/00_create_schemas.sql", "r") as f:
    cur.execute(f.read())
conn.commit()
cur.close()
conn.close()
print("Schema ready")

