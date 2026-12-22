USE banking_transaction_intelligence_test;

START TRANSACTION;

-- Synthetic test customer

INSERT INTO customers
(customer_id, customer_name, email, phone_number,
 city, state, registration_date)
VALUES
('TC001', 'Test Customer', 'test@example.com',
 '9000000000', 'Bangalore', 'Karnataka', '2026-01-01');

-- Synthetic test branch

INSERT INTO branches
(branch_id, branch_name, city, state, branch_manager)
VALUES
('TB001', 'Test Branch', 'Bangalore',
 'Karnataka', 'Test Manager');

-- Separate accounts for each test scenario

INSERT INTO accounts
(account_id, customer_id, account_type, branch_name,
 account_open_date, account_status, available_balance)
VALUES
('TEST01', 'TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST02', 'TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST03P','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST03N','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST04', 'TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST05P','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST05N','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST06B','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Blocked', 500000),
('TEST06I','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Inactive', 500000),
('TEST06A','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST07P','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST07N','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000),
('TEST07H','TC001', 'Savings', 'Test Branch', '2026-01-01', 'Active', 500000);

-- R01: High-value transaction boundary

INSERT INTO transactions VALUES
('R01P','TEST01','2026-12-01','09:00:00','Debit',100001,'UPI','Test Merchant','Bangalore','Success'),
('R01N','TEST01','2026-12-01','11:00:00','Debit',100000,'UPI','Test Merchant','Bangalore','Success');

-- R02: Exactly 600 seconds versus 601 seconds

INSERT INTO transactions VALUES
('R02BASE','TEST02','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success'),
('R02P','TEST02','2026-12-01','09:10:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success'),
('R02N','TEST02','2026-12-01','09:20:01','Debit',1000,'UPI','Test Merchant','Bangalore','Success');

-- R03: 11 transactions versus 10 transactions

INSERT INTO transactions
SELECT
    CONCAT('R03P', LPAD(n,2,'0')),
    'TEST03P',
    '2026-12-01',
    SEC_TO_TIME(28800 + n * 3600),
    'Debit',1000,'UPI','Test Merchant',
    'Bangalore','Success'
FROM (
    SELECT 1 AS n UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6
    UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10
    UNION ALL SELECT 11
) numbers;

INSERT INTO transactions
SELECT
    CONCAT('R03N', LPAD(n,2,'0')),
    'TEST03N',
    '2026-12-01',
    SEC_TO_TIME(28800 + n * 3600),
    'Debit',1000,'UPI','Test Merchant',
    'Bangalore','Success'
FROM (
    SELECT 1 AS n UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6
    UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10
) numbers;

-- R04: Distant locations at 1800 and 1801 seconds

INSERT INTO transactions VALUES
('R04BASE','TEST04','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Delhi','Success'),
('R04P','TEST04','2026-12-01','09:30:00','Debit',1000,'UPI','Test Merchant','Mumbai','Success'),
('R04N','TEST04','2026-12-01','10:00:01','Debit',1000,'UPI','Test Merchant','Delhi','Success');

-- R05: Three failures followed by success

INSERT INTO transactions VALUES
('R05F1','TEST05P','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Failed'),
('R05F2','TEST05P','2026-12-01','09:10:00','Debit',1000,'UPI','Test Merchant','Bangalore','Failed'),
('R05F3','TEST05P','2026-12-01','09:20:00','Debit',1000,'UPI','Test Merchant','Bangalore','Failed'),
('R05P','TEST05P','2026-12-01','09:30:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success'),
('R05N1','TEST05N','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Failed'),
('R05N2','TEST05N','2026-12-01','09:10:00','Debit',1000,'UPI','Test Merchant','Bangalore','Failed'),
('R05N','TEST05N','2026-12-01','09:20:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success');

-- R06: Blocked, inactive and active accounts

INSERT INTO transactions VALUES
('R06B','TEST06B','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success'),
('R06I','TEST06I','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success'),
('R06N','TEST06A','2026-12-01','09:00:00','Debit',1000,'UPI','Test Merchant','Bangalore','Success');

-- R07: Historical successful debit average = 1000

INSERT INTO transactions
SELECT
    CONCAT(a.account_id, '_H', n),
    a.account_id,
    DATE_ADD('2026-12-01', INTERVAL n DAY),
    '09:00:00',
    'Debit',1000,'UPI','Test Merchant',
    'Bangalore','Success'
FROM accounts a
CROSS JOIN (
    SELECT 1 AS n UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5
) numbers
WHERE a.account_id IN ('TEST07P','TEST07N')
   OR (a.account_id = 'TEST07H' AND n <= 4);

-- Above threshold, exact threshold, insufficient history

INSERT INTO transactions VALUES
('R07P','TEST07P','2026-12-07','09:00:00','Debit',3001,'UPI','Test Merchant','Bangalore','Success'),
('R07N','TEST07N','2026-12-07','09:00:00','Debit',3000,'UPI','Test Merchant','Bangalore','Success'),
('R07H','TEST07H','2026-12-07','09:00:00','Debit',5000,'UPI','Test Merchant','Bangalore','Success');

COMMIT;
