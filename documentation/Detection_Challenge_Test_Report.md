# Detection Challenge Test Report

## Project
Banking Transaction Intelligence System

## Objective
Independently validate all seven SQL suspicious activity
detection rules using controlled positive, negative and
boundary test scenarios.

## Test Environment
- Database: banking_transaction_intelligence_test
- Separate from the main project database
- Same schema as the main database
- Synthetic test customer: 1
- Synthetic test branch: 1
- Synthetic test accounts: 13
- Synthetic test transactions: 56

## Test Results

| Rule | Assertions | Passed | Failed |
|---|---:|---:|---:|
| R01 - High-value transactions | 2 | 2 | 0 |
| R02 - Rapid consecutive transactions | 2 | 2 | 0 |
| R03 - Excessive daily transactions | 5 | 5 | 0 |
| R04 - Geographic anomalies | 2 | 2 | 0 |
| R05 - Repeated failed transactions | 2 | 2 | 0 |
| R06 - Restricted accounts | 3 | 3 | 0 |
| R07 - Historical debit anomalies | 3 | 3 | 0 |
| Total | 19 | 19 | 0 |

Assertion pass rate: 100%.

## Generated Alerts

| Detection Rule | Alerts |
|---|---:|
| R01 | 1 |
| R02 | 6 |
| R03 | 11 |
| R04 | 1 |
| R05 | 1 |
| R06 | 2 |
| R07 | 1 |
| Total | 23 |

- Distinct suspicious transactions: 22
- Distinct suspicious accounts: 9
- SQL execution exit code: 0
- SQL errors: 0
- SQL warnings: 0

## Original Database Verification

The following main database counts remained unchanged:

- Transactions: 1984
- Suspicious activity alerts: 440
- Distinct suspicious transactions: 409
- Distinct suspicious accounts: 27

## Reproducibility

1. Create an empty banking_transaction_intelligence_test database.
2. Import documentation/database_schema/complete_database_schema.sql.
3. Execute tests/01_challenge_test_data.sql once.
4. Execute tests/07_detection_challenge_test.sql and
   tests/02_challenge_assertions.sql in the same MySQL session.
5. Verify all 19 assertions return PASS.

## Limitations

These tests validate selected implemented SQL rule conditions
and threshold boundaries using synthetic records.

The 100% assertion pass rate does not represent real-world
fraud detection accuracy, precision or recall.

The Python and SQL implementations were separately reconciled
on the main dataset. These challenge assertions test SQL.

## Conclusion

All seven SQL detection rules successfully passed the
19 designed assertions. The original project database
baseline counts remained unchanged.
