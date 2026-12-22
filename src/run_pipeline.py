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

    print("\n========== DATA QUALITY REPORT ==========")

    sql_file = project_root / "sql" / "quality" / "automated_checks.sql"

    sql_script = sql_file.read_text(encoding="utf-8").strip()

    connection = engine.raw_connection()

    try:
        cursor = connection.cursor()
        cursor.execute(sql_script)

        results = cursor.fetchall()

        failed_checks = []

        for check_name, issue_count, severity in results:

            if severity == "ERROR" and issue_count > 0:
                status = "FAIL"
                failed_checks.append(check_name)

            elif issue_count > 0:
                status = "REVIEW"

            else:
                status = "PASS"

            print(
                f"{check_name}: {issue_count:,} issues | "
                f"{severity} | {status}"
            )

        if failed_checks:
            raise ValueError(
                f"Critical data quality failures: {failed_checks}"
            )

        print("\nAll critical quality checks passed!")

    finally:
        cursor.close()
        connection.close()

    
def run_validation():

    print("\n========== WAREHOUSE VALIDATION ==========")

    sql_file = project_root / "sql" / "quality" / "automated_validation.sql"

    sql_script = sql_file.read_text(encoding="utf-8").strip()

    connection = engine.raw_connection()

    try:
        cursor = connection.cursor()
        cursor.execute(sql_script)

        results = cursor.fetchall()

        for table_name, total_rows in results:
            print(f"{table_name}: {total_rows:,} rows")

            if total_rows == 0:
                raise ValueError(
                    f"Validation failed: {table_name} is empty!"
                )

        print("\nWarehouse validation completed successfully!")

    finally:
        cursor.close()
        connection.close()




# Main pipeline
def main():

    start_time = time.perf_counter()
    start_datetime = datetime.now()
    status = "SUCCESS"
    records_extracted = 0

    try:
        print("\n========== PIPELINE STARTED ==========")

        # Create required database schemas
        print("\nSTEP 0: Setting up database schemas")
        execute_sql_file(project_root / "sql" / "setup.sql")

        # Extract and load raw data
        print("\nSTEP 1: Loading taxi trip data")

        df = extract_data()
        records_extracted = len(df)
        load_data(df)

        # Extract and load taxi zone reference data
        zone_df = extract_zone_lookup()
        load_zone_lookup(zone_df)

        # Build staging table
        print("\nSTEP 2: Building staging table")

        execute_sql_file(project_root / "sql" / "staging.sql")

        # Build warehouse
        print("\nSTEP 3: Building warehouse")

        execute_sql_file(project_root / "sql" / "warehouse.sql")

        # Build cleaned fact table
        print("\nSTEP 4: Building cleaned warehouse")

        execute_sql_file(project_root / "sql" / "warehouse_cleaned.sql")
        
        # Run automated data quality checks
        print("\nSTEP 5: Running data quality checks")

        run_quality_checks()

        # Validate warehouse tables
        print("\nSTEP 6: Running warehouse validation")

        run_validation()

        print("\n========== PIPELINE COMPLETED ==========")

    except Exception as error:
        print("\n========== PIPELINE FAILED ==========")
        status = "FAILED"
        print(f"Error: {error}")
        raise

    finally:
        end_datetime = datetime.now()
        duration = time.perf_counter() - start_time

        print("\n========== PIPELINE RUN SUMMARY ==========")
        print(f"Start time: {start_datetime}")
        print(f"End time: {end_datetime}")
        print(f"Duration: {duration/60:.2f} minutes")
        print(f"Records processed: {records_extracted:,}")
        print(f"Pipeline status: {status}")

        engine.dispose()


if __name__ == "__main__":
    main()


