#!/usr/bin/env node
// Guardrail only: confirms the unapproved write-RPC draft remains excluded
// from executable full-app SQL tests until its dedicated owner and grants exist.
// This does NOT validate the RPC implementation or establish security.
const fs = require('node:fs');
const rpcPath = 'supabase/enquiry_write_functions_draft.sql';
const fullTestPath = 'scripts/test-full-app-rls.sql';
const workflowPath = '.github/workflows/full-app-rls-disposable.yml';
const docsPath = 'docs/SECURITY_DEFINER_OWNER_RLS_REMEDIATION_PLAN.md';
const planPath = 'docs/ENQUIRY_WRITE_RPC_LEAST_PRIVILEGE_TEST_PLAN.md';

for (const path of [rpcPath, fullTestPath, workflowPath, docsPath, planPath]) {
  if (!fs.existsSync(path)) throw new Error('Required audit input missing: ' + path);
}
const rpc = fs.readFileSync(rpcPath, 'utf8');
const fullTest = fs.readFileSync(fullTestPath, 'utf8');
const workflow = fs.readFileSync(workflowPath, 'utf8');
const docs = fs.readFileSync(docsPath, 'utf8');
const plan = fs.readFileSync(planPath, 'utf8');

for (const fn of ['private.add_enquiry_note', 'private.transition_enquiry_status']) {
  if (!rpc.includes('create or replace function ' + fn)) {
    throw new Error('Expected draft function missing: ' + fn);
  }
}
if ((rpc.match(/^\s*security\s+definer\s*$/gim) || []).length !== 2) {
  throw new Error('Expected exactly two SECURITY DEFINER write routines in draft');
}
if (/alter\s+function\s+private\.(add_enquiry_note|transition_enquiry_status)[\s\S]{0,300}?owner\s+to/i.test(rpc)) {
  throw new Error('Unexpected owner assignment detected; replace this guardrail with a real disposable RPC integration test after review');
}
if (/\\i\s+supabase\/enquiry_write_functions_draft\.sql/i.test(fullTest)) {
  throw new Error('Unreviewed write-RPC draft must not be loaded by the full-app RLS test');
}
if (/enquiry_write_functions_draft\.sql/.test(workflow)) {
  throw new Error('Unreviewed write-RPC draft must not be added to the full-app workflow trigger');
}
if (!docs.includes('write RPC bodies are not loaded by the full-app workflow')) {
  throw new Error('Security review must document the RPC coverage gap');
}
for (const required of ['transactional rollback', 'concurrent transitions', 'BYPASSRLS', 'PostgREST exposed schemas']) {\n  if (!plan.includes(required)) throw new Error('Required security test-plan coverage missing: ' + required);\n}\nconsole.log('PASS: unreviewed write-RPC draft remains isolated and its dedicated test plan retains critical security gates.');
console.log('LIMITATION: this is a scope guardrail only; RPC owner/grants/behavior remain unverified.');
