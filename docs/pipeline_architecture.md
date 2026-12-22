# Pipeline Architecture

```mermaid
flowchart TD
    A[NYC TLC Trip Data - Parquet] --> C[Python Extraction]
    B[Taxi Zone Lookup - CSV] --> C

    S[Database Schema Setup] --> D
    C --> D[Transactional Batch Loading]

    D --> E[Raw Trip Data]
    D --> F[Raw Taxi Zone Lookup]

    E --> G[Staging Layer]
    G --> H[Data Warehouse]
    F --> H

    H --> I[Quality-Flagged Fact Table]
    I --> J[Automated Quality Checks]
    J --> K[Warehouse Validation]
    K --> L[Pipeline Run Summary]
```
