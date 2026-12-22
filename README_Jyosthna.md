# Day 02 — Jyosthna's Python module handoff

This ZIP contains runnable Python source extracted from the executed Colab notebook, the original notebook with saved outputs, synthetic raw data, cleaned data, quality reports, final risk reports, and a rule/threshold summary. The original notebook has not been changed.

## For Usha: integrate these folders
Copy the files into corresponding folders in the team's existing Banking-Transaction-Intelligence project:
- python/ — three portable scripts, requirements and original Colab notebook.
- data/raw/ — reproducibly generated source CSVs.
- data/cleaned/ — verified against Usha's current handoff; identical CSV values and row order. No need to overwrite matching files.
- reports/data_quality/ — data-quality reports, including the additional exported-CSV validation table.
- reports/risk/ — four final risk reports for integration.
- documentation/ — rule summary and independent rerun evidence for the combined documentation PDF.

Do not replace Usha's MySQL scripts or reload populated tables. No passwords or MySQL settings are included. Keep data private within the team.

## Quick reproducibility
Use Python 3 and run commands from the extracted ZIP's root or the team's root. Install dependencies (in a virtual environment if needed):

    python -m pip install -r python/requirements.txt

To rerun the detection module on common cleaned CSVs:

    python python/03_suspicious_activity_detection.py

To rerun the complete pipeline in a fresh copy or separate test directory:

    python python/01_generate_synthetic_data.py
    python python/02_etl_and_data_quality.py
    python python/03_suspicious_activity_detection.py

Each script overwrites files of the same name in its output directories. Preserve the existing team data before rerunning. Each script accepts alternative paths via --help. The portable scripts do not require MySQL or Colab. The original notebook is for Google Colab and retains its download cells.

## Expected results for this data
Customers 100, branches 10, accounts 119, transactions 1,984. Risk reports: 440 alerts; 409 distinct flagged transactions; 27 flagged accounts. Transaction distribution: Normal 1,575 / High 401 / Medium 7 / Low 1. These are alerts for review, not verified fraud.

The portable scripts remove Colab-only downloads, expose file paths as arguments, and let detection run independently using cleaned CSVs. Rule logic is unchanged. The all-rules-fired assertion is checked for this particular synthetic dataset rather than required for all inputs. The independent rerun and comparison are recorded in documentation/validation_evidence.txt. Add actual Colab screenshots to the team's final combined report; do not claim that local MySQL loading or SQL detection was completed.
