# NYC Yellow Taxi Data Pipeline
## About the project

This project is a data pipeline built using NYC Yellow Taxi trip data from January 2025.

The goal was to take raw taxi trip data, clean and organise it, and load it into a PostgreSQL database where it can be used more easily.

I built this project to get hands-on experience with data engineering, particularly working with Python, SQL, data pipelines and data warehouse design.

## What the pipeline does

The pipeline follows a few main steps:

1. **Extract:** Reads the original taxi trip data from a Parquet file using Python.
2. **Load:** Loads the data into a PostgreSQL database.
3. **Staging:** Creates a staging table and handles some basic data cleaning.
4. **Warehouse:** Builds dimension tables and a fact table to organise the data into a star schema.
5. **Data quality:** Runs automated checks to identify issues such as negative fares, duplicate trip keys and unusual trip amounts.
6. **Validation:** Checks that the warehouse tables have been populated.
7. **Monitoring:** Tracks basic information about each pipeline run, including execution time, records processed and whether the run succeeded or failed.

## Tech Stack

- Python
- PostgreSQL
- SQL
- Pandas
- SQLAlchemy
- Parquet
- Git and GitHub

## Project structure

```text
nyc-yellow-taxi-pipeline/
│
├── sql/
│   ├── quality/
│   │   ├── automated_checks.sql
│   │   └── automated_validation.sql
│   │
│   ├── staging.sql
│   ├── warehouse.sql
│   └── warehouse_cleaned.sql
│
├── src/
│   ├── extract.py
│   ├── load.py
│   └── run_pipeline.py
│
├── .gitignore
├── README.md
└── requirements.txt
```


## Running the project

To run the pipeline locally:

1. Clone the repository.
2. Install the required Python packages.
3. Create a `.env` file with your PostgreSQL database connection details.
4. Make sure PostgreSQL is running and the required database and schemas are available.
5. Run the pipeline:

```bash
python src/run_pipeline.py
```

The pipeline will then extract the data, load it into PostgreSQL, build the warehouse and run the automated checks.

## What I learned

Building this project helped me get a better understanding of how data moves through a pipeline, how Python and SQL work together, and how raw data can be organised into a warehouse.

It also gave me practical experience dealing with data quality issues and making sure the pipeline produces the expected results.

## Future improvements

- Deploying the pipeline using a cloud platform such as AWS.
- Exploring workflow orchestration tools such as Apache Airflow.
- Improving pipeline monitoring and reliability.
