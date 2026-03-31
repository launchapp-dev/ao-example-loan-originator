# ADVERSE ACTION NOTICE / LOAN DENIAL

**{{LENDER_NAME}}**
{{LENDER_ADDRESS}}
NMLS ID: {{LENDER_NMLS}}

---

**Date:** {{DECISION_DATE}}
**Loan ID:** {{LOAN_ID}}
**Action Taken Date:** {{DECISION_DATE}}

**To:** {{BORROWER_FULL_NAME}}
{{BORROWER_ADDRESS}}

---

## Notice of Credit Denial

Dear {{BORROWER_FIRST_NAME}},

We regret to inform you that your application for credit has been **DENIED**.

**Application Type:** {{LOAN_TYPE}}
**Requested Amount:** ${{LOAN_AMOUNT_FORMATTED}}
**Property Address:** {{PROPERTY_ADDRESS}}

---

## Reasons for Denial

Your application was denied for the following reasons:

{{DENIAL_REASONS_LIST}}

---

## Your Rights Under the Equal Credit Opportunity Act (ECOA)

The Equal Credit Opportunity Act prohibits creditors from discriminating against credit applicants
on the basis of race, color, religion, national origin, sex, marital status, age (provided the
applicant has the capacity to enter into a binding contract), because all or part of the applicant's
income derives from any public assistance program, or because the applicant has in good faith
exercised any right under the Consumer Credit Protection Act.

The federal agency that administers compliance with this law concerning this creditor is:

**Consumer Financial Protection Bureau (CFPB)**
1700 G Street NW
Washington, DC 20552
www.consumerfinance.gov
1-855-411-2372

---

## Your Right to a Free Credit Report

{{#if CREDIT_BUREAU_INVOLVED}}
Our credit decision was based in whole or in part on information obtained from a consumer reporting
agency. You have the right to obtain a free copy of your credit report from the consumer reporting
agency within 60 days of receiving this notice.

The consumer reporting agency that provided information used in our decision is:

**{{CREDIT_BUREAU_NAME}}**
{{CREDIT_BUREAU_ADDRESS}}
{{CREDIT_BUREAU_PHONE}}
{{CREDIT_BUREAU_WEBSITE}}

The consumer reporting agency did not make the credit decision and is unable to explain why
the decision was made.
{{/if}}

You have the right to dispute the accuracy or completeness of any information in your credit report.

---

## Fair Housing Notice

We are committed to making our services available to all eligible customers. We do not discriminate
on the basis of race, color, national origin, religion, sex, disability, or familial status.

---

## HMDA Disclosure

If your application was for a home purchase loan, home improvement loan, or refinancing, the
following information was collected for government monitoring purposes in accordance with the
Home Mortgage Disclosure Act (HMDA). You are not required to furnish this information.

---

If you have questions about this decision or believe you have been discriminated against, please contact:

{{LOAN_OFFICER_NAME}}
{{LOAN_OFFICER_TITLE}}
{{LENDER_NAME}}
{{LENDER_PHONE}}
{{LENDER_EMAIL}}

Sincerely,

**{{UNDERWRITER_NAME}}**
Underwriting Department
{{LENDER_NAME}}

---
*This is an adverse action notice issued pursuant to the Equal Credit Opportunity Act (15 U.S.C. § 1691) and the Fair Credit Reporting Act (15 U.S.C. § 1681m).*
