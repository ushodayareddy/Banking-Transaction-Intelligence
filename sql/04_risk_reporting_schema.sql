-- Banking Transaction Intelligence
-- Python Risk Reporting Tables
-- Does not modify the original four banking tables.

USE banking_transaction_intelligence;

-- 1. Account-level risk report
CREATE TABLE IF NOT EXISTS account_risk (
    account_id VARCHAR(10) NOT NULL,
    customer_id VARCHAR(10) NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    total_transactions INT NOT NULL,
    suspicious_transactions INT NOT NULL,
    total_alerts INT NOT NULL,
    highest_risk_score INT NOT NULL,
    risk_category VARCHAR(20) NOT NULL,

    PRIMARY KEY (account_id),

    CONSTRAINT fk_account_risk_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id)
) ENGINE=InnoDB;


-- 2. Transaction-level risk report
CREATE TABLE IF NOT EXISTS transaction_risk (
    transaction_id VARCHAR(20) NOT NULL,
    account_id VARCHAR(10) NOT NULL,
    transaction_date DATE NOT NULL,
    transaction_time TIME NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    transaction_amount DECIMAL(15,2) NOT NULL,
    transaction_mode VARCHAR(30) NOT NULL,
    merchant_name VARCHAR(100) NOT NULL,
    transaction_location VARCHAR(100) NOT NULL,
    transaction_status VARCHAR(20) NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    risk_score INT NOT NULL,
    alert_count INT NOT NULL,
    detection_rules TEXT NULL,
    risk_reasons TEXT NOT NULL,
    risk_category VARCHAR(20) NOT NULL,

    PRIMARY KEY (transaction_id),

    CONSTRAINT fk_transaction_risk_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(transaction_id),

    CONSTRAINT fk_transaction_risk_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    INDEX idx_transaction_risk_category (risk_category),
    INDEX idx_transaction_risk_account (account_id),
    INDEX idx_transaction_risk_date (transaction_date)
) ENGINE=InnoDB;


-- 3. Suspicious activity alert report
CREATE TABLE IF NOT EXISTS suspicious_activity_alerts (
    alert_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    transaction_id VARCHAR(20) NOT NULL,
    account_id VARCHAR(10) NOT NULL,
    transaction_amount DECIMAL(15,2) NOT NULL,
    detection_rule VARCHAR(10) NOT NULL,
    risk_category VARCHAR(20) NOT NULL,
    reason TEXT NOT NULL,
    risk_score INT NOT NULL,

    PRIMARY KEY (alert_id),

    UNIQUE KEY uq_alert_transaction_rule
        (transaction_id, detection_rule),

    CONSTRAINT fk_alert_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(transaction_id),

    CONSTRAINT fk_alert_account
        FOREIGN KEY (account_id)
        REFERENCES accounts(account_id),

    INDEX idx_alert_account (account_id),
    INDEX idx_alert_rule (detection_rule),
    INDEX idx_alert_risk_category (risk_category)
) ENGINE=InnoDB;


-- 4. Detection rule summary
CREATE TABLE IF NOT EXISTS detection_rule_summary (
    detection_rule VARCHAR(10) NOT NULL,
    alert_count INT NOT NULL,

    PRIMARY KEY (detection_rule)
) ENGINE=InnoDB;
