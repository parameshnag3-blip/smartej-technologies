# Admin Backend — Free-Tier Technical Research

**Project:** SMARTEJ TECHNOLOGIES  
**Research date:** 22 December 2026  
**Status:** Research only; no provider selected or account created.  
**Budget rule:** ₹0. No payment method, paid plan, cloud project, production database or deployment is authorized.

## 1. Executive recommendation

For the first Enquiry Management vertical slice, **Supabase is the strongest initial technical candidate for a controlled development proof-of-concept**, because its managed PostgreSQL model fits the proposed relational schema, and its Free tier includes database, generated APIs and authentication. This is not approval to create an account or store real data.

Important limitation: Supabase Free projects can pause after one week of inactivity, have no automatic backups, and are limited to 500 MB database / 5 GB egress / 1 GB file storage. It is therefore not an acceptable production commitment for real enquiries or business-critical admin data without a separate reliability, backup, privacy, security and cost approval.

**Current decision:** keep vendor selection pending. Continue with schema/API design and synthetic test cases at ₹0. Do not collect real customer data.

## 2. Provider comparison

| Criterion | Supabase Free | Firebase Spark | Appwrite Cloud Free |
|---|---|---|---|
| Main data model | Managed PostgreSQL relational database | Firestore document database and other Firebase products | Appwrite TablesDB / document-oriented platform services |
| Free database allowance | 500 MB per project | Firestore no-cost quota: 1 GiB stored, 20,000 writes/day, 50,000 reads/day (subject to current product quota rules) | 1 database per project; 500K reads/month and 250K writes/month |
| Authentication | 50,000 monthly active users; basic MFA included | Most Authentication methods no-cost; phone auth is billed/limited separately | 75K monthly active users; phone OTP not included in free |
| Free projects | Up to 2 active projects | Firebase projects are not described as a two-project free quota in the cited pricing-plan summary | 2 projects per free organization |
| Functions/backend | Edge Functions quota exists; verify exact execution/runtime requirements before relying on it | Cloud Functions require Blaze billing; unavailable on Spark | 2 functions per project; 750K executions/month |
| Backups | No automatic backups on Free | Service-specific; do not assume a complete managed backup/restore workflow for every product | Daily backups not included on Free |
| Idle behavior | Projects pause after 1 week inactivity | No equivalent pause rule stated in the cited Spark pricing-plan page | Projects pause after 1 week inactivity |
| Development environments | Free tier does not include branching; use separate project carefully | Separate Firebase projects can isolate environments, but quota/billing boundaries must be checked | Appwrite Cloud Free does not include project environments |
| Upgrade signal | Pro starts at $25/month; extra usage may add cost | Moving to Blaze enables paid usage and requires billing account | Pro starts at $25/month; usage beyond included quotas can add cost |

Quotas and prices are provider-published values and may change. Confirm the current pricing page before any future signup or architecture commitment.

## 3. Findings and risks

### Supabase
- Strengths: PostgreSQL is a good fit for enquiries, assignments, role mappings, audit events and transactional status changes. Free plan includes 500 MB database, 50,000 MAU, 5 GB egress, 1 GB storage and basic MFA.
- Risks: Free projects pause after a week of inactivity; no automatic backups; 500 MB database ceiling; no production SLA implied by the Free plan. Pro currently starts at $25/month.
- Security design: use server-side authorization and carefully tested PostgreSQL Row Level Security policies; never expose service-role keys in browser code. RLS is defense-in-depth, not a substitute for API authorization tests.

### Firebase
- Strengths: Spark can be used without providing payment information for most Firebase features; Authentication, App Check, Crashlytics and Cloud Messaging have no-cost availability. Firestore has daily no-cost quotas.
- Risks: Cloud Functions and other Google Cloud services require Blaze billing, so a conventional trusted backend function layer cannot be assumed on Spark. Exceeding Spark quotas shuts off that product's usage until the next cycle rather than automatically billing, but switching/linking billing can change plan status.
- Fit: attractive for mobile-first Firebase-native apps, but the relational enquiry/assignment/role model and need for server-side business logic make it less straightforward for this first admin module.

### Appwrite
- Strengths: integrated auth, database, storage, functions and sites; Free plan currently lists 75K MAU, 500K database reads/month, 250K writes/month, 2 GB storage, 5 GB bandwidth and 750K function executions.
- Risks: only two functions per project; no daily backups on Free; no separate environments on Free; projects pause after one week inactivity; phone OTP is not included in Free.
- Fit: credible alternative if a document-oriented service and its permission model suit the implementation, but environment isolation and backup gaps need attention.

## 4. Recommended technical shape (vendor-neutral)

1. Public website remains separate from the protected admin application.
2. Admin UI calls a trusted backend/API; never connect the browser using privileged database credentials.
3. Identity provider handles login, recovery and MFA; privileged roles require MFA.
4. Backend validates every field, workflow transition and permission on every request.
5. Database enforces constraints and, where available, row-level/record-scope policies as defense-in-depth.
6. Server creates audit events transactionally with sensitive operations; browser localStorage is not an audit system.
7. Keep development/test/production data isolated; use synthetic records in all current work.
8. Add protected backups, tested restoration, monitoring, retention/deletion and incident response before production.

## 5. Cost and billing safety

- Supabase Pro: currently from $25/month, before any applicable taxes or optional/additional usage.
- Appwrite Pro: currently from $25/month, before taxes or extra usage.
- Firebase Blaze: pay-as-you-go; actual total depends on enabled products and usage. A linked billing account changes the project's billing plan.
- ₹0 does not mean production-grade. Free plans may pause, omit backups, lack environments or shut off at quota.
- Do not add a card, link a billing account, enable paid APIs, select a paid tier or deploy production without explicit Founder approval.
- Before approval, prepare a monthly estimate in INR using expected usage and current exchange/tax treatment; do not rely on headline USD prices alone.

## 6. Decision matrix

| Requirement | Priority | Current status |
|---|---|---|
| Relational records and transactions | High | Supabase strongest fit |
| Server-side authorization and record scope | Critical | Must be implemented/tested whichever provider is selected |
| Privileged MFA | Critical | Supabase basic MFA; Firebase/Appwrite capabilities need exact design validation |
| No payment method / strict ₹0 | Critical | Firebase Spark explicitly supports most free features without payment info; verify provider signup flow before any account creation |
| Backups and restore | Critical for production | Free tiers do not provide sufficient assurance by themselves |
| Separate test and production | High | Free-tier limitations exist across candidates |
| Data export / vendor exit | High | PostgreSQL offers conventional SQL portability; still test full export and attachments |
| India data location and legal review | Critical before real data | Must verify exact region, subprocessors, contractual terms and applicable Indian requirements before selection |

## 7. Recommendation and next step

**Recommendation:** keep Supabase as the leading candidate for a future synthetic-data proof-of-concept, not as a selected production vendor. Do not create the project yet. First obtain Founder approval for the role matrix, workflow and data fields, then verify India region availability, current free-tier billing behavior, secrets handling, RLS policies, API architecture and export/restore procedure.

Next engineering task at ₹0: write a provider-neutral permission matrix and SQL migration draft for Enquiry Management, plus positive and negative authorization test cases. Keep the SQL unexecuted and all fixtures fictional until a provider and environment are explicitly approved.

## 8. Official sources

- Supabase pricing: https://supabase.com/pricing
- Supabase billing and quotas: https://supabase.com/docs/guides/platform/billing-on-supabase
- Supabase Free Postgres FAQ: https://supabase.com/kb/faqs/platform/free-postgres-for-side-projects
- Firebase pricing plans: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Appwrite pricing: https://appwrite.io/pricing
- Appwrite Free plan details: https://appwrite.io/docs/advanced/billing/free
- Appwrite environment limits: https://appwrite.io/docs/advanced/environments/limits

**Disclaimer:** This is a dated desk-research comparison, not a security certification, legal opinion, provider contract review or production architecture approval.