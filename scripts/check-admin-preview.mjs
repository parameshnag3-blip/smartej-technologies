#!/usr/bin/env node
/**
 * Dependency-free source checks for the static Admin Dashboard Preview.
 * Run from the repository root: node scripts/check-admin-preview.mjs
 * This does not replace real browser/device or security testing.
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/admin-preview.html", "utf8");
const ids = [...html.matchAll(/\bid=["']([^"']+)["']/g)].map((m) => m[1]);
const duplicates = ids.filter((id, index) => ids.indexOf(id) !== index);
assert.deepEqual(duplicates, [], "HTML element IDs must be unique");

const idSet = new Set(ids);
const anchors = [...html.matchAll(/href="#([^"]+)"/g)].map((m) => m[1]);
const missingAnchors = [...new Set(anchors.filter((target) => !idSet.has(target)))];
assert.deepEqual(missingAnchors, [], "Every in-page link must have a target");

const scripts = [...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)].map((m) => m[1]);
assert.ok(scripts.length > 0, "Expected inline JavaScript");
scripts.forEach((source, index) => {
  try {
    // Compile only; do not execute browser-dependent code in Node.
    new Function(source);
  } catch (error) {
    throw new Error("Inline script " + (index + 1) + " has a syntax error: " + error.message);
  }
});

const expectedForms = [
  "supportForm",
  "contentForm",
  "enquiryForm",
  "productForm",
  "teamForm",
  "auditForm",
  "customerForm",
  "billingForm",
];
for (const formId of expectedForms) {
  assert.match(html, new RegExp(String.raw`<form[^>]*\bid="${formId}"`), "Missing form: " + formId);
}


for (const formId of expectedForms) {
  const owningScript = scripts.find((source) =>
    source.includes(formId) && /addEventListener\\(["']submit["']/.test(source)
  );
  assert.ok(owningScript, "Form must have a submit handler in its module: " + formId);
}

assert.equal(/\.innerHTML\s*=/.test(html), false, "Avoid direct innerHTML assignments");

// CSV exports must neutralize spreadsheet formula-leading values before quoting.
for (const helper of ["reportCsvCell", "csvCell", "customerCsvCell"]) {
  const helperSource = html.split("\n").find((line) => line.includes("function " + helper + "(value)"));
  assert.ok(helperSource, "Missing CSV safety helper: " + helper);
  assert.match(helperSource, /if\(\/\^\[=\+\\-@\\t\\r\]\/\.test\(s\)\)/, helper + " must detect spreadsheet formula-leading characters");
  assert.match(helperSource, /s\s*=\s*["']'["']\s*\+\s*s/, helper + " must prefix a neutralizing apostrophe");

  const runCsvCell = new Function("value", helperSource + "\nreturn " + helper + "(value);");
  for (const prefix of ["=", "+", "-", "@", "\t", "\r"]) {
    const payload = prefix + "1+1";
    assert.equal(runCsvCell(payload), '"' + "'" + payload + '"', helper + " must neutralize " + JSON.stringify(prefix) + " prefix");
  }
  assert.equal(runCsvCell("ordinary text"), '"ordinary text"', helper + " must preserve ordinary text");
  assert.equal(runCsvCell('quoted "text"'), '"quoted ""text"""', helper + " must escape CSV quotes");
}
assert.match(html, /row\.map\(reportCsvCell\)/, "Report CSV must use its safety helper");
assert.match(html, /row\.map\(csvCell\)/, "Billing CSV must use its safety helper");
assert.match(html, /row\.map\(customerCsvCell\)/, "Customer CSV must use its safety helper");

assert.match(html, /Prototype notice/i, "Prototype notice must remain visible");
assert.match(html, /Do not enter passwords, personal information/i, "Sensitive-data warning must remain visible");

assert.match(html, /<html[^>]*\blang=["']en["']/i, "Document language must be declared");
assert.match(html, /name=["']viewport["']/i, "Mobile viewport metadata must be present");
assert.equal((html.match(/<main\b/gi) || []).length, 1, "Expected one main landmark");
assert.equal((html.match(/<nav\b/gi) || []).length, 1, "Expected one navigation landmark");
assert.equal((html.match(/<header\b/gi) || []).length, 1, "Expected one page header landmark");
assert.match(html, /type=["']search["'][^>]*aria-label=["'][^"']+["']/i, "Dashboard search must have an accessible name");
assert.match(html, /id=["']clearSearch["'][^>]*aria-label=["']Clear search["']/i, "Search clear button must have an accessible name");
assert.match(html, /:focus-visible\s*\{/, "Visible keyboard focus styling must be present");
assert.match(html, /class=["'][^"']*tablewrap[^"']*["']/i, "Scrollable table wrapper must be present");

console.log("Admin preview source checks passed.");
console.log("IDs:", ids.length, "| in-page links:", anchors.length, "| inline scripts:", scripts.length);
console.log("Forms checked:", expectedForms.length);
console.log("Reminder: this is a source check only; manual browser QA is still required.");
