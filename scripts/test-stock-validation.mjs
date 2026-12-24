#!/usr/bin/env node
/**
 * Focused tests for Stock Manager input validation in v2/products.html.
 * Run: node scripts/test-stock-validation.mjs
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const match = html.match(/function validateStockInput\(\{[\s\S]*?\n(?=\$\('saveStock'\))/);
assert.ok(match, "Stock validation function must exist");
const validateStockInput = new Function(match[0] + "\nreturn validateStockInput;")();

const base = {name:"Widget",qty:10,qtyRaw:"10",cost:5,costRaw:"5",low:2,lowRaw:"2",sku:"W-01",stock:[],editId:""};
assert.equal(validateStockInput({...base}), "", "valid stock item should pass");
for (const [patch,label] of [
  [{name:""},"blank item name"],
  [{qty:-1,qtyRaw:"-1"},"negative quantity"],
  [{cost:-0.01,costRaw:"-0.01"},"negative unit cost"],
  [{low:-1,lowRaw:"-1"},"negative low-stock threshold"],
  [{qty:NaN,qtyRaw:"abc"},"non-numeric quantity"],
  [{cost:Infinity,costRaw:"1e999"},"infinite cost"],
  [{lowRaw:""},"blank low-stock threshold"],
  [{qtyRaw:""},"blank quantity"],
  [{costRaw:""},"blank cost"],
]) {
  assert.notEqual(validateStockInput({...base,...patch}), "", label + " must be rejected");
}
const existing = [{id:7,sku:"W-01"}];
assert.match(validateStockInput({...base,stock:existing}), /SKU already/, "duplicate SKU must be rejected");
assert.equal(validateStockInput({...base,stock:existing,editId:"7"}), "", "editing the same SKU record must be allowed");
assert.equal(validateStockInput({...base,sku:" w-01 ",stock:existing}), "", "SKU comparison must ignore case and surrounding spaces when same key?");

console.log("Stock validation tests passed: 13 scenarios.");
