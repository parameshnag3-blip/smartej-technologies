#!/usr/bin/env node
/**
 * Dependency-free static review of the Enquiry PoC SQL and permission plan.
 * This checks expected safeguards are present; it does NOT parse SQL or test RLS.
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const sql = readFileSync("supabase/poc_schema_design.sql", "utf8").toLowerCase();
const planText = readFileSync("docs/ENQUIRY_PERMISSION_TEST_PLAN.md", "utf8").toLowerCase();
const writeDraft = readFileSync("supabase/enquiry_write_functions_draft.sql", "utf8").toLowerCase();

const exposedTables = ["teams", "profiles", "team_members", "enquiries", "enquiry_notes", "audit_events"];
for (const table of exposedTables) {
  assert.ok(sql.includes(`alter table public.${table} enable row level security;`),
    "RLS must be enabled for " + table);
}

assert.ok(sql.includes("revoke all on public.teams, public.profiles, public.team_members,"));
assert.ok(sql.includes("grant select on public.enquiries, public.enquiry_notes, public.audit_events to authenticated;"));
assert.ok(!sql.includes("grant insert on public.enquiries") &&
          !sql.includes("grant update on public.enquiries") &&
          !sql.includes("grant delete on public.enquiries"),
          "No direct client write grants may be added in this draft");

const helperBlocks = sql.split("create or replace function private.").slice(1);
const securityDefinerBlocks = helperBlocks.filter((block) =>
  block.split("$$;")[0].includes("security definer")
);
assert.ok(securityDefinerBlocks.length >= 5, "Expected private SECURITY DEFINER helper functions");
for (const block of securityDefinerBlocks) {
  assert.ok(block.split("$$;")[0].includes("set search_path = ''"),
    "Every SECURITY DEFINER helper must pin an empty search_path");
}

for (const role of ["founder_admin", "operations_admin", "enquiry_agent", "read_only_analyst", "auditor"]) {
  assert.ok(sql.includes(role), "SQL must explicitly document role: " + role);
  assert.ok(planText.includes(role), "Permission plan must cover role: " + role);
}
for (let i = 1; i <= 29; i++) {
  const id = "sec-" + String(i).padStart(2, "0");
  assert.ok(planText.includes(id), "Missing negative test case " + id);
}
assert.ok(planText.includes("isolated postgresql 16") && planText.includes("not a deployed or supabase-connected database"),
  "Plan must distinguish isolated PostgreSQL CI from live Supabase validation");
assert.ok(sql.includes("design only"), "SQL must retain design-only warning");
assert.ok(sql.includes("create schema if not exists private;") && sql.includes("revoke all on schema private from public, anon, authenticated;") && sql.includes("grant usage on schema private to authenticated;"),
  "Private helper schema must have restricted schema privileges");
assert.ok(sql.includes("private.can_access_enquiry(") && !sql.includes("function public.can_access_enquiry("),
  "Policy helper must not be created in the exposed public schema");
assert.ok(writeDraft.includes("design / review draft only"), "Trusted write SQL must remain clearly marked as draft");
assert.ok(writeDraft.includes("security definer") && writeDraft.includes("set search_path = ''"),
  "Trusted write functions must pin an empty search_path");
assert.ok(writeDraft.includes("auth.uid()") && writeDraft.includes("actor_id"),
  "Trusted write functions must derive actor from authenticated session");
assert.ok(writeDraft.includes("for update") && writeDraft.includes("stale_version"),
  "Trusted write functions must lock rows and reject stale versions");
assert.ok(writeDraft.includes("insert into public.audit_events"),
  "Trusted write functions must append audit events transactionally");
assert.ok(writeDraft.includes("revoke all on function private.add_enquiry_note") &&
          writeDraft.includes("revoke all on function private.transition_enquiry_status"),
  "Trusted write functions must revoke default client/public execute grants");
assert.ok(!writeDraft.includes("grant insert on public.enquiries") &&
          !writeDraft.includes("grant update on public.enquiries"),
  "Trusted write draft must not grant direct table writes");
assert.ok(sql.includes("auditor and read_only_analyst deliberately receive no direct access"),
  "Analyst/auditor restriction must remain documented");

console.log("Enquiry PoC static safeguard checks passed.");
console.log("Tables checked:", exposedTables.length, "| SECURITY DEFINER helpers:", securityDefinerBlocks.length, "| negative tests:", 29);
console.log("Reminder: static source checks only; no SQL parser, PostgreSQL runtime, or RLS integration test was run.");
