# SMARTEJ TECHNOLOGIES — Phase 2 Technology and Cost Research

**Status:** Desk research completed; no provider selected or provisioned  
**Research date:** 21 December 2026  
**Budget constraint:** ₹0. No payment method, subscription, account, cloud project or external credential is authorized by this research.  
**Scope:** Future Admin Dashboard and Enquiry Management backend.

## 1. Decision question

Which backend approach can support a secure, relational admin workflow while keeping initial experimentation at ₹0 and avoiding accidental billing?

The first backend slice is expected to support managed admin identity, roles, enquiries, assignment, workflow transitions, audit events and database-enforced access control.

## 2. Shortlist

| Requirement | Supabase Free | Firebase Spark |
|---|---|---|
| Data model | PostgreSQL relational database; strong fit for linked enquiries, users, roles, teams, notes and audit history | Cloud Firestore document database; good for app-centric documents, but relationships and reporting require deliberate modelling |
| Published free database allowance | 500 MB per project | 1 GiB stored data |
| Published free request allowance | 5 GB egress; 50,000 monthly active Auth users; other plan limits apply | Firestore: 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day and 10 GiB outbound transfer/month |
| India region | Specific AWS Mumbai region `ap-south-1` | Firestore Mumbai `asia-south1` and Delhi `asia-south2` |
| Access-control model | PostgreSQL grants + Row Level Security (RLS) + Supabase Auth | Firebase Authentication + Firestore Security Rules |
| Inactivity / quota behavior | Free projects may pause after low activity over a 7-day period | Spark service quota exhaustion can shut off the affected product for the rest of the calendar month |
| Backups | No automatic daily database backups on Free; manual CLI export is available. Pro includes daily backups retained for 7 days | Scheduled Firestore backups and restore require Blaze billing; backup storage and restore operations are billable |
| Server-side functions | Supabase Edge Functions have plan quotas; verify exact limits and regional execution before use | Cloud Functions require Blaze; Blaze links a Google Cloud Billing account and payment method |
| Free start | Free plan is available; do not add a paid plan | Spark is available without payment information for most Firebase features |
| Key risk | Free project pausing and lack of automatic backups make it unsuitable as the sole production system | Security Rules and document modelling need careful tests; server-side functions and managed backups introduce billing-account dependency |

Quotas and terms can change. Recheck the provider's live pricing and product pages immediately before any account or architecture decision.

## 3. Cost and billing risk

### Supabase
- Free plan is listed at $0 and currently includes two active free projects, 500 MB database per project, 50,000 monthly active Auth users, 5 GB egress and 1 GB file storage.
- Free projects can be paused when database activity is too low over a 7-day period.
- Free does not include automatic daily database backups; manual database export through the CLI is possible.
- Pro currently starts at $25/month. Additional compute, storage, egress, custom domain or add-ons may increase the bill.
- The Free plan is the only acceptable research/prototype tier under the present ₹0 constraint. Do not upgrade.

### Firebase
- Spark is a no-cost plan and most features can be started without payment information.
- Firestore Standard free quota currently includes 1 GiB stored data, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day and 10 GiB/month outbound transfer.
- When a Spark quota is exceeded, the affected product can be shut off for the remainder of the calendar month rather than automatically billed.
- Cloud Functions, scheduled Firestore backups, restore operations and some other services require billing to be enabled.
- Moving to Blaze links a Google Cloud Billing account and requires a payment method. Usage beyond included no-cost quotas can incur charges.
- Under the current ₹0 rule, do not enable Blaze or link a billing account.

## 4. Security and architecture fit

### Supabase strengths
- PostgreSQL transactions, foreign keys, constraints and relational reporting fit the proposed enquiry workflow.
- RLS can enforce record-level access in the database in addition to application-layer checks.
- Managed Auth and a specific Mumbai region are available.
- The existing logical schema is already relational, so fewer modelling changes are expected.

### Supabase limitations
- RLS is not automatic security: grants, policies, views, functions and service-role use must all be reviewed.
- A browser client must never receive a service-role key.
- Free-tier inactivity pausing and lack of automatic backups mean a Free project cannot be treated as a dependable production service.
- Region selection is difficult to reverse; migration to a new project is required to change regions.
- Selecting Mumbai does not by itself establish compliance with Indian privacy law or guarantee that every category of processing stays in India.

### Firebase strengths
- Mature Android/mobile SDK ecosystem and realtime document updates.
- Firestore has a Mumbai and Delhi region option.
- Spark allows a limited no-cost prototype without payment details.
- Firebase Authentication supports common email and social sign-in methods on the no-cost plan.

### Firebase limitations
- Firestore is document-oriented; enquiry/team/role/report relationships need careful design and may duplicate data.
- Security Rules must be tested for every collection, query and write path; UI restrictions are not sufficient.
- Cloud Functions and scheduled backups require Blaze billing.
- Phone authentication is billed per SMS; do not design the initial admin login around SMS OTP under a ₹0 budget.
- Firestore backup and restore operations require billing and can add cost.

## 5. Provisional recommendation

**Keep Supabase as the leading candidate for a future controlled development proof-of-concept, but do not provision it yet.**

Reason:
1. The current data design is relational.
2. PostgreSQL transactions and constraints fit assignment and status-history consistency.
3. Database RLS aligns with the required record-level permission model.
4. A specific Mumbai region is available.
5. The project can be evaluated on the Free plan without authorizing paid usage.

This is not a production recommendation. The Free plan's pause and backup limitations are serious blockers for real customer data. If reliable backup/restore and continuous availability cannot be achieved within the approved budget, the correct decision is to remain in prototype mode—not to bypass the safeguards.

Firebase remains a viable alternative if the product later becomes strongly Android/realtime-first and a safe server-side function and backup budget is approved.

## 6. Proposed ₹0-only next-step design

If the Founder later authorizes a development proof-of-concept:
- Use a separate development project only; production remains uncreated.
- Use synthetic data only.
- Choose Mumbai explicitly and record the region before creating the database.
- Use managed email-based admin authentication; do not use SMS OTP.
- Implement database-side RLS and least-privilege grants before connecting the UI.
- Keep service-role/private keys in server-side secrets only; never commit them to GitHub or browser code.
- Export schema and synthetic data regularly to an owner-controlled offline backup; test restore before relying on the environment.
- Set usage alerts where available and never attach a payment method or upgrade without explicit approval.
- Stop if a required feature forces paid billing or if a secure backup/restore path cannot be demonstrated.

## 7. Open questions before provider approval

- Is the initial admin sign-in email/password with MFA, or an invitation-only identity flow?
- Which exact roles and team scopes are approved?
- What retention period applies to enquiries and contact details?
- Who owns support, access reviews and incident response?
- Is a manual encrypted export acceptable during a development-only proof-of-concept?
- What maximum monthly budget, if any, could be considered later? Current approved budget remains ₹0.

These are Founder policy decisions, not assumptions to encode in a live service.

## 8. Phase 2 exit status

| Deliverable | Status |
|---|---|
| Compare at least two backend approaches | Complete: Supabase and Firebase |
| Compare data model and security controls | Complete at desk-research level |
| Check India region options | Complete from official provider documentation |
| Check free quotas and inactivity behavior | Complete at desk-research level |
| Identify billing triggers and payment requirements | Complete at desk-research level |
| Compare backup/restore constraints | Complete at desk-research level |
| Record migration/vendor-exit concerns | Initial review complete; detailed migration plan required before implementation |
| Final provider selection | Pending Founder approval |
| Account creation / provisioning | Not authorized; not done |
| Payment method / paid service | Not authorized; not done |

**Phase 2 research result:** Supabase is the provisional front-runner for a relational admin system, while Firebase is a credible alternative. Neither is approved for provisioning. No spend has occurred.

## 9. Official references

- Supabase pricing: https://supabase.com/pricing
- Supabase free-project pausing: https://supabase.com/docs/guides/platform/free-project-pausing
- Supabase regions: https://supabase.com/docs/guides/platform/regions
- Supabase backups: https://supabase.com/docs/guides/platform/backups
- Supabase billing FAQ: https://supabase.com/docs/guides/platform/billing-faq
- Firebase pricing plans: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Firestore quotas: https://firebase.google.com/docs/firestore/quotas
- Firestore locations: https://firebase.google.com/docs/firestore/locations
- Firestore backups: https://firebase.google.com/docs/firestore/backups
- Firebase Authentication: https://firebase.google.com/docs/auth/


---

This expanded Phase 2 research supersedes earlier quota and billing notes in this file. The original detailed architecture proposal remains in the Git history; no provider has been provisioned.
