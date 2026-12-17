# os lets us read settings, quote_plus makes special characters in passwords safe in a web address
import os
from urllib.parse import quote_plus

# Load pandas and give it the short name pd
import pandas as pd

# dotenv reads our secrets from the .env file; sqlalchemy connects Python to MySQL
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

# Read the settings from the .env file
load_dotenv()
user = os.getenv("MYSQL_USER")
password = quote_plus(os.getenv("MYSQL_PASSWORD"))
host = os.getenv("MYSQL_HOST")
database = os.getenv("MYSQL_DATABASE")

# Create the connection to MySQL
engine = create_engine(f"mysql+pymysql://{user}:{password}@{host}/{database}")

# Read the clean CSV and tell pandas which columns are dates
clean = pd.read_csv(
    "data/processed/incidents_clean.csv",
    parse_dates=["opened_at", "resolved_at", "closed_at"],
)

# Empty the table first, so running this script twice never creates duplicates
with engine.begin() as connection:
    connection.execute(text("TRUNCATE TABLE incidents"))

# Load the rows into the incidents table (empty values become NULL)
clean.to_sql("incidents", engine, if_exists="append", index=False, chunksize=5000)

# Check how many rows MySQL now has
with engine.connect() as connection:
    total = connection.execute(text("SELECT COUNT(*) FROM incidents")).scalar()
print("Rows in MySQL table:", total)