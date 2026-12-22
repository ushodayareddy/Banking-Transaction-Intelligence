USE banking_transaction_intelligence_test;

WITH expected_results AS (
    SELECT 'R01' AS rule_id, 'R01P' AS test_id, 1 AS expected
    UNION ALL SELECT 'R01','R01N',0
    UNION ALL SELECT 'R02','R02P',1
    UNION ALL SELECT 'R02','R02N',0
    UNION ALL SELECT 'R03','R03P01',1
    UNION ALL SELECT 'R03','R03P11',1
    UNION ALL SELECT 'R03','R03N10',0
    UNION ALL SELECT 'R04','R04P',1
    UNION ALL SELECT 'R04','R04N',0
    UNION ALL SELECT 'R05','R05P',1
    UNION ALL SELECT 'R05','R05N',0
    UNION ALL SELECT 'R06','R06B',1
    UNION ALL SELECT 'R06','R06I',1
    UNION ALL SELECT 'R06','R06N',0
    UNION ALL SELECT 'R07','R07P',1
    UNION ALL SELECT 'R07','R07N',0
    UNION ALL SELECT 'R07','R07H',0
),
actual_results AS (
    SELECT
        e.rule_id,
        e.test_id,
        e.expected,
        COUNT(a.transaction_id) AS actual
    FROM expected_results e
    LEFT JOIN jyosthna_sql_alerts a
        ON e.rule_id = a.detection_rule
       AND e.test_id = a.transaction_id
    GROUP BY e.rule_id, e.test_id, e.expected
)
SELECT
    rule_id,
    test_id,
    expected,
    actual,
    CASE
        WHEN expected = actual THEN 'PASS'
        ELSE 'FAIL'
    END AS test_status
FROM actual_results
ORDER BY rule_id, test_id;

-- Verify R03 flags the entire qualifying day

SELECT
    'R03 full-day validation' AS test_name,
    11 AS expected,
    COUNT(*) AS actual,
    CASE WHEN COUNT(*) = 11
         THEN 'PASS' ELSE 'FAIL'
    END AS test_status
FROM jyosthna_sql_alerts
WHERE detection_rule = 'R03'
  AND account_id = 'TEST03P';

SELECT
    'R03 negative account validation' AS test_name,
    0 AS expected,
    COUNT(*) AS actual,
    CASE WHEN COUNT(*) = 0
         THEN 'PASS' ELSE 'FAIL'
    END AS test_status
FROM jyosthna_sql_alerts
WHERE detection_rule = 'R03'
  AND account_id = 'TEST03N';
