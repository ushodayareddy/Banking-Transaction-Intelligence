# Jyosthna — Day 02: Python ETL and suspicious activity detection

## Purpose
Build a reproducible processing pipeline for synthetic banking records, quarantine data-quality failures, detect unusual transaction patterns using seven rules, and export investigation reports for database and dashboard integration.

## ETL process and results
1. Generate four synthetic CSV files with a fixed seed (42), including deliberate data faults and suspicious activity examples.
2. Profile records for missing fields, duplicates, invalid references, amounts and types.
3. Remove exact duplicate transaction copies; quarantine conflicting IDs. Standardise dates and times. Validate account-to-customer/branch and transaction-to-account relationships.
4. Separate valid, invalid and incomplete transactions, preserving excluded data in reports. Keep failed/pending transactions and transactions associated with restricted accounts for monitoring.
5. Export validated datasets and reconcile all source rows.

| Dataset | Raw rows | Cleaned rows |
|---|---:|---:|
| Customers | 100 | 100 |
| Branches | 10 | 10 |
| Accounts | 120 | 119 |
| Transactions | 2010 | 1984 |
| Total | 2240 | 2213 |

Transaction reconciliation: 2010 = 10 duplicate copies + 3 invalid + 13 incomplete + 1984 valid. One account was rejected for an invalid customer reference. Incomplete transactions include a missing amount and missing valid account references, including references to the rejected account. Invalid transactions contain non-positive amounts or an unknown type. Two inconsistent date formats and one inconsistent time format were standardised. All ten exported CSV validation checks returned zero issues.

## Seven detection rules
| Rule | Implemented condition | Severity | Alerts | Representative flagged transaction |
|---|---|---|---:|---|
| R01 | Amount strictly greater than INR 100,000 | High | 2 | T000009 |
| R02 | Previous transaction on same account was 0–10 minutes earlier, inclusive | Low | 18 | T000012 |
| R03 | Same account has more than 10 records on a calendar day; all records on that day are flagged | Medium | 15 | T000011 |
| R04 | Consecutive same-account locations are more than 500 km apart and 0–30 minutes apart, inclusive, using Haversine distances between city coordinates | High | 15 | T000027 |
| R05 | At least three consecutive failed attempts in prior 30 minutes followed by a success; pending or successful attempts reset the failure sequence | High | 1 | T000034 |
| R06 | Current account master status is Blocked or Inactive | High | 384 | T000035 |
| R07 | A successful debit strictly exceeds three times the mean of prior successful debits, with at least five earlier observations | Medium | 5 | T000037 |

Thresholds are illustrative project settings, not official banking standards. R01–R06 include transaction attempts where appropriate; R07 uses successful debits only. Records are ordered by account, timestamp and transaction ID. Risk levels map to scores Normal=0, Low=1, Medium=2 and High=3; the highest severity wins if multiple rules trigger. Each transaction/rule pair is counted once.

## Actual rerun results
- 1,984 valid transactions, 440 rule alerts, 409 distinct alerted transactions, 27 alerted accounts.
- Transaction risk distribution: Normal 1,575; High 401; Medium 7; Low 1.
- Account risk distribution: Normal 92; High 26; Medium 1; Low 0.
- 119 accounts total. Report totals, uniqueness and alert counts reconcile.
- All four cleaned CSVs and all six existing quality reports compared to the team handoff: every value matched in the same row order.
- Seven representative transaction/rule pairs were checked in the reproduced alert report.

## Output interpretation
Use transaction_risk_report.csv for one-row-per-transaction counts and risk charts; account_risk_report.csv for account indicators; suspicious_activity_report.csv for one-row-per-alert analysis; detection_rule_summary.csv for rule counts. Joining raw alerts directly to transactions can multiply transaction counts. A Normal label means no rule triggered, not proof of safety.

## Limitations and improvements
All records are generated for training; this is not a fraud-prediction model. R06 accounts for 384 of 440 alerts because of the intentionally constructed synthetic data. There are no fraud labels to measure precision or recall. R04 uses city-centre coordinates, not actual customer travel. R06 uses current account status, not historical status at transaction time. R03 flags an entire day retrospectively. R07 uses a historical mean that is sensitive to outliers; a production model would use a calibrated baseline. Negative amounts are quarantined because no reversal/refund reference exists. ETL is tailored to the supplied synthetic schema; broader production validation and incremental processing are not implemented.

## Integration status
Python generation, cleaning, detection and risk exports reproduced successfully. Usha owns MySQL data loading and integration; Shreya owns SQL investigation and Power BI. SQL equivalents of R01–R07 and local MySQL execution are not included in this Python handoff and still need team validation. Reconciliation checks do not prove real-world detection accuracy.
