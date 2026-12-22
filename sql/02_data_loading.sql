-- Banking Transaction Intelligence
-- CSV Data Loading Script
-- Requires empty destination tables.
-- Update file paths when using this script on another computer.
-- Connect using: mysql --local-infile=1

USE banking_transaction_intelligence;

-- 1. Load branches
LOAD DATA LOCAL INFILE 'data/cleaned/branches.csv'
INTO TABLE branches
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(branch_id, branch_name, city, state, branch_manager);

-- 2. Load customers
LOAD DATA LOCAL INFILE 'data/cleaned/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_name, email, phone_number, city, state, registration_date);

-- 3. Load accounts
LOAD DATA LOCAL INFILE 'data/cleaned/accounts.csv'
INTO TABLE accounts
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(account_id, customer_id, account_type, branch_name,
 account_open_date, account_status, available_balance);

-- 4. Load transactions
LOAD DATA LOCAL INFILE 'data/cleaned/transactions.csv'
INTO TABLE transactions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(transaction_id, account_id, transaction_date, transaction_time,
 transaction_type, transaction_amount, transaction_mode,
 merchant_name, transaction_location, transaction_status);
