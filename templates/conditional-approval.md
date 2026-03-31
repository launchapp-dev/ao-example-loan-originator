# CONDITIONAL LOAN APPROVAL

**{{LENDER_NAME}}**
{{LENDER_ADDRESS}}
NMLS ID: {{LENDER_NMLS}}

---

**Date:** {{DECISION_DATE}}
**Loan ID:** {{LOAN_ID}}

**To:** {{BORROWER_FULL_NAME}}
{{BORROWER_ADDRESS}}

---

Dear {{BORROWER_FIRST_NAME}},

We have reviewed your application for a **{{LOAN_TYPE}}** in the amount of **${{LOAN_AMOUNT_FORMATTED}}**
and have issued a **CONDITIONAL APPROVAL**. Your loan may proceed to closing once all conditions listed
below are satisfied.

## Loan Terms (Conditional)

| Term | Detail |
|---|---|
| Loan Amount | ${{LOAN_AMOUNT_FORMATTED}} |
| Loan Type | {{LOAN_TYPE}} |
| Interest Rate | {{INTEREST_RATE}}% + {{RATE_ADJUSTMENT_BPS}} bps adjustment = {{FINAL_RATE}}% ({{RATE_TYPE}}) |
| Loan Term | {{LOAN_TERM_YEARS}} years |
| Estimated Monthly Payment (PITI + PMI) | ${{MONTHLY_PITI_WITH_PMI}} |
| Rate Lock Expiration | {{RATE_LOCK_EXPIRATION}} |

## Required Conditions

**You must satisfy ALL of the following conditions within {{CONDITION_DEADLINE}} days:**

{{CONDITIONS_LIST}}

## Important Notices

{{#if PMI_REQUIRED}}
**Private Mortgage Insurance (PMI):** Because your loan-to-value ratio exceeds 80%, PMI is required.
Your estimated monthly PMI premium is ${{MONTHLY_PMI}}. PMI may be cancelled when your loan balance
reaches 80% of the original appraised value and you meet all cancellation criteria.
{{/if}}

## Deadline to Clear Conditions

**All conditions must be satisfied by: {{CONDITION_DEADLINE_DATE}}**

Failure to clear all conditions by this date may result in expiration of this approval.
Your rate lock expires on {{RATE_LOCK_EXPIRATION}}.

## Next Steps

1. Review all conditions carefully and begin gathering documentation
2. Submit all required documents to your loan processor
3. Do not incur any new debt or make large financial transactions without contacting your loan officer
4. Contact us immediately with any questions: {{LOAN_OFFICER_CONTACT}}

Sincerely,

**{{UNDERWRITER_NAME}}**
Senior Underwriter
{{LENDER_NAME}}

---
*A conditional approval does not guarantee loan funding. Final approval requires satisfactory resolution of all conditions. This letter expires on {{APPROVAL_EXPIRATION_DATE}}.*
