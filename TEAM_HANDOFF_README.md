# Banking Transaction Intelligence - Team Handoff

## Database
Database name: banking_transaction_intelligence
MySQL version: 8.4

## Database tables
1. branches
2. customers
3. accounts
4. transactions

## Setup instructions

Run these commands from the project root folder.

1. Create the database and tables:

mysql -u root -p < sql/01_database_schema.sql

2. Enable local file loading on the MySQL server:

mysql -u root -p -e "SET GLOBAL local_infile=ON;"

3. Load the CSV datasets:

mysql --local-infile=1 -u root -p < sql/02_data_loading.sql

4. Validate the database:

mysql -u root -p < sql/03_data_validation.sql

## Expected record counts

Branches: 10
Customers: 100
Accounts: 119
Transactions: 1984
Total: 2213

## Important
- Run setup on a new, empty database.
- Run commands from the project root folder.
- Do not run the loading script repeatedly on populated tables.
- Keep the repository and datasets private.
- Never share database passwords.
