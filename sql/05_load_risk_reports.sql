-- Banking Transaction Intelligence
-- Python Risk Reports to MySQL Loading Script
-- Run from the project root with LOCAL INFILE enabled.
-- Destination reporting tables must be empty.

USE banking_transaction_intelligence;

-- 1. Load account risk report
LOAD DATA LOCAL INFILE 'reports/risk/account_risk_report.csv'
INTO TABLE account_risk
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(account_id, customer_id, branch_name, account_status,
 total_transactions, suspicious_transactions, total_alerts,
 highest_risk_score, risk_category);


-- 2. Load transaction risk report
-- Preserve blank detection_rules values as SQL NULL.
LOAD DATA LOCAL INFILE 'reports/risk/transaction_risk_report.csv'
INTO TABLE transaction_risk
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(transaction_id, account_id, transaction_date, transaction_time,
 transaction_type, transaction_amount, transaction_mode,
 merchant_name, transaction_location, transaction_status,
 account_status, branch_name, risk_score, alert_count,
 @detection_rules, risk_reasons, risk_category)
SET detection_rules = NULLIF(@detection_rules, '');


-- 3. Load suspicious activity alerts
-- alert_id is generated automatically by MySQL.
LOAD DATA LOCAL INFILE 'reports/risk/suspicious_activity_report.csv'
INTO TABLE suspicious_activity_alerts
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(transaction_id, account_id, transaction_amount,
 detection_rule, risk_category, reason, risk_score);


-- 4. Load detection rule summary
LOAD DATA LOCAL INFILE 'reports/risk/detection_rule_summary.csv'
INTO TABLE detection_rule_summary
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(detection_rule, alert_count);


-- 5. Display imported record counts
SELECT 'account_risk' AS table_name, COUNT(*) AS total_records
FROM account_risk
UNION ALL
SELECT 'transaction_risk', COUNT(*) FROM transaction_risk
UNION ALL
SELECT 'suspicious_activity_alerts', COUNT(*)
FROM suspicious_activity_alerts
UNION ALL
SELECT 'detection_rule_summary', COUNT(*)
FROM detection_rule_summary;
