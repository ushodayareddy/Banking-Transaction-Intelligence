-- Banking Transaction Intelligence System
-- Risk Reporting Validation
-- Read-only validation script

USE banking_transaction_intelligence;

-- 1. Source and reporting table counts

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'branches', COUNT(*) FROM branches
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'account_risk', COUNT(*) FROM account_risk
UNION ALL
SELECT 'transaction_risk', COUNT(*) FROM transaction_risk
UNION ALL
SELECT 'suspicious_activity_alerts', COUNT(*) FROM suspicious_activity_alerts
UNION ALL
SELECT 'detection_rule_summary', COUNT(*) FROM detection_rule_summary;

-- 2. Suspicious activity overview

SELECT
    COUNT(*) AS total_alerts,
    COUNT(DISTINCT transaction_id) AS suspicious_transactions,
    COUNT(DISTINCT account_id) AS suspicious_accounts,
    COUNT(DISTINCT detection_rule) AS triggered_rules
FROM suspicious_activity_alerts;

-- 3. Transaction risk category distribution

SELECT
    risk_category,
    COUNT(*) AS transaction_count,
    SUM(transaction_amount) AS total_amount,
    SUM(alert_count) AS total_alerts
FROM transaction_risk
GROUP BY risk_category
ORDER BY transaction_count DESC;

-- 4. Account risk category distribution

SELECT
    risk_category,
    COUNT(*) AS account_count,
    SUM(suspicious_transactions) AS suspicious_transactions,
    SUM(total_alerts) AS total_alerts
FROM account_risk
GROUP BY risk_category
ORDER BY account_count DESC;

-- 5. Detection rule distribution

SELECT
    detection_rule,
    COUNT(*) AS actual_alert_count
FROM suspicious_activity_alerts
GROUP BY detection_rule
ORDER BY detection_rule;

-- 6. Detection rule summary consistency
-- Expected: zero rows

WITH actual_counts AS (
    SELECT detection_rule, COUNT(*) AS actual_count
    FROM suspicious_activity_alerts
    GROUP BY detection_rule
)
SELECT
    d.detection_rule,
    d.alert_count AS reported_count,
    COALESCE(a.actual_count, 0) AS actual_count
FROM detection_rule_summary d
LEFT JOIN actual_counts a
    ON d.detection_rule = a.detection_rule
WHERE d.alert_count <> COALESCE(a.actual_count, 0)
UNION ALL
SELECT
    a.detection_rule,
    NULL,
    a.actual_count
FROM actual_counts a
LEFT JOIN detection_rule_summary d
    ON a.detection_rule = d.detection_rule
WHERE d.detection_rule IS NULL;

-- 7. Duplicate alerts for the same transaction and rule
-- Expected: zero rows

SELECT
    transaction_id,
    detection_rule,
    COUNT(*) AS duplicate_count
FROM suspicious_activity_alerts
GROUP BY transaction_id, detection_rule
HAVING COUNT(*) > 1;

-- 8. Orphan and missing reporting records
-- Expected: zero for every check

SELECT 'Orphan alert transactions' AS validation_check,
       COUNT(*) AS issue_count
FROM suspicious_activity_alerts s
LEFT JOIN transactions t
    ON s.transaction_id = t.transaction_id
WHERE t.transaction_id IS NULL

UNION ALL

SELECT 'Orphan alert accounts', COUNT(*)
FROM suspicious_activity_alerts s
LEFT JOIN accounts a
    ON s.account_id = a.account_id
WHERE a.account_id IS NULL

UNION ALL

SELECT 'Missing transaction risk records', COUNT(*)
FROM transactions t
LEFT JOIN transaction_risk r
    ON t.transaction_id = r.transaction_id
WHERE r.transaction_id IS NULL

UNION ALL

SELECT 'Missing account risk records', COUNT(*)
FROM accounts a
LEFT JOIN account_risk r
    ON a.account_id = r.account_id
WHERE r.account_id IS NULL

UNION ALL

SELECT 'Orphan transaction risk records', COUNT(*)
FROM transaction_risk r
LEFT JOIN transactions t
    ON r.transaction_id = t.transaction_id
WHERE t.transaction_id IS NULL

UNION ALL

SELECT 'Orphan account risk records', COUNT(*)
FROM account_risk r
LEFT JOIN accounts a
    ON r.account_id = a.account_id
WHERE a.account_id IS NULL;

-- 9. Transaction-level alert count consistency
-- Expected: zero rows

SELECT
    r.transaction_id,
    r.alert_count AS reported_alerts,
    COUNT(s.alert_id) AS actual_alerts
FROM transaction_risk r
LEFT JOIN suspicious_activity_alerts s
    ON r.transaction_id = s.transaction_id
GROUP BY r.transaction_id, r.alert_count
HAVING r.alert_count <> COUNT(s.alert_id);

-- 10. Account-level reporting consistency
-- Expected: zero rows

WITH account_totals AS (
    SELECT account_id, COUNT(*) AS transaction_count
    FROM transactions
    GROUP BY account_id
),
alert_totals AS (
    SELECT
        account_id,
        COUNT(*) AS alert_count,
        COUNT(DISTINCT transaction_id) AS suspicious_count
    FROM suspicious_activity_alerts
    GROUP BY account_id
)
SELECT
    r.account_id,
    r.total_transactions AS reported_transactions,
    COALESCE(t.transaction_count, 0) AS actual_transactions,
    r.total_alerts AS reported_alerts,
    COALESCE(s.alert_count, 0) AS actual_alerts,
    r.suspicious_transactions AS reported_suspicious,
    COALESCE(s.suspicious_count, 0) AS actual_suspicious
FROM account_risk r
LEFT JOIN account_totals t
    ON r.account_id = t.account_id
LEFT JOIN alert_totals s
    ON r.account_id = s.account_id
WHERE r.total_transactions <> COALESCE(t.transaction_count, 0)
   OR r.total_alerts <> COALESCE(s.alert_count, 0)
   OR r.suspicious_transactions <> COALESCE(s.suspicious_count, 0);

-- 11. Cross-report aggregate reconciliation

SELECT
    (SELECT COUNT(*) FROM suspicious_activity_alerts)
        AS actual_alerts,
    (SELECT SUM(alert_count) FROM transaction_risk)
        AS transaction_report_alerts,
    (SELECT SUM(total_alerts) FROM account_risk)
        AS account_report_alerts,
    (SELECT SUM(alert_count) FROM detection_rule_summary)
        AS rule_summary_alerts;

-- 12. Final baseline validation

SELECT
    validation_check,
    expected_count,
    actual_count,
    CASE
        WHEN expected_count = actual_count THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM (
    SELECT 'Customers' AS validation_check,
           100 AS expected_count,
           COUNT(*) AS actual_count FROM customers
    UNION ALL
    SELECT 'Branches', 10, COUNT(*) FROM branches
    UNION ALL
    SELECT 'Accounts', 119, COUNT(*) FROM accounts
    UNION ALL
    SELECT 'Transactions', 1984, COUNT(*) FROM transactions
    UNION ALL
    SELECT 'Account risk records', 119, COUNT(*) FROM account_risk
    UNION ALL
    SELECT 'Transaction risk records', 1984, COUNT(*) FROM transaction_risk
    UNION ALL
    SELECT 'Total alerts', 440, COUNT(*) FROM suspicious_activity_alerts
    UNION ALL
    SELECT 'Suspicious transactions', 409,
           COUNT(DISTINCT transaction_id) FROM suspicious_activity_alerts
    UNION ALL
    SELECT 'Suspicious accounts', 27,
           COUNT(DISTINCT account_id) FROM suspicious_activity_alerts
    UNION ALL
    SELECT 'Detection rules', 7, COUNT(*) FROM detection_rule_summary
) AS validation_results;
