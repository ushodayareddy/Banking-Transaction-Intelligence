# Banking Transaction Intelligence System

## 1. Project Overview

The **Banking Transaction Intelligence System** is a Data Engineering project designed to process banking transaction data, maintain structured records in MySQL, perform data quality validation, and identify potentially suspicious financial activities.

The project combines Python-based ETL processing, MySQL database management, SQL-based fraud detection, and analytical reporting.

## 2. Project Objectives

- Build a structured relational database for banking operations.
- Process and validate customer, account, branch, and transaction data.
- Maintain data integrity using primary and foreign keys.
- Identify suspicious transaction patterns using predefined detection rules.
- Generate account-level and transaction-level risk reports.
- Support further SQL analytics and dashboard development.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.14 | ETL and data processing |
| Pandas | Data cleaning and transformation |
| NumPy | Numerical operations |
| MySQL 8.4 | Relational database |
| SQL | Database operations and fraud detection |
| Jupyter Notebook | Development and exploration |
| Git and GitHub | Version control and collaboration |
| Power BI | Planned analytical dashboard |

## 4. System Architecture

The project follows this workflow:

1. **Data Sources:** Banking customers, accounts, branches, and transactions.
2. **ETL Processing:** Python scripts process and validate the datasets.
3. **Database Layer:** MySQL stores the structured banking records.
4. **Fraud Detection:** Python and SQL apply suspicious activity detection rules.
5. **Risk Reporting:** Risk reports are generated and stored in MySQL.
6. **Analytics:** SQL analytics and dashboard development support business insights.

## 5. Database Design

The MySQL database contains eight tables.

### Core tables
- `branches`
- `customers`
- `accounts`
- `transactions`

### Risk reporting tables
- `account_risk`
- `transaction_risk`
- `suspicious_activity_alerts`
- `detection_rule_summary`

Primary keys and foreign keys maintain relational integrity between the tables.

## 6. Dataset Summary

| Dataset | Records |
|---|---:|
| Customers | 100 |
| Accounts | 119 |
| Branches | 10 |
| Transactions | 1,984 |

All four core datasets were loaded and validated in MySQL.

## 7. Suspicious Activity Detection

The system implements seven detection rules:

- R01 – High-value transactions.
- R02 – Rapid consecutive transactions.
- R03 – High daily transaction frequency.
- R04 – Unusual geographical transaction movement.
- R05 – Failed transactions followed by a successful transaction.
- R06 – Transactions associated with blocked or inactive accounts.
- R07 – Unusually high debit transactions compared with historical averages.

### Detection results

| Metric | Result |
|---|---:|
| Total alerts | 440 |
| Distinct suspicious transactions | 409 |
| Suspicious accounts | 27 |
| Detection rules | 7 |

Python and SQL detection results were compared to validate consistency.

## 8. Project Structure

```text
Banking-Transaction-Intelligence/
├── data/
│   ├── raw/
│   ├── cleaned/
│   └── rejected/
├── dashboard/
├── documentation/
│   ├── project_report/
│   └── screenshots/
├── python/
│   ├── 01_generate_synthetic_data.py
│   ├── 02_etl_and_data_quality.py
│   ├── 03_suspicious_activity_detection.py
│   ├── Banking_Transaction_Intelligence.ipynb
│   └── requirements.txt
├── reports/
│   ├── data_quality/
│   ├── risk/
│   └── validation/
├── sql/
│   ├── 01_database_schema.sql
│   ├── 02_data_loading.sql
│   ├── 03_data_validation.sql
│   ├── 04_risk_reporting_schema.sql
│   ├── 05_load_risk_reports.sql
│   └── 07_suspicious_activity_detection.sql
├── .gitignore
└── README.md
```

## 9. Setup and Execution

### Step 1: Clone the repository

```bash
git clone https://github.com/ushodayareddy/Banking-Transaction-Intelligence.git
cd Banking-Transaction-Intelligence
```

### Step 2: Create a Python virtual environment

```bash
python3 -m venv .venv
source .venv/bin/activate
```

### Step 3: Install dependencies

```bash
python -m pip install -r python/requirements.txt
```

### Step 4: Prepare the datasets

Place the approved CSV datasets in the appropriate local `data/` folders. Dataset files are excluded from this Git repository.

### Step 5: Run Python ETL

```bash
python python/02_etl_and_data_quality.py
```

### Step 6: Run suspicious activity detection

```bash
python python/03_suspicious_activity_detection.py
```

### Step 7: Create and load the MySQL database

From the project root, execute the SQL scripts in the appropriate order:

1. `01_database_schema.sql`
2. `02_data_loading.sql`
3. `03_data_validation.sql`
4. `04_risk_reporting_schema.sql`
5. `05_load_risk_reports.sql`
6. `07_suspicious_activity_detection.sql`

The cleaned datasets and generated risk reports must be available in their expected local paths before running the respective loading scripts.

Configure MySQL credentials locally. Do not store passwords in source files.

## 10. Team Contributions

| Team Member | Responsibility |
|---|---|
| Team Leader | MySQL database creation, schema management, data loading, integration and coordination |
| Jyosthna | Python ETL, data quality validation and suspicious activity detection |
| Shreya | SQL analytics and Power BI dashboard development |

## 11. Repository Contents

This repository contains the Python implementation, SQL scripts, notebook, project documentation, and setup instructions.

Datasets, generated reports, screenshots, and local environment files are excluded to avoid committing unnecessary or sensitive project data.

## 12. Future Enhancements

- Complete business-focused SQL analytics.
- Develop interactive Power BI dashboards.
- Add automated ETL scheduling.
- Introduce real-time transaction monitoring.
- Improve fraud detection with advanced analytical models.

---

**Project:** Banking Transaction Intelligence System
**Domain:** Data Engineering and Banking Analytics
**Database:** MySQL
**ETL and Detection:** Python and SQL

## SQL Investigation and Analytics

The SQL investigation module developed by Shreya
contains 15 analytical queries implemented in
`sql/08_investigation_queries.sql`.

The module covers:

- Account-level transaction activity
- Customer-level debit and credit analysis
- Payment mode and branch-wise analysis
- Failed and repeated failed transactions
- Unusually high daily debit amounts
- Inactive accounts
- Daily and monthly transaction trends
- Customer transaction activity rankings
- Geographic transaction analysis
- Monthly increases in account activity

### Execution

Execute `sql/08_investigation_queries.sql` after
completing the database setup and data loading.

### Integration Validation

- All 15 investigation queries executed.
- No SQL errors, warnings or truncation messages found.
- 16 SQL execution screenshots retained locally.
- All 1,984 transactions and 119 accounts preserved.
- All 440 suspicious activity alerts preserved.
- 409 unique suspicious transactions preserved.
- 27 suspicious accounts preserved.

The SQL investigation module is read-only and does
not modify the existing database records.

