#!/usr/bin/env node
/**
 * Focused tests for the GST calculator function in v2/products.html.
 * Run: node scripts/test-gst-calculator.mjs
 * Executes only the extracted calculator function with mocked DOM fields.
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const match = html.match(/function gstCalc\(included=false\)\{[\s\S]*?\n(?=\$\('gstAdd'\))/);
assert.ok(match, "GST calculator function must exist");
const fields = {
  gstAmount: { value: "1000" },
  gstRate: { value: "18" },
  gstResult: { textContent: "", innerHTML: "" },
};
const $ = (id) => fields[id];
const money = (n) => "₹" + Number(n).toFixed(2);
const gstCalc = new Function("$", "money", match[0] + "\nreturn gstCalc;")($, money);

function calculate(amount, rate, included = false) {
  fields.gstAmount.value = amount;
  fields.gstRate.value = rate;
  fields.gstResult.textContent = "";
  fields.gstResult.innerHTML = "";
  gstCalc(included);
  return fields.gstResult;
}

let result = calculate("1000", "18");
assert.match(result.innerHTML, /Base: ₹1000\.00 · GST: ₹180\.00 · Total: ₹1180\.00/, "Add GST calculation");
result = calculate("1180", "18", true);
assert.match(result.innerHTML, /Base: ₹1000\.00 · GST: ₹180\.00 · Total: ₹1180\.00/, "GST-inclusive calculation");

for (const [amount, rate, label] of [
  ["-1", "18", "negative amount"],
  ["100", "-1", "negative GST rate"],
  ["100", "100.01", "GST rate above 100"],
  ["", "18", "blank amount"],
  ["100", "", "blank GST rate"],
]) {
  result = calculate(amount, rate);
  assert.match(result.textContent, /Invalid input/, label + " must be rejected");
  assert.equal(result.innerHTML, "", label + " must not display a calculated total");
}

result = calculate("0", "0");
assert.match(result.innerHTML, /Base: ₹0\.00 · GST: ₹0\.00 · Total: ₹0\.00/, "zero amount and rate are valid");

result = calculate("1e308", "100");
assert.match(result.textContent, /outside the supported numeric range/, "overflow must be rejected");

console.log("GST calculator tests passed: 9 scenarios.");
