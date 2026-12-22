# NYC Yellow Taxi Data Engineering Pipeline

## Project Overview

An end-to-end data engineering project that processes NYC Yellow Taxi trip records using Python, PostgreSQL and SQL.

The project implements an ELT (Extract, Load, Transform) pipeline that ingests raw transportation data, applies data cleaning and transformation rules, builds a dimensional data warehouse and performs automated data quality checks.

I built this project to develop practical data engineering skills and understand how raw datasets can be transformed into structured, analytics-ready data.

## Pipeline Performance

The pipeline was successfully tested using January 2025 NYC Yellow Taxi trip data.

| Metric                         |       Result |
| ------------------------------ | -----------: |
| Raw records processed          |    3,475,226 |
| Warehouse trip records         |    2,935,071 |
| Records retained               |       84.46% |
| Taxi zone records ingested     |          265 |
| Execution time                 | 9.03 minutes |
| Critical quality checks passed |          3/3 |
| Warehouse tables validated     |          7/7 |
| Pipeline status                |      SUCCESS |

## Pipeline Architecture

The pipeline follows an ELT architecture, where raw data is loaded into PostgreSQL before SQL-based transformations are performed.

[View Pipeline Architecture Diagram](docs/pipeline_architecture.md)

## Technology Stack

| Technology   | Purpose                                         |
| ------------ | ----------------------------------------------- |
| Python       | Data ingestion and pipeline orchestration       |
| Pandas       | Data extraction and processing                  |
| PostgreSQL   | Database and data warehouse                     |
| SQL          | Data transformation and quality validation      |
| SQLAlchemy   | Database connectivity and transactional loading |
| Parquet      | Source trip data format                         |
| CSV          | Taxi zone reference data                        |
| Git & GitHub | Version control                                 |

## Key Features

- Automated database schema creation.
- Parquet and CSV data ingestion.
- Transactional batch loading in batches of 10,000 trip records.
- SQL-based data cleaning and deduplication.
- Dimensional data warehouse using a star schema.
- Automated data quality checks and anomaly flagging.
- Warehouse table validation.
- Pipeline execution monitoring and runtime reporting.
- Environment-based database configuration.

## Data Warehouse Design

The warehouse uses a star schema consisting of one central fact table and five dimension tables.

**Fact table:**

- fact_trips

**Dimension tables:**

- dim_date
- dim_vendor
- dim_ratecode
- dim_payment_type
- dim_location

The date and location dimensions are role-playing dimensions, supporting both pickup and dropoff analysis.

An additional fact table, `fact_trips_cleaned`, preserves warehouse trip records while flagging potential data quality issues.

[View Star Schema Diagram](docs/star_schema.md)

## Automated Data Quality Checks

The pipeline distinguishes between critical errors and non-critical warnings.

| Quality Check          | Issues Detected | Status |
| ---------------------- | --------------: | ------ |
| Empty warehouse        |               0 | PASS   |
| Duplicate trip keys    |               0 | PASS   |
| Null fares             |               0 | PASS   |
| Negative fares         |          59,296 | REVIEW |
| Negative total amounts |          59,616 | REVIEW |
| Zero trip durations    |           1,826 | REVIEW |
| Extreme total amounts  |               3 | REVIEW |

Critical errors cause the pipeline to fail, while warnings identify records requiring further investigation.

Individual records may trigger multiple quality warnings.

## Project Structure

```
nyc-yellow-taxi-pipeline/
├── docs/
│   ├── pipeline_architecture.md
│   └── star_schema.md
├── src/
│   ├── extract.py
│   ├── load.py
│   └── run_pipeline.py
├── sql/
│   ├── setup.sql
│   ├── staging.sql
│   ├── warehouse.sql
│   ├── warehouse_cleaned.sql
│   └── quality/
│       ├── automated_checks.sql
│       └── automated_validation.sql
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

## Data Source

The datasets are publicly available from the NYC Taxi and Limousine Commission (TLC).

[NYC TLC Trip Record Data](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page)

Download the following files and place them inside a `data/` directory in the project root:

- `yellow_tripdata_2025-01.parquet`
- `taxi_zone_lookup.csv`

Source datasets are excluded from version control.

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/sirmint1/nyc-yellow-taxi-pipeline.git
cd nyc-yellow-taxi-pipeline
```

### 2. Create a virtual environment

```bash
python -m venv venv
```

Activate the virtual environment on Windows:

```powershell
.\venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure PostgreSQL

Ensure PostgreSQL is installed and running.

Create a database and ensure your database user has the necessary permissions to create schemas and tables.

Create a `.env` file using `.env.example` as a template.

```dotenv
DB_USER=your_username
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
DB_NAME=your_database
```

Replace the placeholders in your local `.env` file with your database credentials.

### 5. Download the source datasets

Place both required datasets inside the local `data/` directory.

### 6. Run the pipeline

```bash
python src/run_pipeline.py
```

The pipeline automatically creates the required schemas, ingests the datasets, builds the warehouse and executes data quality checks.

The current implementation uses a full-refresh loading strategy and rebuilds the relevant pipeline tables on each run.

## Skills Developed

Through this project, I developed practical experience in:

- End-to-end data pipeline development.
- ELT architecture.
- Python and SQL integration.
- Relational database design.
- Dimensional modelling and star schemas.
- Data cleaning and transformation.
- Transaction management.
- Automated data quality validation.
- Pipeline monitoring and error handling.
- Git-based version control.

## Future Improvements

- Parameterised ingestion for multiple months.
- Automated source data downloads.
- Incremental data loading.
- Pipeline scheduling and orchestration using Apache Airflow.
- Cloud deployment using AWS.
- Persistent logging and monitoring.

## Author

Tate M.

[GitHub Profile](https://github.com/sirmint1)
