# Data Warehouse Star Schema

```mermaid
flowchart TD
    A["dim_date<br/>PK: date_key"]
    B["dim_vendor<br/>PK: vendor_id"]
    C["dim_ratecode<br/>PK: ratecode_id"]
    D["dim_payment_type<br/>PK: payment_type_id"]
    E["dim_location<br/>PK: location_id"]

    F["fact_trips<br/>PK: trip_key<br/>Trip duration<br/>Trip distance<br/>Passenger count<br/>Financial measures"]

    A -->|Pickup date| F
    A -->|Dropoff date| F
    B -->|Vendor| F
    C -->|Rate code| F
    D -->|Payment type| F
    E -->|Pickup location| F
    E -->|Dropoff location| F
```

The warehouse uses a star schema consisting of one central fact table and five dimension tables.

The date and location dimensions are role-playing dimensions because they are referenced multiple times for different purposes.

The grain of the fact table is one trip record retained after staging.
