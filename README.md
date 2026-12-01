# Uber Project - dbt Transformation Pipeline

A complete dbt project for transforming Uber dataset with bronze, silver, and gold layers.

## Project Structure

```
uber_project/
├── dbt_project.yml           # Main project configuration
├── profiles.yml              # Databricks connection profiles (~/.dbt/)
├── models/
│   ├── source/
│   │   └── sources.yml       # Source definitions with column tests
│   ├── bronze/               # Raw staging layer (views)
│   │   ├── bronze_customers.sql
│   │   ├── bronze_drivers.sql
│   │   ├── bronze_vehicles.sql
│   │   ├── bronze_locations.sql
│   │   ├── bronze_trips.sql
│   │   ├── bronze_payments.sql
│   │   └── properties.yml    # Bronze layer tests
│   ├── silver/               # Cleansed dimension & fact tables
│   │   ├── silver_customer_dim.sql
│   │   ├── silver_driver_dim.sql
│   │   ├── silver_vehicle_dim.sql
│   │   ├── silver_location_dim.sql
│   │   ├── silver_trip_facts.sql
│   │   └── silver_payment_facts.sql
│   └── gold/                 # Business metrics & KPIs
│       ├── gold_cohort_analysis.sql
│       ├── gold_earning_metrics.sql
│       └── gold_performance_metrics.sql
├── seeds/                    # CSV source files
│   ├── customers.csv
│   ├── drivers.csv
│   ├── locations.csv
│   ├── trips.csv
│   ├── payments.csv
│   └── vehicles.csv
├── snapshots/                # SCD Type 2 snapshots
│   └── snapshots.yml
├── tests/                    # Custom generic tests
│   └── generic/
│       └── generic_non_negative.sql
└── macros/                   # Reusable Jinja macros
    ├── generate_schema.sql
    └── multiply.sql
```

## Data Layers

### Bronze Layer (Raw/Staging)
- Direct views of source CSV data
- Materialized as views
- Basic column-level tests (unique, not_null)

### Silver Layer (Cleansed/Enriched)
- **Dimension Tables**: Customer, Driver, Vehicle, Location
- **Fact Tables**: Trip Facts, Payment Facts
- Data type casting, derived columns, joins
- Materialized as tables

### Gold Layer (Business Metrics)
- **Cohort Analysis**: Customer retention by signup week
- **Earning Metrics**: Driver earnings with rankings
- **Performance Metrics**: Daily, hourly, city, and vehicle-level KPIs

## Seeds (Source Data)

| File | Rows | Description |
|------|------|-------------|
| customers.csv | - | Customer information |
| drivers.csv | - | Driver information with ratings |
| locations.csv | - | Geographic locations |
| trips.csv | - | Trip records with fare, distance, status |
| payments.csv | - | Payment transactions |
| vehicles.csv | - | Vehicle details |

## Running the Project

### Prerequisites
- dbt-core with dbt-databricks adapter
- Databricks SQL warehouse configured

### Commands

```bash
# Install dependencies
dbt deps

# Load seed data
dbt seed

# Run all models
dbt run

# Run specific layer
dbt run --select bronze
dbt run --select silver
dbt run --select gold

# Run tests
dbt test

# Run snapshots
dbt snapshot

# Generate documentation
dbt docs generate
dbt docs serve
```

## Configuration

The project uses Databricks as the target platform. Update `~/.dbt/profiles.yml` with your Databricks credentials:

```yaml
uber_project:
  outputs:
    dev:
      type: databricks
      catalog: <your_catalog>
      host: <your_host>
      http_path: <your_http_path>
      schema: uber_project
      threads: 1
      token: <your_token>
  target: dev
```

## Tests

- **Source Tests**: Unique and not_null constraints on key columns
- **Bronze Tests**: Column-level validations
- **Generic Tests**: `generic_non_negative` for monetary columns
- **Custom Tests**: Defined in `properties.yml` files

## Snapshots

SCD Type 2 snapshots track historical changes for:
- Customer dimension
- Driver dimension
- Vehicle dimension

## Macros

- `generate_schema`: Custom schema naming
- `multiply`: Simple multiplication helper

## License

Internal use only.