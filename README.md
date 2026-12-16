# E-shop analytics

A sample e-shop database for Microsoft SQL Server with 31,000 AI-generated records. I made it as a school project (Artificial Intelligence – Data Generation). The data is synthetic and meant for practicing analytical SQL queries and working with the same data in Excel.

## Project structure

```
eshop-analytics-db/
├── README.md
├── sql/
│   ├── dovhopiat_schema.sql
│   └── dovhopiat_seed_data.sql
├── csv/
│   ├── Zakaznici.csv
│   ├── Produkty.csv
│   ├── Objednavky.csv
│   └── PolozkyObjednavky.csv
└── docs/
    └── dovhopiat_report_problemu.txt
```

## Contents

| Path | Description |
|---|---|
| `sql/dovhopiat_seed_data.sql` | Full script: creates the database and tables, then inserts all data |
| `sql/dovhopiat_schema.sql` | Only the structure (tables, constraints, indexes) |
| `csv/` | The same data as CSV files for Excel |
| `docs/dovhopiat_report_problemu.txt` | Report on the problems found in the first version and how they were fixed (in Czech) |

## Database

The database is called `EshopAnalytikaDB` and uses the `Czech_CI_AS` collation.

| Table | Rows | What it holds |
|---|---|---|
| `ESH_Zakaznici` | 500 | Customers with city, ZIP code and segment (B2C, VIP, B2B) |
| `ESH_Produkty` | 500 | Products in six categories with purchase price, selling price and stock |
| `ESH_Objednavky` | 10,000 | Orders from 2024-01-01 to 2026-12-10 with status and payment method |
| `ESH_PolozkyObjednavky` | 20,000 | Order items (product, quantity, unit price) |

Relations: `ESH_Objednavky.ZakaznikID` points to `ESH_Zakaznici`, `ESH_PolozkyObjednavky.ObjednavkaID` points to `ESH_Objednavky` and `ESH_PolozkyObjednavky.ProduktID` points to `ESH_Produkty`. The schema also has CHECK constraints (ZIP code format, email, allowed statuses and payment methods, non-negative margin), a UNIQUE constraint on order item pairs and indexes on the foreign keys.

## How to run

1. Open `sql/dovhopiat_seed_data.sql` in SQL Server Management Studio.
2. Run the whole script. It can be run repeatedly, because it drops and recreates the tables.
3. The last queries in the script check the row counts and the integrity of the data.

The files are saved as UTF-8 with BOM, so the Czech characters should load correctly.

## Using the CSV files in Excel

The files use a semicolon as the separator and a decimal point. In Czech Excel, don't just double-click them. Use Data > From Text/CSV, set the delimiter to semicolon and the file origin to UTF-8, and check that numbers are loaded as numbers.

## Data quality

The first generated version had several problems, for example orders created before the customer registered, duplicate customers and products, and orders stuck in an unfinished state for years. They are listed in the report in `docs/` together with the fixes. The current data has no NULL values and no orphaned foreign keys, and the order totals match the sum of their items.

## Author

Viacheslav Dovhopiat
