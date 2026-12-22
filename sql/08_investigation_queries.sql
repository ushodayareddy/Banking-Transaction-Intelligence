USE banking_transaction_intelligence;
-- Query 1: Total transactions performed by each account
SELECT
    account_id,
    COUNT(transaction_id) AS total_transactions
FROM transactions
GROUP BY account_id
ORDER BY total_transactions DESC;
-- QUERY 2: Top 10 accounts based on transaction count

SELECT
    account_id,
    COUNT(transaction_id) AS total_transactions
FROM transactions
GROUP BY account_id
ORDER BY total_transactions DESC
LIMIT 10;
-- Query 3: Total debit amount for each customer
SELECT
    a.customer_id,
    SUM(t.transaction_amount) AS total_debit
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_type = 'Debit'
  AND t.transaction_status = 'Success'
GROUP BY a.customer_id
ORDER BY total_debit DESC;
-- Query 4: Total credit amount for each customer
SELECT
    a.customer_id,
    SUM(t.transaction_amount) AS total_credit
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_type = 'Credit'
  AND t.transaction_status = 'Success'
GROUP BY a.customer_id
ORDER BY total_credit DESC;
-- Query 5 – Transaction activity by payment mode
SELECT
    transaction_mode,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS total_amount
FROM transactions
GROUP BY transaction_mode
ORDER BY total_transactions DESC;
-- Query 6 – Branch-wise transaction activity
SELECT
    a.branch_name,
    COUNT(t.transaction_id) AS total_transactions,
    SUM(t.transaction_amount) AS total_amount
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
GROUP BY a.branch_name
ORDER BY total_transactions DESC;
-- Query 7 – Failed transactions by account
SELECT
    account_id,
    COUNT(*) AS failed_transactions
FROM transactions
WHERE transaction_status = 'Failed'
GROUP BY account_id
ORDER BY failed_transactions DESC;
-- Query 8 – Accounts with unusually high daily debit amounts
SELECT
    account_id,
    transaction_date,
    SUM(transaction_amount) AS daily_debit
FROM transactions
WHERE transaction_type = 'Debit'
  AND transaction_status = 'Success'
GROUP BY account_id, transaction_date
HAVING SUM(transaction_amount) > 100000
ORDER BY daily_debit DESC;
-- Query 9 – Accounts without any transactions
SELECT
    a.account_id,
    a.customer_id,
    a.account_status
FROM accounts a
LEFT JOIN transactions t ON a.account_id = t.account_id
WHERE t.transaction_id IS NULL;
-- Query 10 – Daily transaction trends
SELECT
    transaction_date,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS total_amount
FROM transactions
GROUP BY transaction_date
ORDER BY transaction_date;
-- Query 11 – Monthly transaction trends
SELECT
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS total_amount
FROM transactions
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY month;
-- Query 12 – Customers with highest transaction activity
SELECT
    a.customer_id,
    COUNT(t.transaction_id) AS total_transactions
FROM accounts a
JOIN transactions t ON a.account_id = t.account_id
GROUP BY a.customer_id
ORDER BY total_transactions DESC
LIMIT 10;
-- Query 13 – Transactions by location
SELECT
    transaction_location,
    COUNT(*) AS total_transactions,
    SUM(transaction_amount) AS total_amount
FROM transactions
GROUP BY transaction_location
ORDER BY total_transactions DESC;
-- Query 14 – Accounts with repeated failed transactions
SELECT
    account_id,
    COUNT(*) AS failed_transactions
FROM transactions
WHERE transaction_status = 'Failed'
GROUP BY account_id
HAVING COUNT(*) >= 3
ORDER BY failed_transactions DESC;
-- Query 15 – Accounts with increased activity compared with previous month
WITH monthly_activity AS (
    SELECT
        account_id,
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        COUNT(*) AS transaction_count
    FROM transactions
    GROUP BY account_id, DATE_FORMAT(transaction_date, '%Y-%m')
),
activity_comparison AS (
    SELECT
        account_id,
        month,
        transaction_count,
        LAG(transaction_count) OVER (
            PARTITION BY account_id
            ORDER BY month
        ) AS previous_month_count
    FROM monthly_activity
)
SELECT
    account_id,
    month,
    previous_month_count,
    transaction_count AS current_month_count
FROM activity_comparison
WHERE transaction_count > previous_month_count
ORDER BY month, current_month_count DESC;