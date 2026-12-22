# Banking Transaction Intelligence — Day 02, Python module (Jyosthna)
# Adapted from the executed Colab notebook; all data is synthetic.
from pathlib import Path
import argparse
import os
import pandas as pd
import numpy as np
from datetime import datetime, timedelta

def display(value):
    print(value.to_string() if hasattr(value, "to_string") else value)

parser = argparse.ArgumentParser(description="Run R01–R07 on the common cleaned datasets.")
parser.add_argument("--input", type=Path, default=Path("data/cleaned"))
parser.add_argument("--reports", type=Path, default=Path("reports/risk"))
args = parser.parse_args()
cleaned, reports_dir = args.input, args.reports
reports_dir.mkdir(parents=True, exist_ok=True)

transactions = pd.read_csv(cleaned / "transactions.csv")
valid_transactions = transactions.copy()
clean_accounts = pd.read_csv(cleaned / "accounts.csv")
assert valid_transactions["transaction_id"].is_unique
assert clean_accounts["account_id"].is_unique
assert valid_transactions["account_id"].isin(clean_accounts["account_id"]).all()
assert valid_transactions["transaction_amount"].gt(0).all()
assert valid_transactions["transaction_type"].isin(["Credit", "Debit"]).all()
assert valid_transactions["transaction_status"].isin(["Success", "Failed", "Pending"]).all()

# Original notebook cell 18
risk_data = valid_transactions.copy()

risk_data = risk_data.merge(
    clean_accounts[
        ["account_id", "account_status", "branch_name"]
    ],
    on="account_id",
    how="left",
    validate="many_to_one"
)

risk_data["timestamp"] = pd.to_datetime(
    risk_data["transaction_date"] + " " +
    risk_data["transaction_time"]
)

risk_data = risk_data.sort_values(
    ["account_id", "timestamp", "transaction_id"]
).reset_index(drop=True)

alerts = []

def add_alert(row, rule, risk, reason):
    alerts.append({
        "transaction_id": row["transaction_id"],
        "account_id": row["account_id"],
        "transaction_amount": row["transaction_amount"],
        "detection_rule": rule,
        "risk_category": risk,
        "reason": reason
    })

print("Risk detection data prepared successfully")
print("Transactions available:", len(risk_data))

display(risk_data.head())

# Original notebook cell 19
high_value = risk_data[
    risk_data["transaction_amount"] > 100000
]

for _, row in high_value.iterrows():
    add_alert(
        row, "R01", "High",
        "Transaction amount exceeds Rs.100000"
    )

print("R01 alerts:", len(high_value))

# Original notebook cell 20
risk_data["previous_time"] = (
    risk_data.groupby("account_id")["timestamp"]
    .shift(1)
)

risk_data["time_difference"] = (
    risk_data["timestamp"] -
    risk_data["previous_time"]
).dt.total_seconds() / 60

frequent = risk_data[
    risk_data["time_difference"].between(0, 10)
]

for _, row in frequent.iterrows():
    add_alert(
        row, "R02", "Low",
        "Consecutive transactions within 10 minutes"
    )

print("R02 alerts:", len(frequent))

# Original notebook cell 21
risk_data["daily_count"] = risk_data.groupby(
    ["account_id", "transaction_date"]
)["transaction_id"].transform("count")

excessive = risk_data[
    risk_data["daily_count"] > 10
]

for _, row in excessive.iterrows():
    add_alert(
        row, "R03", "Medium",
        "Account performed more than 10 transactions in a day"
    )

print("R03 alerts:", len(excessive))

# Original notebook cell 22
from math import radians, sin, cos, asin, sqrt

coordinates = {
    "Hyderabad": (17.3850, 78.4867),
    "Bangalore": (12.9716, 77.5946),
    "Chennai": (13.0827, 80.2707),
    "Mumbai": (19.0760, 72.8777),
    "Delhi": (28.6139, 77.2090)
}

def distance_km(city1, city2):

    if city1 not in coordinates or city2 not in coordinates:
        return np.nan

    lat1, lon1 = map(radians, coordinates[city1])
    lat2, lon2 = map(radians, coordinates[city2])

    a = (
        sin((lat2-lat1)/2)**2 +
        cos(lat1)*cos(lat2)*sin((lon2-lon1)/2)**2
    )

    return 6371 * 2 * asin(sqrt(min(1, a)))

risk_data["previous_location"] = (
    risk_data.groupby("account_id")
    ["transaction_location"].shift(1)
)

risk_data["distance_km"] = risk_data.apply(
    lambda row: distance_km(
        row["previous_location"],
        row["transaction_location"]
    ),
    axis=1
)

distant = risk_data[
    (risk_data["distance_km"] > 500) &
    (risk_data["time_difference"].between(0, 30))
]

for _, row in distant.iterrows():
    add_alert(
        row, "R04", "High",
        "Transactions over 500 km apart within 30 minutes"
    )

print("R04 alerts:", len(distant))

# Original notebook cell 23
r05_count = 0

for account_id, group in risk_data.groupby("account_id"):

    failed_times = []

    for _, row in group.iterrows():

        if row["transaction_status"] == "Failed":
            failed_times.append(row["timestamp"])

        elif row["transaction_status"] == "Success":

            recent_failures = [
                t for t in failed_times
                if row["timestamp"] - t <= pd.Timedelta(minutes=30)
            ]

            if len(recent_failures) >= 3:

                add_alert(
                    row, "R05", "High",
                    "Three or more recent failures followed by success"
                )

                r05_count += 1

            failed_times = []

        else:
            failed_times = []

print("R05 alerts:", r05_count)

# Original notebook cell 24
restricted = risk_data[
    risk_data["account_status"].isin(
        ["Inactive", "Blocked"]
    )
]

for _, row in restricted.iterrows():
    add_alert(
        row, "R06", "High",
        "Transaction from " + row["account_status"] +
        " account"
    )

print("R06 alerts:", len(restricted))

# Original notebook cell 25
debits = risk_data[
    (risk_data["transaction_type"] == "Debit") &
    (risk_data["transaction_status"] == "Success")
].copy()

debits["historical_average"] = (
    debits.groupby("account_id")["transaction_amount"]
    .transform(
        lambda x: x.shift(1).expanding(min_periods=5).mean()
    )
)

unusual_debits = debits[
    debits["transaction_amount"] >
    3 * debits["historical_average"]
]

for _, row in unusual_debits.iterrows():
    add_alert(
        row, "R07", "Medium",
        "Debit exceeds three times historical average"
    )

print("R07 alerts:", len(unusual_debits))

# Original notebook cell 26
alert_report = pd.DataFrame(alerts, columns=["transaction_id", "account_id", "transaction_amount", "detection_rule", "risk_category", "reason"]).drop_duplicates(
    subset=["transaction_id", "detection_rule"]
)

print("SUSPICIOUS ACTIVITY REPORT")
print("=" * 40)

print("Total alerts:", len(alert_report))

print("Unique suspicious transactions:",
      alert_report["transaction_id"].nunique())

print("Suspicious accounts:",
      alert_report["account_id"].nunique())

print("\nAlerts by detection rule:")

display(
    alert_report["detection_rule"].value_counts()
    .sort_index()
)

display(alert_report.head(10))
# Original notebook cell 32
risk_scores = {
    "Low": 1,
    "Medium": 2,
    "High": 3
}

alert_report["risk_score"] = (
    alert_report["risk_category"].map(risk_scores)
)

transaction_risk = alert_report.groupby(
    "transaction_id"
).agg(
    risk_score=("risk_score", "max"),
    alert_count=("detection_rule", "nunique"),
    detection_rules=(
        "detection_rule",
        lambda x: ", ".join(sorted(set(x)))
    ),
    risk_reasons=(
        "reason",
        lambda x: "; ".join(sorted(set(x)))
    )
).reset_index()

final_transactions = risk_data[
    list(transactions.columns) +
    ["account_status", "branch_name"]
].merge(
    transaction_risk,
    on="transaction_id",
    how="left",
    validate="one_to_one"
)

final_transactions["risk_score"] = (
    final_transactions["risk_score"]
    .fillna(0).astype(int)
)

final_transactions["alert_count"] = (
    final_transactions["alert_count"]
    .fillna(0).astype(int)
)

final_transactions["risk_category"] = (
    final_transactions["risk_score"].map({
        0: "Normal",
        1: "Low",
        2: "Medium",
        3: "High"
    })
)

final_transactions["detection_rules"] = (
    final_transactions["detection_rules"]
    .fillna("None")
)

final_transactions["risk_reasons"] = (
    final_transactions["risk_reasons"]
    .fillna("No rule triggered")
)

print("TRANSACTION RISK CLASSIFICATION")
display(
    final_transactions["risk_category"].value_counts()
)

print("Total transactions:", len(final_transactions))

display(final_transactions.head())

# Original notebook cell 33
account_risk = final_transactions.groupby(
    "account_id"
).agg(
    total_transactions=("transaction_id", "count"),
    suspicious_transactions=(
        "risk_score",
        lambda x: (x > 0).sum()
    ),
    total_alerts=("alert_count", "sum"),
    highest_risk_score=("risk_score", "max")
).reset_index()

account_risk = clean_accounts[
    ["account_id", "customer_id",
     "branch_name", "account_status"]
].merge(
    account_risk,
    on="account_id",
    how="left"
)

count_columns = [
    "total_transactions",
    "suspicious_transactions",
    "total_alerts",
    "highest_risk_score"
]

account_risk[count_columns] = (
    account_risk[count_columns]
    .fillna(0).astype(int)
)

account_risk["risk_category"] = (
    account_risk["highest_risk_score"].map({
        0: "Normal",
        1: "Low",
        2: "Medium",
        3: "High"
    })
)

account_risk = account_risk.sort_values(
    ["highest_risk_score", "suspicious_transactions"],
    ascending=False
)

print("ACCOUNT LEVEL RISK REPORT")
display(account_risk.head(10))

print("\nAccount risk distribution:")
display(account_risk["risk_category"].value_counts())

print("Total accounts:", len(account_risk))

print("Suspicious accounts:",
      (account_risk["highest_risk_score"] > 0).sum())

# Original notebook cell 34
assert final_transactions["transaction_id"].is_unique

assert len(final_transactions) == len(valid_transactions)

assert set(alert_report["detection_rule"]).issubset({
    "R01", "R02", "R03", "R04",
    "R05", "R06", "R07"
})

assert (
    final_transactions["risk_score"] > 0
).sum() == alert_report["transaction_id"].nunique()

assert (
    account_risk["suspicious_transactions"].sum()
    == alert_report["transaction_id"].nunique()
)

assert (
    final_transactions["alert_count"].sum()
    == len(alert_report)
)

assert len(account_risk) == len(clean_accounts)

assert account_risk["total_transactions"].sum() == len(
    final_transactions
)

print("DETECTION ENGINE VALIDATION")
print("=" * 45)

print("Detection rule identifiers: PASSED")
print("Transaction uniqueness: PASSED")
print("Transaction count reconciliation: PASSED")
print("Suspicious transaction validation: PASSED")
print("Account risk validation: PASSED")
print("Alert count validation: PASSED")
print("Account count validation: PASSED")

print("\nAll validation checks completed successfully")

# Export four risk reports


alert_report.to_csv(
    reports_dir / "suspicious_activity_report.csv",
    index=False
)

final_transactions.to_csv(
    reports_dir / "transaction_risk_report.csv",
    index=False
)

account_risk.to_csv(
    reports_dir / "account_risk_report.csv",
    index=False
)

rule_summary = (
    alert_report.groupby("detection_rule")
    .size()
    .reset_index(name="alert_count")
)

rule_summary.to_csv(
    reports_dir / "detection_rule_summary.csv",
    index=False
)


print("Risk reports exported:", reports_dir)
