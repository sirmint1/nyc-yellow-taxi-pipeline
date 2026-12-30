import time
from datetime import datetime

from pathlib import Path

from load import load_data, load_zone_lookup, engine
from extract import extract_data, extract_zone_lookup


# Locate project directory
project_root = Path(__file__).resolve().parents[1]


# Execute SQL scripts
def execute_sql_file(file_path):

    print(f"\nExecuting: {file_path.name}")

    sql_script = file_path.read_text(encoding="utf-8").strip()
    if not sql_script:
        raise ValueError(f"SQL file is empty: {file_path}")

    connection = engine.raw_connection()

    try:
        cursor = connection.cursor()
        
        cursor.execute(sql_script)
        connection.commit()

        print(f"Completed: {file_path.name}")

    except Exception:
        connection.rollback()
        raise

    finally:
        cursor.close()
        connection.close()



# Run data quality checks
def run_quality_checks():
    print("\nRunning data quality checks...")

    sql_file = project_root / "sql" / "quality" / "automated_checks.sql"
    sql_script = sql_file.read_text(encoding="utf-8").strip()

    with engine.connect() as connection:

        results = connection.exec_driver_sql(sql_script).fetchall()

        failed_checks = []

        for check_name, issue_count, severity in results:

            if severity == "ERROR" and issue_count > 0:
                status = "FAIL"
                failed_checks.append(check_name)

            elif issue_count > 0:
                status = "REVIEW"

            else:
                status = "PASS"

            print(f"{check_name}: {issue_count:,} issues | {severity} | {status}")

        if failed_checks:
            raise ValueError(f"Critical quality failures: {failed_checks}")

    print("All critical quality checks passed!")



    
def run_validation():
    print("\nValidating warehouse tables...")
    
    sql_file = project_root / "sql" / "quality" / "automated_validation.sql"

    sql_script = sql_file.read_text()

    with engine.connect() as connection:

        results = connection.exec_driver_sql(sql_script).fetchall()

        for table_name, total_rows in results:

            print(f"{table_name}: {total_rows:,} rows")

            if total_rows == 0:
                raise ValueError(f"{table_name} is empty!")

    print("Warehouse validation successful!")



# Main pipeline
def main():

    start_time = time.perf_counter()

    try:
        print("Pipeline started")

        # Setup
        execute_sql_file(project_root / "sql" / "setup.sql")

        # Extract and load
        df = extract_data()
        load_data(df)

        zone_df = extract_zone_lookup()
        load_zone_lookup(zone_df)

        # Transform
        execute_sql_file(project_root / "sql" / "staging.sql")
        execute_sql_file(project_root / "sql" / "warehouse.sql")
        execute_sql_file(project_root / "sql" / "warehouse_cleaned.sql")

        # Validate
        run_quality_checks()
        run_validation()

        print("Pipeline completed successfully!")

    finally:
        print(f"Duration: {(time.perf_counter() - start_time)/60:.2f} minutes")
        engine.dispose()


if __name__ == "__main__":
    main()


