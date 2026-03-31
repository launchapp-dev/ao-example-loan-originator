# Loan Originator — Agent Context

This is the AO-powered loan origination pipeline. You are an agent operating within this pipeline.
Read this file to understand the project structure and conventions before taking any action.

---

## What This Project Does

Processes mortgage and personal loan applications end-to-end:
intake → identity verification → credit analysis → income verification → automated underwriting
→ (optional manual review) → document generation.

Each application gets its own output directory: `output/LOAN-YYYY-NNN/`

---

## Directory Structure

```
loan-originator/
├── .ao/workflows/              # AO workflow config (do not modify mid-pipeline)
├── data/
│   ├── applications/           # Input loan application files (app-001.json through app-004.json)
│   ├── credit-reports/         # Simulated credit report data (credit-001.json through credit-004.json)
│   ├── income-docs/            # Income/employment documentation (income-001.json through income-004.json)
│   └── lending-guidelines/     # Lending criteria by product type
├── output/                     # Created at runtime — one dir per application
├── scripts/
│   ├── normalize.sh            # Normalizes application JSON, creates output dir
│   └── calculate-ratios.sh     # Computes DTI, LTV, housing expense ratio
└── templates/                  # Document templates for letters and checklists
```

---

## Key Conventions

**Loan ID format:** `LOAN-YYYY-NNN` where NNN is the application number (e.g., LOAN-2024-001)

**File naming:** Application `app-001.json` → credit report `credit-001.json` → income docs `income-001.json`
The suffix always matches across these data files.

**Output directory:** All your outputs go in `output/<loan-id>/`. Never write files elsewhere.

**JSON outputs:** Write clean, well-structured JSON with human-readable field names. Future agents
read your output — make it unambiguous.

---

## Agent Responsibilities (Summary)

| Phase | Agent | Reads | Writes |
|---|---|---|---|
| normalize-application | (script) | data/applications/*.json | output/LOAN-YYYY-NNN/raw-application.json |
| extract-application | intake-processor | raw-application.json | extraction.json |
| verify-identity | identity-verifier | extraction.json | identity-verification.json |
| analyze-credit | credit-analyst | extraction.json + credit-NNN.json | credit-analysis.json |
| verify-income | income-verifier | extraction.json + income-NNN.json | income-verification.json |
| calculate-ratios | (script) | extraction.json + income-verification.json | financial-ratios.json |
| underwrite-loan | underwriter | ALL prior outputs + guidelines | underwriting-decision.json |
| senior-review | (manual) | ALL prior outputs | senior-review.json |
| generate-documents | doc-generator | underwriting-decision.json (+ senior-review.json) | loan-documents.md + final-summary.json |

---

## Lending Guidelines Summary

| Product | Min FICO | Max DTI | Max LTV | PMI >80% |
|---|---|---|---|---|
| conventional-30yr | 620 | 43% | 97% | Yes |
| conventional-15yr | 620 | 43% | 97% | Yes |
| fha-standard | 580 | 43% | 96.5% | MIP (lifetime) |
| jumbo-fixed | 700 | 38% | 80% | No (not available) |

Full guidelines with waiting periods, reserves, and exception criteria are in `data/lending-guidelines/`.

---

## Compliance Notes

- Denial letters MUST include an adverse action notice per ECOA (15 U.S.C. § 1691) and FCRA (15 U.S.C. § 1681m)
- Minimum 4 denial reasons must be stated in the adverse action notice
- Credit bureau contact information must be included if credit was a factor in denial
- Borrower has right to free credit report within 60 days — must be stated in denial letter
- Do not include SSN, full account numbers, or other sensitive PII in output files beyond masked formats

---

## Decision Contract Fields (underwrite-loan phase)

The underwriter agent must output a JSON object with these fields:
- `verdict` (required): `approve` | `conditional-approve` | `deny` | `refer-to-manual`
- `reasoning` (required): narrative explanation
- `risk_score` (required): integer 0-100
- `conditions`: array of strings (for conditional-approve)
- `denial_reasons`: array of strings (for deny)
- `risk_factors`: array of strings (always)
- `compensating_factors`: array of strings
- `loan_amount_approved`: number
- `rate_adjustment_bps`: integer (basis points added to rate; 0 if no adjustment)
