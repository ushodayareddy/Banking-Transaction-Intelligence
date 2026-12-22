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

import random

parser = argparse.ArgumentParser(description="Generate the original synthetic banking data.")
parser.add_argument("--output", type=Path, default=Path("data/raw"))
args = parser.parse_args()
output = args.output
output.mkdir(parents=True, exist_ok=True)
random.seed(42)
np.random.seed(42)

# Original notebook cell 2
cities = {
    "Hyderabad": "Telangana",
    "Bangalore": "Karnataka",
    "Chennai": "Tamil Nadu",
    "Mumbai": "Maharashtra",
    "Delhi": "Delhi"
}

customers = []

for i in range(1, 101):
    city = random.choice(list(cities))

    customers.append({
        "customer_id": f"C{i:04d}",
        "customer_name": f"Customer_{i}",
        "email": f"customer{i}@example.com",
        "phone_number": str(9000000000 + i),
        "city": city,
        "state": cities[city],
        "registration_date": "2023-01-01"
    })

customers = pd.DataFrame(customers)

customers.to_csv(
    output / "customers.csv",
    index=False
)

print("Customer dataset:", customers.shape)
customers.head()

# Original notebook cell 3
branches = []

for i in range(1, 11):
    city = list(cities)[(i-1) % 5]

    branches.append({
        "branch_id": f"B{i:03d}",
        "branch_name": f"{city}_Branch_{i}",
        "city": city,
        "state": cities[city],
        "branch_manager": f"Manager_{i}"
    })

branches = pd.DataFrame(branches)

branches.to_csv(
    output / "branches.csv",
    index=False
)

print("Branch dataset:", branches.shape)
branches.head()

# Original notebook cell 4
accounts = []

for i in range(1, 121):
    accounts.append({
        "account_id": f"A{i:04d}",
        "customer_id": random.choice(
            customers["customer_id"].tolist()
        ),
        "account_type": random.choice(
            ["Savings", "Current"]
        ),
        "branch_name": random.choice(
            branches["branch_name"].tolist()
        ),
        "account_open_date": "2024-01-01",
        "account_status": random.choices(
            ["Active", "Inactive", "Blocked"],
            weights=[85, 10, 5]
        )[0],
        "available_balance": random.randint(
            5000, 500000
        )
    })

accounts = pd.DataFrame(accounts)

accounts.loc[0, "account_status"] = "Active"
accounts.loc[1, "account_status"] = "Blocked"
accounts.loc[2, "account_status"] = "Inactive"
accounts.loc[119, "customer_id"] = "C9999"

accounts.to_csv(
    output / "accounts.csv",
    index=False
)

print("Account dataset:", accounts.shape)
accounts.head()

# Original notebook cell 5
transactions = []

start_date = datetime(2026, 9, 1)

for i in range(1, 2001):

    dt = start_date + timedelta(
        days=random.randint(0, 110),
        seconds=random.randint(0, 86399)
    )

    transactions.append({
        "transaction_id": f"T{i:06d}",
        "account_id": random.choice(
            accounts["account_id"].tolist()
        ),
        "transaction_date": dt.strftime("%Y-%m-%d"),
        "transaction_time": dt.strftime("%H:%M:%S"),
        "transaction_type": random.choice(
            ["Credit", "Debit"]
        ),
        "transaction_amount": random.randint(
            100, 20000
        ),
        "transaction_mode": random.choice(
            ["UPI", "ATM", "NEFT", "IMPS", "Card"]
        ),
        "merchant_name": random.choice(
            ["Amazon", "Flipkart", "Reliance",
             "DMart", "Other"]
        ),
        "transaction_location": random.choice(
            list(cities)
        ),
        "transaction_status": random.choices(
            ["Success", "Failed", "Pending"],
            weights=[85, 10, 5]
        )[0]
    })

transactions = pd.DataFrame(transactions)

print("Transaction dataset:", transactions.shape)
transactions.head()

# Original notebook cell 6
# Invalid transaction amounts
transactions.loc[0, "transaction_amount"] = -5000
transactions.loc[1, "transaction_amount"] = 0

# Missing account reference
transactions.loc[2, "account_id"] = "A9999"

# Missing transaction amount
transactions.loc[3, "transaction_amount"] = np.nan

# Inconsistent date and time formats
transactions.loc[4, "transaction_date"] = "15-11-2026"
transactions.loc[5, "transaction_date"] = "11/20/2026"
transactions.loc[6, "transaction_time"] = "02:30 PM"

# Invalid transaction type
transactions.loc[7, "transaction_type"] = "Unknown"

# High-value transaction - R01
transactions.loc[8, "transaction_amount"] = 250000

# Frequent transactions - R02 and R03
for i in range(10, 25):
    transactions.loc[i, "account_id"] = "A0001"
    transactions.loc[i, "transaction_date"] = "2026-12-20"
    transactions.loc[i, "transaction_time"] = (
        f"10:{i-10:02d}:00"
    )

# Distant locations - R04
transactions.loc[25:26, "account_id"] = "A0001"
transactions.loc[25:26, "transaction_date"] = "2026-12-21"

transactions.loc[25, "transaction_time"] = "10:00:00"
transactions.loc[26, "transaction_time"] = "10:05:00"

transactions.loc[25, "transaction_location"] = "Hyderabad"
transactions.loc[26, "transaction_location"] = "Delhi"

# Repeated failures followed by success - R05
for i in range(30, 34):
    transactions.loc[i, "account_id"] = "A0001"
    transactions.loc[i, "transaction_date"] = "2026-12-21"
    transactions.loc[i, "transaction_time"] = (
        f"11:0{i-30}:00"
    )
    transactions.loc[i, "transaction_status"] = (
        "Failed" if i < 33 else "Success"
    )

# Blocked and inactive accounts - R06
transactions.loc[34, "account_id"] = "A0002"
transactions.loc[35, "account_id"] = "A0003"

# Unusual historical debit - R07
transactions.loc[36, "account_id"] = "A0001"
transactions.loc[36, "transaction_type"] = "Debit"
transactions.loc[36, "transaction_amount"] = 450000
transactions.loc[36, "transaction_status"] = "Success"
transactions.loc[36, "transaction_date"] = "2026-12-21"

# Duplicate transactions
transactions = pd.concat(
    [transactions, transactions.iloc[40:50]],
    ignore_index=True
)

transactions.to_csv(
    output / "transactions.csv",
    index=False
)

print("Data-quality issues introduced successfully")
print("Final transaction count:", len(transactions))
