
import os
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

from extract import extract_data


# Load environment variables
project_root = Path(__file__).resolve().parents[1]
load_dotenv(project_root / ".env")


# Database connection
connection_url = URL.create(
    "postgresql+psycopg2",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    database=os.getenv("DB_NAME")
)

engine = create_engine(connection_url)


# Load data into PostgreSQL
def load_data(df):

    total_rows = len(df)
    batch_size = 10000

    print("\nStarting data load...")

    for start in range(0, total_rows, batch_size):

        batch = df.iloc[start:start + batch_size]

        batch.to_sql(
            name="yellow_taxi_trips",
            con=engine,
            schema="raw",
            if_exists="replace" if start == 0 else "append",
            index=False
        )

        loaded_rows = min(start + batch_size, total_rows)

        print(f"Loaded {loaded_rows:,} / {total_rows:,} rows")

    print("\nData loading completed successfully!")


# Main execution
def main():
    try:
        df = extract_data()
        load_data(df)

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
