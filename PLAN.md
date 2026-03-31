# Loan Originator — Example Plan

## Overview

End-to-end loan origination pipeline that processes mortgage and personal loan applications through identity verification, credit analysis, income/employment verification, collateral assessment, automated underwriting with risk scoring, senior review for edge cases, and document generation (approval/denial letters, closing packages).

This example showcases AO's strength in multi-agent decision pipelines with complex routing, decision contracts (approve/conditional-approve/deny/refer), manual approval gates, command phases for scoring calculations, and sequential-thinking MCP for nuanced risk assessment — making it a flagship example for the banking/lending vertical.

---

## Agents

| Agent ID | Model | Role |
|---|---|---|
| `intake-processor` | `claude-haiku-4-5` | Fast intake — extracts structured application data from loan documents (borrower info, loan amount, property details, stated income) |
| `identity-verifier` | `claude-haiku-4-5` | Verifies borrower identity — cross-references ID documents, checks for inconsistencies, validates SSN format and address history |
| `credit-analyst` | `claude-sonnet-4-6` | Pulls and analyzes credit data — evaluates credit score, payment history, outstanding debts, credit utilization, derogatory marks |
| `income-verifier` | `claude-sonnet-4-6` | Verifies income and employment — analyzes pay stubs, tax returns, employer verification, calculates stable monthly income |
| `underwriter` | `claude-opus-4-6` | Automated underwriting — synthesizes all verification results, applies lending criteria, scores risk, renders loan decision (highest-capability model for complex multi-factor judgment) |
| `doc-generator` | `claude-sonnet-4-6` | Generates loan documents — approval letters, denial explanations with adverse action notices, conditional approval terms, closing document packages |

### Model Rationale
- **Haiku** for intake and identity verification: high-volume structured extraction tasks that benefit from speed and low cost
- **Sonnet** for credit analysis, income verification, and document generation: analytical and writing tasks requiring solid reasoning
- **Opus** for underwriting: highest-stakes decision requiring synthesis of multiple data sources and nuanced risk judgment, uses sequential-thinking MCP

---

## Phase Pipeline

| # | Phase ID | Mode | Agent | Purpose |
|---|---|---|---|---|
| 1 | `normalize-application` | command | — | Run normalization script to standardize application files into canonical JSON format |
| 2 | `extract-application` | agent | `intake-processor` | Extract structured loan application data: borrower demographics, requested loan amount/term/type, property details, stated financials |
| 3 | `verify-identity` | agent | `identity-verifier` | Verify borrower identity against ID documents — check name/DOB/SSN consistency, address history, watchlist screening |
| 4 | `analyze-credit` | agent | `credit-analyst` | Analyze credit profile — score interpretation, debt load, payment history patterns, credit age, recent inquiries |
| 5 | `verify-income` | agent | `income-verifier` | Verify income/employment — validate pay stubs against tax returns, calculate DTI ratio, assess income stability |
| 6 | `calculate-ratios` | command | — | Run financial ratio calculations: debt-to-income (DTI), loan-to-value (LTV), housing expense ratio |
| 7 | `underwrite-loan` | agent | `underwriter` | Automated underwriting — synthesize all findings, apply lending guidelines, score risk, render verdict |
| 8 | `senior-review` | manual | — | Manual approval gate — senior underwriter reviews high-risk, high-value, or edge-case loans |
| 9 | `generate-documents` | agent | `doc-generator` | Generate loan decision documents: approval letter, denial with adverse action notice, or conditional approval with stipulations |

### Decision Contracts

**`underwrite-loan` phase** — decision contract:
- `verdict`: `approve` | `conditional-approve` | `deny` | `refer-to-manual`
- `reasoning`: detailed explanation of underwriting decision with risk factors
- `risk_score`: numeric 0-100 (0 = lowest risk, 100 = highest risk)
- `conditions`: array of stipulations (for conditional-approve)
- Routing:
  - `approve` → advance to `generate-documents`
  - `conditional-approve` → advance to `generate-documents` (with conditions listed)
  - `deny` → advance to `generate-documents` (denial letter with adverse action reasons)
  - `refer-to-manual` → advance to `senior-review`
  - `rework` → back to `verify-income` for additional documentation (max 2 rework attempts)

**`senior-review` phase** — decision contract:
- `verdict`: `approve` | `conditional-approve` | `deny` | `rework`
- `reasoning`: senior underwriter's rationale
- Routing:
  - `approve` → advance to `generate-documents`
  - `conditional-approve` → advance to `generate-documents`
  - `deny` → advance to `generate-documents`
  - `rework` → back to `analyze-credit` for deeper review (max 2 rework attempts)

---

## Workflows

### 1. `originate-loan` (default workflow)
Full loan origination pipeline — all 9 phases in sequence with decision routing.

**Post-success:** merge via squash, create PR, auto-merge, cleanup worktree.

### 2. `quick-prequalification` (expedited)
For pre-qualification assessments — lighter verification:
1. `normalize-application`
2. `extract-application`
3. `analyze-credit`
4. `calculate-ratios`
5. `underwrite-loan` (pre-qual mode — advisory only)
6. `generate-documents` (pre-qualification letter)

### 3. `resubmit-application`
For applications resubmitted with additional documentation:
1. `verify-income` (re-verify with new docs)
2. `calculate-ratios`
3. `underwrite-loan`
4. `senior-review`
5. `generate-documents`

---

## MCP Servers

| Server | Purpose |
|---|---|
| `filesystem` | Read application files, write output documents, access policy/template files |
| `sequential-thinking` | Complex risk assessment reasoning during underwriting — structured multi-step analysis of competing risk factors |

---

## Directory Structure

```
loan-originator/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   └── mcp-servers.yaml
├── data/
│   ├── applications/           # Input: loan application JSON files
│   │   ├── app-001.json        # Straightforward approval (good credit, low DTI)
│   │   ├── app-002.json        # Conditional approval (high LTV, needs PMI)
│   │   ├── app-003.json        # Denial (poor credit, high DTI)
│   │   └── app-004.json        # Edge case (self-employed, complex income)
│   ├── credit-reports/         # Simulated credit report data
│   │   ├── credit-001.json
│   │   ├── credit-002.json
│   │   ├── credit-003.json
│   │   └── credit-004.json
│   ├── income-docs/            # Pay stubs, tax returns, employment letters
│   │   ├── income-001.json
│   │   ├── income-002.json
│   │   ├── income-003.json
│   │   └── income-004.json
│   └── lending-guidelines/     # Lending criteria by loan type
│       ├── conventional-30yr.json
│       ├── conventional-15yr.json
│       ├── fha-standard.json
│       └── jumbo-fixed.json
├── output/                     # Created at runtime — one subdirectory per application
│   └── LOAN-YYYY-NNN/
│       ├── raw-application.json        (normalize phase)
│       ├── normalize-status.json       (normalize phase)
│       ├── extraction.json             (intake-processor)
│       ├── identity-verification.json  (identity-verifier)
│       ├── credit-analysis.json        (credit-analyst)
│       ├── income-verification.json    (income-verifier)
│       ├── financial-ratios.json       (calculate-ratios script)
│       ├── underwriting-decision.json  (underwriter)
│       ├── senior-review.json          (manual gate, if applicable)
│       ├── loan-documents.md           (doc-generator)
│       └── final-summary.json          (doc-generator)
├── scripts/
│   ├── normalize.sh            # Application normalization script
│   └── calculate-ratios.sh     # DTI, LTV, housing expense ratio calculator
├── templates/
│   ├── approval-letter.md
│   ├── conditional-approval.md
│   ├── denial-letter.md        # Includes adverse action notice (ECOA compliance)
│   ├── prequalification-letter.md
│   └── closing-checklist.md
├── CLAUDE.md                   # Agent context for this project
└── README.md                   # Overview, setup, how to run
```

---

## Sample Data Design

### Application Scenarios

| App ID | Scenario | Expected Outcome |
|---|---|---|
| `app-001` | Strong borrower — 780 credit score, 28% DTI, 75% LTV, W-2 employed 5+ years | **Approve** — clean pass through automated underwriting |
| `app-002` | Moderate borrower — 710 credit, 38% DTI, 92% LTV, first-time buyer | **Conditional approve** — requires PMI, rate adjustment |
| `app-003` | Weak borrower — 580 credit, 52% DTI, 95% LTV, recent late payments | **Deny** — fails DTI threshold, credit score below minimum |
| `app-004` | Complex borrower — 740 credit, self-employed 2 years, variable income, investment property | **Refer to manual** — needs senior underwriter judgment on income stability |

### Lending Guidelines

| Loan Type | Min Credit | Max DTI | Max LTV | Notes |
|---|---|---|---|---|
| Conventional 30-year | 620 | 43% | 95% | PMI required >80% LTV |
| Conventional 15-year | 620 | 43% | 95% | Lower rates, higher payments |
| FHA Standard | 580 | 50% | 96.5% | Government-backed, more lenient |
| Jumbo Fixed | 700 | 38% | 80% | High-value loans, stricter criteria |

---

## Key AO Features Demonstrated

1. **Decision contracts** — 4-way underwriting verdict (approve/conditional-approve/deny/refer-to-manual) with structured output
2. **Multi-agent pipeline** — 6 specialized agents with distinct roles and model assignments
3. **Manual approval gate** — senior underwriter review for referred/edge-case loans
4. **Command phases** — shell scripts for application normalization and financial ratio calculation
5. **Rework loops** — underwriter can send back to income verification; senior reviewer can send back to credit analysis
6. **Multiple workflows** — full origination, quick pre-qualification, and resubmission paths
7. **Sequential-thinking MCP** — structured multi-step reasoning for complex underwriting decisions
8. **Output file chain** — each agent reads from prior agents' outputs, building up the loan package incrementally

---

## Loan ID Format

`LOAN-YYYY-NNN` (e.g., LOAN-2024-001)

Each loan application gets its own output directory. The pipeline creates this directory during the normalize phase and all subsequent agents write their outputs there.
