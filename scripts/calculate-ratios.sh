#!/usr/bin/env bash
# calculate-ratios.sh — Calculate DTI, LTV, and housing expense ratios
# Usage: scripts/calculate-ratios.sh app-001.json
#        (pass the application filename — loan ID is derived from output directory)
#
# Reads: output/LOAN-YYYY-NNN/extraction.json and income-verification.json
# Writes: output/LOAN-YYYY-NNN/financial-ratios.json

set -euo pipefail

APP_INPUT="${1:-}"
if [[ -z "$APP_INPUT" ]]; then
  echo "Usage: $0 <application-filename>" >&2
  exit 1
fi

# Derive loan ID from application input (handle both full path and filename)
APP_NUM=$(basename "$APP_INPUT" .json | sed 's/app-//')
YEAR=$(date +%Y)
LOAN_ID="LOAN-${YEAR}-${APP_NUM}"
OUTPUT_DIR="output/${LOAN_ID}"

if [[ ! -d "$OUTPUT_DIR" ]]; then
  echo "Error: Output directory not found: $OUTPUT_DIR" >&2
  echo "Run normalize.sh first." >&2
  exit 1
fi

EXTRACTION="$OUTPUT_DIR/extraction.json"
INCOME="$OUTPUT_DIR/income-verification.json"

if [[ ! -f "$EXTRACTION" ]]; then
  echo "Error: extraction.json not found in $OUTPUT_DIR" >&2
  exit 1
fi

if [[ ! -f "$INCOME" ]]; then
  echo "Error: income-verification.json not found in $OUTPUT_DIR" >&2
  exit 1
fi

python3 - <<PYEOF
import json
from datetime import datetime, timezone

with open("$EXTRACTION") as f:
    extraction = json.load(f)

with open("$INCOME") as f:
    income = json.load(f)

app = extraction.get("application", extraction)
loan = app.get("loan", {})
property_info = app.get("property", {})
obligations = app.get("obligations", {})

# Loan details
loan_amount = float(loan.get("amount", 0))
property_value = float(property_info.get("estimated_value", loan_amount))
term_months = int(loan.get("term_months", 360))
interest_rate = float(loan.get("rate_estimate", 7.0)) / 100 / 12  # monthly rate

# Income
qualifying_income = float(income.get("qualifying_monthly_income", 0))

# Monthly obligations (excluding proposed housing payment)
monthly_obligations = float(obligations.get("total_monthly_debt", 0))

# Proposed monthly payment (principal + interest only)
if interest_rate > 0 and term_months > 0:
    monthly_pi = loan_amount * (interest_rate * (1 + interest_rate)**term_months) / \
                 ((1 + interest_rate)**term_months - 1)
else:
    monthly_pi = loan_amount / term_months if term_months > 0 else 0

# Estimated taxes + insurance + HOA (PITI components)
monthly_taxes = float(property_info.get("estimated_annual_taxes", property_value * 0.012)) / 12
monthly_insurance = float(property_info.get("estimated_annual_insurance", property_value * 0.005)) / 12
monthly_hoa = float(property_info.get("monthly_hoa", 0))
monthly_pmi = 0.0

# PMI: required if LTV > 80% for conventional loans
ltv_ratio = (loan_amount / property_value * 100) if property_value > 0 else 0
if ltv_ratio > 80 and loan.get("type", "conventional") in ["conventional", "conventional-30yr", "conventional-15yr"]:
    monthly_pmi = loan_amount * 0.0085 / 12  # ~0.85% annually

total_housing_payment = monthly_pi + monthly_taxes + monthly_insurance + monthly_hoa + monthly_pmi

# Ratios
front_end_dti = (total_housing_payment / qualifying_income * 100) if qualifying_income > 0 else 999
back_end_dti = ((total_housing_payment + monthly_obligations) / qualifying_income * 100) if qualifying_income > 0 else 999
housing_expense_ratio = front_end_dti  # same as front-end DTI for single family
cltv = ltv_ratio  # assuming no second mortgage; would add HELOC etc. if present

ratios = {
    "loan_id": "$LOAN_ID",
    "calculated_at": datetime.now(timezone.utc).isoformat(),
    "loan_amount": round(loan_amount, 2),
    "property_value": round(property_value, 2),
    "ltv_ratio": round(ltv_ratio, 2),
    "cltv_ratio": round(cltv, 2),
    "pmi_required": monthly_pmi > 0,
    "monthly_payment_breakdown": {
        "principal_and_interest": round(monthly_pi, 2),
        "taxes": round(monthly_taxes, 2),
        "insurance": round(monthly_insurance, 2),
        "hoa": round(monthly_hoa, 2),
        "pmi": round(monthly_pmi, 2),
        "total_housing_payment": round(total_housing_payment, 2)
    },
    "qualifying_monthly_income": round(qualifying_income, 2),
    "existing_monthly_obligations": round(monthly_obligations, 2),
    "front_end_dti": round(front_end_dti, 2),
    "back_end_dti": round(back_end_dti, 2),
    "housing_expense_ratio": round(housing_expense_ratio, 2),
    "ratio_flags": []
}

# Flag ratio concerns
if back_end_dti > 43:
    ratios["ratio_flags"].append(f"Back-end DTI {back_end_dti:.1f}% exceeds conventional limit of 43%")
if back_end_dti > 50:
    ratios["ratio_flags"].append(f"Back-end DTI {back_end_dti:.1f}% exceeds FHA limit of 50% — disqualifying for all standard products")
if front_end_dti > 31:
    ratios["ratio_flags"].append(f"Front-end DTI {front_end_dti:.1f}% exceeds housing expense guideline of 31%")
if ltv_ratio > 95:
    ratios["ratio_flags"].append(f"LTV {ltv_ratio:.1f}% exceeds maximum for most loan products")
if ltv_ratio > 80:
    ratios["ratio_flags"].append(f"LTV {ltv_ratio:.1f}% requires PMI (monthly: \${monthly_pmi:.2f})")

with open("$OUTPUT_DIR/financial-ratios.json", "w") as f:
    json.dump(ratios, f, indent=2)

print(f"Financial ratios calculated for {ratios['loan_id']}")
print(f"  LTV:           {ltv_ratio:.1f}%")
print(f"  Front-end DTI: {front_end_dti:.1f}%")
print(f"  Back-end DTI:  {back_end_dti:.1f}%")
print(f"  PMI Required:  {ratios['pmi_required']}")
if ratios["ratio_flags"]:
    print(f"  Flags ({len(ratios['ratio_flags'])}):")
    for flag in ratios["ratio_flags"]:
        print(f"    - {flag}")
PYEOF
