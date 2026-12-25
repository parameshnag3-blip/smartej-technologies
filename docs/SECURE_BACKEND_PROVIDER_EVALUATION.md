# Secure Backend Provider Evaluation

**Status:** Architecture evaluation only — no provider has been connected and no customer data should be entered.

**Prepared:** 2026-12-21  
**Scope:** SMARTEJ TECHNOLOGIES website administration, enquiry management, product catalogue, support/content workflows, and future Business Suite services.

## Executive recommendation

Use **Supabase (PostgreSQL, Auth, Storage) as the leading candidate for a future development proof-of-concept**, subject to Founder approval and security review. Keep **Firebase as a credible alternative**, especially if the product roadmap becomes strongly mobile/realtime-first.

This is a provisional architecture assessment, not a production approval or a claim of legal compliance. Do not create a project, add a payment method, or enter real personal/customer data until the Founder explicitly approves the cost and the security acceptance checks pass.

## Provider comparison

| Area | Supabase | Firebase |
|---|---|---|
| Data model | Managed PostgreSQL; relational tables, constraints, joins and SQL suit enquiries, products, roles, tickets, audit events and business records. | Cloud Firestore is a document database; flexible for app-centric data, but relational reporting and cross-record consistency need deliberate modelling. |
| India region | Specific AWS region Mumbai: `ap-south-1`. Supabase says the selected region hosts primary Postgres, Auth and Storage. | Firestore offers Mumbai `asia-south1` and Delhi `asia-south2`; choose the database location at creation. |
| Free database quota | 500 MB per project. Free plan also lists 50,000 monthly active Auth users, 5 GB egress and 1 GB file storage. | 1 GiB stored data, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day and 10 GiB outbound transfer/month. |
| Free access/auth | Supabase Auth; basic MFA is available on the Free plan. Phone-based advanced MFA is not included. | Firebase Authentication supports most email/social options on Spark; phone authentication is billed per SMS. |
| Inactivity / quota | Free projects may pause after low database activity over a 7-day period. | Spark quota exhaustion can shut off the affected product for the remainder of the calendar month. |
| Backups | No automatic daily database backups on Free; manual CLI export is possible. Pro includes daily backups retained for 7 days. | Scheduled Firestore backups and restore require Blaze billing; backup storage and restore operations are billable. |
| Server-side functions | Supabase Edge Functions have plan quotas; verify exact limits and regional execution before use. | Cloud Functions require Blaze; Blaze links a Google Cloud Billing account and payment method. |
| Paid baseline | Pro currently starts at $25/month; additional compute, storage, egress and add-ons may increase cost. | Blaze is pay-as-you-go after no-cost quotas; actual cost depends on reads, writes, storage, transfer and other Google Cloud services. |
| Operational fit | Strong fit for structured admin workflows, relational data, record-level access and audit reporting. | Strong fit for Android/mobile SDKs, realtime features and flexible document data. |

## Why Supabase is the current front-runner

1. SMARTEJ's planned admin data is naturally relational: users and roles, enquiries, products, support tickets, content revisions and audit events.
2. PostgreSQL provides transactions, foreign keys, unique constraints and SQL reporting for consistent business records.
3. Database-side Row Level Security (RLS) can enforce row-level access independently of the user interface.
4. A specific Mumbai region is available for the primary database, Auth and Storage.
5. A limited development proof-of-concept can be researched around the Free plan without approving paid usage.

## Important Supabase Free-plan limitations

- Free projects may pause when they receive too little database activity over a 7-day period.
- Automatic daily database backups are not included. Manual exports through the Supabase CLI are possible, but an export/restore drill must be proven.
- The Free plan is for experimentation and is not an acceptable sole production service for real customer records where dependable availability and managed backups are required.
- Region choice cannot simply be changed later; moving requires creating a new project and migrating data.
- Pro currently starts at $25/month and includes daily backups retained for 7 days; additional compute, storage, egress or add-ons may increase cost.

## Important Firebase Spark / Blaze limitations

- Spark is a no-cost plan and most Firebase features can be started without payment information.
- Firestore's free quota currently includes 1 GiB stored data, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day and 10 GiB/month outbound transfer.
- If a Spark quota is exceeded, the affected product can be shut off for the rest of the calendar month.
- Cloud Functions, scheduled Firestore backups, restore operations and some other services require billing to be enabled.
- Moving to Blaze links a Google Cloud Billing account and requires a payment method. Usage beyond included quotas can incur charges.
- Phone authentication is billed per SMS. Do not design the initial admin login around SMS OTP under the current ₹0 budget.

## Why Firebase remains a credible alternative

Firebase has a mature Android/mobile SDK ecosystem and realtime document updates. Firestore supports Mumbai and Delhi region options, and Spark allows a limited no-cost prototype without payment details. It becomes more attractive if the product roadmap becomes mobile/realtime-first and a safe budget for server-side functions and managed backups is later approved.

For the current relational admin workflow, Firestore would require more deliberate modelling for relationships, assignment, status history and reporting. Security Rules must be tested for every collection, query and write path.

## Proposed first architecture (not yet deployed)

- **Frontend:** Existing GitHub Pages website remains public and contains no secrets.
- **Admin authentication:** Managed authentication; invitation-only admin access; privileged accounts require MFA where supported.
- **Database candidate:** Supabase PostgreSQL in Mumbai (`ap-south-1`), only if a development proof-of-concept is later approved.
- **Authorization:** Database/server-enforced roles and least-privilege grants; RLS on every exposed table. Founder/Super Admin, Operations Admin, Product Manager, Content Manager, Support Agent and Read-only Analyst roles.
- **Sensitive actions:** Trusted server-side functions/API only; never place service-role/secret keys in browser JavaScript or the public GitHub repository.
- **Audit:** Append-only server-side audit events for sign-in/security events and privileged actions; restrict who can read them.
- **Backups:** Manual encrypted exports and a tested restore path for any development-only Free-tier experiment; paid automatic backup plan only after cost approval and before production.
- **Environments:** Separate development/staging and production projects; migrations committed to Git; no real personal data in development.
- **Initial production scope:** Admin sign-in, enquiry management and product catalogue only. Add support/content modules after the security foundation is proven.

## India data-location and compliance caution

Selecting Mumbai is a data-location control, **not proof of compliance** with India's Digital Personal Data Protection Act or any other legal requirement. Provider documentation describes some processing categories, transfers, subprocessors and backups that may need separate review. Firebase resource locations are also configured per product/resource rather than through one global project setting.

Before real customer data is collected, document data flows, subprocessors, retention/deletion, user notices/consent where required, breach handling, access logging, backup location and applicable legal obligations. Obtain qualified legal/security review for the actual use case.

## Proof-of-concept acceptance checklist — not yet authorized

- [ ] Founder approves provider, scope and any costs.
- [ ] Confirm exact Mumbai region for database, Auth, Storage and any functions used.
- [ ] Confirm current terms, DPA, subprocessors, data transfers and retention settings.
- [ ] Create development/test only; production remains uncreated.
- [ ] Implement privileged-account MFA and safe account recovery.
- [ ] Enable RLS on every exposed table; explicitly revoke unnecessary grants.
- [ ] Test allow/deny cases for anonymous users, each admin role, cross-team access and privilege escalation.
- [ ] Keep all secret/service-role keys server-side in managed secrets.
- [ ] Add rate limits, input validation, CSRF/XSS protections and secure session handling.
- [ ] Log privileged actions without logging passwords, tokens or unnecessary personal data.
- [ ] Configure encrypted backups/export and demonstrate a successful restore.
- [ ] Review monthly cost alerts and spending controls before any paid activation.
- [ ] Complete independent security review before production/customer data.

## Official references

- Supabase pricing: https://supabase.com/pricing
- Supabase free-project pausing: https://supabase.com/docs/guides/platform/free-project-pausing
- Supabase regions: https://supabase.com/docs/guides/platform/regions
- Supabase backups: https://supabase.com/docs/guides/platform/backups
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Firebase pricing plans: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Firestore quotas: https://firebase.google.com/docs/firestore/quotas
- Firestore locations: https://firebase.google.com/docs/firestore/locations
- Firestore backups: https://firebase.google.com/docs/firestore/backups
- Firebase Authentication: https://firebase.google.com/docs/auth/

## Phase 2 research result

Supabase remains the provisional front-runner for a relational admin system. Firebase remains a credible alternative. Neither is approved for provisioning. No account, payment method, project, credentials or paid service has been created.

**Decision gate:** This document recommends a candidate for a controlled development proof-of-concept only. No backend is live, no admin login exists, and no production-readiness claim is made.
