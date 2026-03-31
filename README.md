# Loan Origination Pipeline

End-to-end loan origination — receive application, verify identity, pull credit analysis, verify
income/employment, automated underwriting with 4-way decision routing, manual senior review for
edge cases, and full document generation (approval letters, adverse action notices, closing packages).

---

## Workflow Diagram

```
                         LOAN ORIGINATION PIPELINE
                         ═════════════════════════

  Application File
       │
       ▼
┌─────────────────┐
│ normalize-      │  [command]  Normalize JSON; create LOAN-YYYY-NNN output dir
│ application     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ extract-        │  [intake-processor / haiku]
│ application     │  Extract structured borrower/loan/property data
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ verify-identity │  [identity-verifier / haiku]
│                 │  Identity checks, watchlist screening, fraud indicators
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ analyze-credit  │  [credit-analyst / sonnet]
│                 │  Credit score, payment history, debt burden analysis
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ verify-income   │◄────────────────────────────────────────────────┐
│                 │  [income-verifier / sonnet]                     │ rework
│                 │  Income/employment verification, qualifying     │ (max 2x)
│                 │  monthly income calculation                     │
└────────┬────────┘                                                  │
         │                                                           │
         ▼                                                           │
┌─────────────────┐                                                  │
│ calculate-      │  [command]  DTI, LTV, housing expense ratios    │
│ ratios          │                                                  │
└────────┬────────┘                                                  │
         │                                                           │
         ▼                                                           │
┌─────────────────┐                                                  │
│ underwrite-     │  [underwriter / opus + sequential-thinking]     │
│ loan            │  Synthesize all findings → 4-way decision ──────┘
└────────┬────────┘
         │
    ┌────┴─────────────────────────────────────┐
    │     Decision Routing                     │
    ├──────────────────────────────────────────┤
    │ approve           → generate-documents   │
    │ conditional-      → generate-documents   │
    │   approve                                │
    │ deny              → generate-documents   │
    │ refer-to-manual   → senior-review ───────┤
    └──────────────────────────────────────────┘
                                               │
         ┌─────────────────────────────────────┘
         │
         ▼
┌─────────────────┐
│ senior-review   │  [MANUAL GATE]  Senior underwriter reviews edge cases
│                 │  approve / conditional-approve / deny / rework
└────────┬────────┘
         │
    rework ──────► analyze-credit (max 2x)
         │
         ▼
┌─────────────────┐
│ generate-       │  [doc-generator / sonnet]
│ documents       │  Approval letter / Denial + adverse action / Closing package
└─────────────────┘
```

---

## Quick Start

```bash
cd examples/loan-originator
ao daemon start

# Run the full origination pipeline on a sample application
ao queue enqueue \
  --title "loan-originator" \
  --description "Process loan application app-001.json (strong borrower, expected approval)" \
  --workflow-ref originate-loan

# Pre-qualification (faster, no income verification)
ao queue enqueue \
  --title "loan-originator" \
  --description "Pre-qualify app-002.json" \
  --workflow-ref quick-prequalification

# Resubmit an application with additional documentation
ao queue enqueue \
  --title "loan-originator" \
  --description "Resubmit app-004.json with updated income documentation" \
  --workflow-ref resubmit-application
```

---

## Agents

| Agent | Model | Role |
|---|---|---|
| `intake-processor` | `claude-haiku-4-5` | Extracts structured application data from loan documents |
| `identity-verifier` | `claude-haiku-4-5` | Verifies borrower identity; fraud/watchlist screening |
| `credit-analyst` | `claude-sonnet-4-6` | Analyzes credit report — score, payment history, derogatory marks |
| `income-verifier` | `claude-sonnet-4-6` | Verifies income/employment; calculates qualifying monthly income |
| `underwriter` | `claude-opus-4-6` | Automated underwriting — synthesizes all findings, renders decision |
| `doc-generator` | `claude-sonnet-4-6` | Generates approval/denial/conditional letters and closing packages |

---

## Workflows

| Workflow | Description |
|---|---|
| `originate-loan` | Full 9-phase pipeline with all verifications and decision routing |
| `quick-prequalification` | 6-phase expedited path — credit check only, no income verification |
| `resubmit-application` | For resubmissions with new documentation — starts at income re-verification |

---

## Sample Applications

| Application | Scenario | Expected Outcome |
|---|---|---|
| `app-001.json` | Strong borrower — 782 credit, 28% DTI, 77% LTV, W-2 employed | **Approve** |
| `app-002.json` | Moderate borrower — 712 credit, 38% DTI, 95% LTV, first-time buyer | **Conditional Approve** (PMI required) |
| `app-003.json` | Weak borrower — 578 credit, 52% DTI, 95% LTV, recent lates | **Deny** (fails credit threshold + DTI) |
| `app-004.json` | Complex borrower — 748 credit, self-employed 2 years, jumbo, investment property | **Refer to Manual** |

---

## AO Features Demonstrated

1. **Decision contracts** — 4-way underwriting verdict (`approve` / `conditional-approve` / `deny` / `refer-to-manual`) with structured required fields
2. **Multi-agent pipeline** — 6 specialized agents with distinct roles, different models matched to task complexity
3. **Manual approval gate** — `senior-review` phase blocks for human judgment on edge-case loans
4. **Command phases** — shell scripts for application normalization and financial ratio calculation
5. **Rework loops** — underwriter routes back to income verification; senior reviewer routes back to credit analysis
6. **Multiple workflows** — full origination, quick pre-qual, and resubmission paths from a single config
7. **Sequential-thinking MCP** — structured multi-step reasoning for the underwriter's complex risk synthesis
8. **Output file chain** — each agent writes structured JSON; downstream agents read from prior outputs

---

## Requirements

### MCP Servers
- `@modelcontextprotocol/server-filesystem` — reads application data, writes output documents
- `@modelcontextprotocol/server-sequential-thinking` — structured reasoning for the underwriter

### Environment
- Node.js 18+ (for MCP servers via npx)
- Python 3.8+ (for normalize.sh and calculate-ratios.sh scripts)
- `ao` CLI installed and daemon running

### API Keys
- Anthropic API key (set as `ANTHROPIC_API_KEY`)

### No external API calls
This example uses simulated data files — no real credit bureau, identity verification, or
income verification APIs are called. The agents reason over the structured JSON data files
in `data/`.

---

## Output Structure

Each processed application creates a directory:

```
output/LOAN-YYYY-NNN/
├── raw-application.json        # Normalized application (normalize-application phase)
├── normalize-status.json       # Normalization metadata
├── extraction.json             # Structured extraction (intake-processor)
├── identity-verification.json  # Identity check results (identity-verifier)
├── credit-analysis.json        # Credit analysis (credit-analyst)
├── income-verification.json    # Income verification (income-verifier)
├── financial-ratios.json       # DTI, LTV, ratios (calculate-ratios script)
├── underwriting-decision.json  # Underwriting verdict (underwriter)
├── senior-review.json          # Manual review decision (if referred)
├── loan-documents.md           # Generated letter/documents (doc-generator)
└── final-summary.json          # Final pipeline summary (doc-generator)
```
