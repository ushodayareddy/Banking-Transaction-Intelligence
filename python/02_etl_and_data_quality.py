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

parser = argparse.ArgumentParser(description="Clean and validate four raw banking CSVs.")
parser.add_argument("--input", type=Path, default=Path("data/raw"))
parser.add_argument("--output", type=Path, default=Path("data/cleaned"))
parser.add_argument("--reports", type=Path, default=Path("reports/data_quality"))
args = parser.parse_args()
raw, cleaned, reports_dir = args.input, args.output, args.reports
cleaned.mkdir(parents=True, exist_ok=True)
reports_dir.mkdir(parents=True, exist_ok=True)

# Original notebook cell 8
customers = pd.read_csv(
    raw / "customers.csv",
    dtype={"phone_number": str}
)

accounts = pd.read_csv(
    raw / "accounts.csv"
)

branches = pd.read_csv(
    raw / "branches.csv"
)

transactions = pd.read_csv(
    raw / "transactions.csv"
)

datasets = {
    "Customers": customers,
    "Accounts": accounts,
    "Branches": branches,
    "Transactions": transactions
}

print("All four datasets imported successfully")

for name, df in datasets.items():
    print(name, ":", df.shape)

# Original notebook cell 9
for name, df in datasets.items():

    print("\n" + "=" * 50)
    print(name.upper())
    print("=" * 50)

    print("Total records:", len(df))
    print("Total columns:", len(df.columns))

    print("\nColumn names:")
    print(df.columns.tolist())

    print("\nData types:")
    print(df.dtypes)

    print("\nMissing values:")
    print(df.isnull().sum())

    print("\nDuplicate records:")
    print(df.duplicated().sum())

# Original notebook cell 10
profile = []

for name, df in datasets.items():

    profile.append({
        "Dataset": name,
        "Total Records": len(df),
        "Total Columns": len(df.columns),
        "Missing Values": df.isnull().sum().sum(),
        "Duplicate Records": df.duplicated().sum()
    })

profiling_report = pd.DataFrame(profile)

print("DATA PROFILING REPORT")
display(profiling_report)

# Original notebook cell 11
print("DATA QUALITY ISSUES")
print("=" * 40)

duplicate_ids = transactions[
    transactions.duplicated(
        "transaction_id", keep=False
    )
]

print("Rows with duplicate transaction IDs:",
      len(duplicate_ids))

invalid_customers = accounts[
    ~accounts["customer_id"].isin(
        customers["customer_id"]
    )
]

print("Invalid customer references:",
      len(invalid_customers))

invalid_accounts = transactions[
    ~transactions["account_id"].isin(
        accounts["account_id"]
    )
]

print("Invalid account references:",
      len(invalid_accounts))

invalid_amounts = transactions[
    transactions["transaction_amount"] <= 0
]

print("Invalid transaction amounts:",
      len(invalid_amounts))

missing_amounts = transactions[
    transactions["transaction_amount"].isna()
]

print("Missing transaction amounts:",
      len(missing_amounts))

invalid_types = transactions[
    ~transactions["transaction_type"].isin(
        ["Credit", "Debit"]
    )
]

print("Invalid transaction types:",
      len(invalid_types))

# Original notebook cell 12
clean_customers = customers.drop_duplicates(
    subset="customer_id"
).copy()

clean_branches = branches.drop_duplicates(
    subset="branch_id"
).copy()

clean_accounts = accounts.drop_duplicates(
    subset="account_id"
).copy()

# Standardise text columns
for df in [clean_customers, clean_branches]:
    df["city"] = df["city"].str.strip().str.title()
    df["state"] = df["state"].str.strip().str.title()

clean_customers["email"] = (
    clean_customers["email"].str.strip().str.lower()
)

# Identify invalid account references
account_mask = (
    clean_accounts["customer_id"].isin(
        clean_customers["customer_id"]
    )
    &
    clean_accounts["branch_name"].isin(
        clean_branches["branch_name"]
    )
)

rejected_accounts = clean_accounts[
    ~account_mask
].copy()

clean_accounts = clean_accounts[
    account_mask
].copy()

print("Clean customers:", len(clean_customers))
print("Clean branches:", len(clean_branches))
print("Clean accounts:", len(clean_accounts))
print("Rejected accounts:", len(rejected_accounts))

# Original notebook cell 13
clean_transactions = transactions.copy()

duplicate_transactions = clean_transactions[
    clean_transactions.duplicated(keep="first")
].copy()

clean_transactions = clean_transactions.drop_duplicates().copy()

print("Original transactions:", len(transactions))
print("Duplicate records removed:", len(duplicate_transactions))
print("Remaining transactions:", len(clean_transactions))

# Original notebook cell 14
def standardise_date(value):
    for fmt in ["%Y-%m-%d", "%d-%m-%Y", "%m/%d/%Y"]:
        try:
            return datetime.strptime(
                str(value), fmt
            ).strftime("%Y-%m-%d")
        except ValueError:
            continue
    return None


def standardise_time(value):
    for fmt in ["%H:%M:%S", "%I:%M %p", "%H:%M"]:
        try:
            return datetime.strptime(
                str(value), fmt
            ).strftime("%H:%M:%S")
        except ValueError:
            continue
    return None


clean_transactions["transaction_date"] = (
    clean_transactions["transaction_date"]
    .apply(standardise_date)
)

clean_transactions["transaction_time"] = (
    clean_transactions["transaction_time"]
    .apply(standardise_time)
)

print("Date and time standardisation completed")

display(
    clean_transactions[
        ["transaction_id",
         "transaction_date",
         "transaction_time"]
    ].head(10)
)

# Original notebook cell 15
clean_transactions["transaction_amount"] = pd.to_numeric(
    clean_transactions["transaction_amount"],
    errors="coerce"
)

conflicting_ids = clean_transactions.duplicated(
    "transaction_id", keep=False
)

conflict_ids = set(
    clean_transactions.loc[
        conflicting_ids, "transaction_id"
    ]
)

required_columns = [
    "transaction_id", "account_id",
    "transaction_date", "transaction_time",
    "transaction_amount", "transaction_type",
    "transaction_mode", "transaction_status"
]

def classify_record(row):

    if row[required_columns].isna().any():
        return "Incomplete", "Missing required value"

    if row["transaction_id"] in conflict_ids:
        return "Invalid", "Conflicting transaction ID"

    if row["account_id"] not in clean_accounts["account_id"].values:
        return "Incomplete", "Missing valid account reference"

    if row["transaction_amount"] <= 0:
        return "Invalid", "Non-positive transaction amount"

    if row["transaction_type"] not in ["Credit", "Debit"]:
        return "Invalid", "Incorrect transaction type"

    if row["transaction_status"] not in [
        "Success", "Failed", "Pending"
    ]:
        return "Invalid", "Incorrect transaction status"

    if row["transaction_mode"] not in [
        "UPI", "ATM", "NEFT", "IMPS", "Card"
    ]:
        return "Invalid", "Incorrect transaction mode"

    return "Valid", "Passed validation"


clean_transactions[
    ["record_status", "validation_reason"]
] = clean_transactions.apply(
    classify_record,
    axis=1,
    result_type="expand"
)

valid_transactions = clean_transactions[
    clean_transactions["record_status"] == "Valid"
].copy()

invalid_transactions = clean_transactions[
    clean_transactions["record_status"] == "Invalid"
].copy()

incomplete_transactions = clean_transactions[
    clean_transactions["record_status"] == "Incomplete"
].copy()

print("TRANSACTION CLASSIFICATION REPORT")
print("=" * 40)

print("Valid:", len(valid_transactions))
print("Invalid:", len(invalid_transactions))
print("Incomplete:", len(incomplete_transactions))
print("Duplicates removed:", len(duplicate_transactions))

display(
    clean_transactions["validation_reason"].value_counts()
)

# Original notebook cell 16
quality_report = pd.DataFrame({
    "Category": [
        "Original Transactions",
        "Duplicate Records Removed",
        "Valid Transactions",
        "Invalid Transactions",
        "Incomplete Transactions"
    ],
    "Count": [
        len(transactions),
        len(duplicate_transactions),
        len(valid_transactions),
        len(invalid_transactions),
        len(incomplete_transactions)
    ]
})

display(quality_report)

total_processed = (
    len(duplicate_transactions)
    + len(valid_transactions)
    + len(invalid_transactions)
    + len(incomplete_transactions)
)

assert total_processed == len(transactions)

print("Data reconciliation: PASSED")
print("All source records accounted for")

# Export cleaned records and quarantined records


clean_customers.to_csv(
    cleaned / "customers.csv", index=False
)

clean_branches.to_csv(
    cleaned / "branches.csv", index=False
)

clean_accounts.to_csv(
    cleaned / "accounts.csv", index=False
)

# Export only original database columns
valid_transactions[transactions.columns].to_csv(
    cleaned / "transactions.csv", index=False
)



reports = {
    "invalid_transactions": invalid_transactions,
    "incomplete_transactions": incomplete_transactions,
    "duplicate_transactions": duplicate_transactions,
    "rejected_accounts": rejected_accounts,
    "data_quality_report": quality_report,
    "profiling_report": profiling_report
}

for name, df in reports.items():
    df.to_csv(
        reports_dir / f"{name}.csv",
        index=False
    )



# Re-read the exported CSV files and check data quality
vc = pd.read_csv(cleaned / "customers.csv")
va = pd.read_csv(cleaned / "accounts.csv")
vb = pd.read_csv(cleaned / "branches.csv")
vt = pd.read_csv(cleaned / "transactions.csv")

checks = {
    "Duplicate transaction IDs":
        vt["transaction_id"].duplicated().sum(),

    "Invalid account references":
        (~vt["account_id"].isin(va["account_id"])).sum(),

    "Invalid customer references":
        (~va["customer_id"].isin(vc["customer_id"])).sum(),

    "Invalid branch references":
        (~va["branch_name"].isin(vb["branch_name"])).sum(),

    "Missing transaction amounts":
        vt["transaction_amount"].isna().sum(),

    "Negative amounts":
        (vt["transaction_amount"] < 0).sum(),

    "Zero amounts":
        (vt["transaction_amount"] == 0).sum(),

    "Invalid transaction dates":
        pd.to_datetime(
            vt["transaction_date"],
            format="%Y-%m-%d",
            errors="coerce"
        ).isna().sum(),

    "Invalid transaction times":
        pd.to_datetime(
            vt["transaction_time"],
            format="%H:%M:%S",
            errors="coerce"
        ).isna().sum(),

    "Invalid transaction types":
        (~vt["transaction_type"].isin(
            ["Credit", "Debit"]
        )).sum()
}

verification_report = pd.DataFrame(
    list(checks.items()),
    columns=["Validation Check", "Issues Found"]
)

display(verification_report)

if all(value == 0 for value in checks.values()):
    print("VALIDATION PASSED: Ready for MySQL loading")
else:
    print("VALIDATION FAILED: Review remaining issues")

print("\nCleaned dataset record counts:")
print("Customers:", len(vc))
print("Accounts:", len(va))
print("Branches:", len(vb))
print("Transactions:", len(vt))

verification_report.to_csv(reports_dir / "export_validation.csv", index=False)
assert all(value == 0 for value in checks.values()), "Exported data validation failed"
