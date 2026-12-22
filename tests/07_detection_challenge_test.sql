USE banking_transaction_intelligence_test;

DROP TEMPORARY TABLE IF EXISTS jyosthna_sql_alerts;

CREATE TEMPORARY TABLE jyosthna_sql_alerts AS

WITH city_coordinates AS (
    SELECT 'Hyderabad' AS city, 17.3850 AS lat, 78.4867 AS lon
    UNION ALL SELECT 'Bangalore', 12.9716, 77.5946
    UNION ALL SELECT 'Chennai', 13.0827, 80.2707
    UNION ALL SELECT 'Mumbai', 19.0760, 72.8777
    UNION ALL SELECT 'Delhi', 28.6139, 77.2090
),

base AS (
    SELECT t.*, a.account_status,
        TIMESTAMP(t.transaction_date,
                  t.transaction_time) AS txn_time
    FROM transactions t
    JOIN accounts a
        ON t.account_id = a.account_id
),

history AS (
    SELECT *,
        LAG(txn_time) OVER w AS previous_time,
        LAG(transaction_location) OVER w AS previous_location,

        LAG(transaction_status, 1) OVER w AS status1,
        LAG(transaction_status, 2) OVER w AS status2,
        LAG(transaction_status, 3) OVER w AS status3,
        LAG(txn_time, 3) OVER w AS third_previous_time,

        COUNT(*) OVER (
            PARTITION BY account_id, transaction_date
        ) AS daily_count

    FROM base

    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY txn_time, transaction_id
    )
),

location_history AS (
    SELECT h.*,
        6371 * 2 * ASIN(SQRT(LEAST(1.0,
            POWER(SIN(RADIANS(c2.lat-c1.lat)/2), 2)
            +
            COS(RADIANS(c1.lat)) *
            COS(RADIANS(c2.lat)) *
            POWER(SIN(RADIANS(c2.lon-c1.lon)/2), 2)
        ))) AS distance_km

    FROM history h

    JOIN city_coordinates c1
        ON h.previous_location = c1.city

    JOIN city_coordinates c2
        ON h.transaction_location = c2.city
),

debit_history AS (
    SELECT *,
        AVG(CAST(transaction_amount AS DOUBLE)) OVER w AS historical_average,
        COUNT(*) OVER w AS historical_count

    FROM base

    WHERE transaction_type = 'Debit'
      AND transaction_status = 'Success'

    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY txn_time, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND 1 PRECEDING
    )
)

-- R01: High-value transactions
SELECT transaction_id, account_id, transaction_amount,
       'R01' AS detection_rule,
       'High' AS risk_category,
       'Amount exceeds Rs.100000' AS reason
FROM base
WHERE transaction_amount > 100000

UNION ALL

-- R02: Multiple transactions within 10 minutes
SELECT transaction_id, account_id, transaction_amount,
       'R02', 'Low',
       'Consecutive transactions within 10 minutes'
FROM history
WHERE TIMESTAMPDIFF(
    SECOND, previous_time, txn_time
) BETWEEN 0 AND 600

UNION ALL

-- R03: Excessive daily transactions
SELECT transaction_id, account_id, transaction_amount,
       'R03', 'Medium',
       'More than 10 transactions in one day'
FROM history
WHERE daily_count > 10

UNION ALL

-- R04: Distant locations within 30 minutes
SELECT transaction_id, account_id, transaction_amount,
       'R04', 'High',
       'Locations more than 500 km apart within 30 minutes'
FROM location_history
WHERE distance_km > 500
  AND TIMESTAMPDIFF(
      SECOND, previous_time, txn_time
  ) BETWEEN 0 AND 1800

UNION ALL

-- R05: Three consecutive failures followed by success
SELECT transaction_id, account_id, transaction_amount,
       'R05', 'High',
       'Repeated failures followed by success'
FROM history
WHERE transaction_status = 'Success'
  AND status1 = 'Failed'
  AND status2 = 'Failed'
  AND status3 = 'Failed'
  AND TIMESTAMPDIFF(
      SECOND, third_previous_time, txn_time
  ) BETWEEN 0 AND 1800

UNION ALL

-- R06: Restricted accounts
SELECT transaction_id, account_id, transaction_amount,
       'R06', 'High',
       CONCAT('Transaction from ', account_status, ' account')
FROM base
WHERE account_status IN ('Blocked', 'Inactive')

UNION ALL

-- R07: Unusual historical debit amount
SELECT transaction_id, account_id, transaction_amount,
       'R07', 'Medium',
       'Debit exceeds three times historical average'
FROM debit_history
WHERE historical_count >= 5
  AND transaction_amount > 3 * historical_average;


-- Detailed suspicious activity report
SELECT *
FROM jyosthna_sql_alerts
ORDER BY detection_rule, transaction_id;


-- Overall alert summary
SELECT
    COUNT(*) AS total_alerts,
    COUNT(DISTINCT transaction_id) AS suspicious_transactions,
    COUNT(DISTINCT account_id) AS suspicious_accounts
FROM jyosthna_sql_alerts;


-- Rule-wise alert summary
SELECT detection_rule, COUNT(*) AS alert_count
FROM jyosthna_sql_alerts
GROUP BY detection_rule
ORDER BY detection_rule;