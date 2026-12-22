#!/usr/bin/env node
/**
 * Dependency-free static review of the Enquiry PoC SQL and permission plan.
 * This checks expected safeguards are present; it does NOT parse SQL or test RLS.
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const sql = readFileSync("supabase/poc_schema_design.sql", "utf8");
const planText = readFileSync("docs/ENQUIRY_PERMISSION_TEST_PLAN.md", "utf8");

const exposedTables = ["teams", "profiles", "team_members", "enquiries", "enquiry_notes", "audit_events"];
for (const table of exposedTables) {
  assert.match(sql, new RegExp("alter\\s+table\\s+public\\." + table + "\\s+enable\\s+row\\s+level\\s+security", "i"),
    "RLS must be enabled for " + table);
}

assert.match(sql, /revoke\\s+all\\s+on\\s+public\\.teams[\\s\\S]*?from\\s+anon,\\s*authenticated/i,
  "Client table privileges must be revoked before minimum grants");
assert.match(sql, /grant\\s+select\\s+on\\s+public\\.enquiries,\\s*public\\.enquiry_notes,\\s*public\\.audit_events\\s+to\\s+authenticated/i,
  "Only authenticated read grants are expected for enquiry data");
assert.doesNotMatch(sql, /grant\\s+(insert|update|delete|all)\\s+on\\s+public\\.(enquiries|enquiry_notes|audit_events)\\s+to\\s+(anon|authenticated)/i,
  "No direct client write grants may be added in this draft");

const securityDefinerBlocks = [...sql.matchAll(/create\\s+or\\s+replace\\s+function[\\s\\S]*?\\$\\$;/gi)].map((m) => m[0]);
assert.ok(securityDefinerBlocks.length >= 5, "Expected security helper functions");
for (const block of securityDefinerBlocks.filter((b) => /security\\s+definer/i.test(b))) {
  assert.match(block, /set\\s+search_path\\s*=\\s*['"]{2}/i,
    "Every SECURITY DEFINER helper must pin an empty search_path");
}

for (const role of ["founder_admin", "operations_admin", "enquiry_agent", "read_only_analyst", "auditor"]) {
  assert.ok(sql.includes(role), "SQL must explicitly document role: " + role);
  assert.ok(planText.includes(role), "Permission plan must cover role: " + role);
}
for (const id of Array.from({length:24}, (_,i) => "SEC-" + String(i+1).padStart(2,"0"))) {
  assert.ok(planText.includes(id), "Missing negative test case " + id);
}
assert.match(planText, /not been run against PostgreSQL/i, "Plan must disclose SQL is unexecuted");
assert.match(sql, /DESIGN ONLY/i, "SQL must retain design-only warning");
assert.match(sql, /no direct access[\\s\\S]*?analyst/i, "Analyst/auditor restriction must remain documented");

console.log("Enquiry PoC static safeguard checks passed.");
console.log("Tables checked:", exposedTables.length, "| SECURITY DEFINER helpers:", securityDefinerBlocks.length, "| negative tests:", 24);
console.log("Reminder: static source checks only; no SQL parser, PostgreSQL runtime, or RLS integration test was run.");
