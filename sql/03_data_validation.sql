-- Banking Transaction Intelligence
-- Database Data Validation Script

USE banking_transaction_intelligence;

-- 1. Verify total records in all four tables

SELECT 'branches' AS table_name, COUNT(*) AS total_records
FROM branches
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;


-- 2. Verify expected record counts

SELECT 'branches' AS table_name,
       COUNT(*) AS actual_records,
       10 AS expected_records,
       IF(COUNT(*) = 10, 'PASS', 'CHECK') AS validation
FROM branches
UNION ALL
SELECT 'customers', COUNT(*), 100,
       IF(COUNT(*) = 100, 'PASS', 'CHECK')
FROM customers
UNION ALL
SELECT 'accounts', COUNT(*), 119,
       IF(COUNT(*) = 119, 'PASS', 'CHECK')
FROM accounts
UNION ALL
SELECT 'transactions', COUNT(*), 1984,
       IF(COUNT(*) = 1984, 'PASS', 'CHECK')
FROM transactions;


-- 3. Check accounts without matching customers

SELECT COUNT(*) AS accounts_without_customers
FROM accounts a
LEFT JOIN customers c
ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 4. Check accounts without matching branches

SELECT COUNT(*) AS accounts_without_branches
FROM accounts a
LEFT JOIN branches b
ON a.branch_name = b.branch_name
WHERE b.branch_name IS NULL;


-- 5. Check transactions without matching accounts

SELECT COUNT(*) AS transactions_without_accounts
FROM transactions t
LEFT JOIN accounts a
ON t.account_id = a.account_id
WHERE a.account_id IS NULL;


-- 6. Transaction status summary

SELECT transaction_status, COUNT(*) AS total_transactions
FROM transactions
GROUP BY transaction_status;


-- 7. Account status summary

SELECT account_status, COUNT(*) AS total_accounts
FROM accounts
GROUP BY account_status;
