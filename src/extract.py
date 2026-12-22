import pandas as pd
from pathlib import Path


def extract_data():

    # Locate project directory
    project_root = Path(__file__).resolve().parents[1]

    # Locate Parquet file
    file_path = project_root / "data" / "yellow_tripdata_2025-01.parquet"

    # Read Parquet file
    df = pd.read_parquet(file_path)

    print("Extraction successful!")
    print(f"Rows extracted: {len(df):,}")
    print(f"Columns extracted: {len(df.columns)}")

    return df



