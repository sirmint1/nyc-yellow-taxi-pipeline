import pandas as pd
from pathlib import Path

## Extract taxi trip data from Parquet file
def extract_data():

    project_root = Path(__file__).resolve().parents[1] # Locate project directory

    file_path = project_root / "data" / "yellow_tripdata_2025-01.parquet" # Locate Parquet file

    df = pd.read_parquet(file_path)  # Read Parquet file

    print("Extraction successful!")
    print(f"Rows extracted: {len(df):,}")
    print(f"Columns extracted: {len(df.columns)}")

    return df



## Extract taxi zone lookup data
def extract_zone_lookup():

    project_root = Path(__file__).resolve().parents[1]

    file_path = project_root / "data" / "taxi_zone_lookup.csv"

    df = pd.read_csv(file_path)

    print(f"Taxi zones extracted: {len(df):,}")

    return df



