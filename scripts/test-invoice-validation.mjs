#!/usr/bin/env node
/**
 * Tests the actual Invoice validation helper and production ISO date validator.
 * Run: node scripts/test-invoice-validation.mjs
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const dateStart = html.indexOf("function validISODate(v){");
const dateEnd = html.indexOf("\n", dateStart);
assert.ok(dateStart >= 0 && dateEnd > dateStart, "Production validISODate function must exist");
const dateSource = html.slice(dateStart, dateEnd);
const helperStart = html.indexOf("function validateInvoiceInput(");
const helperEnd = html.indexOf("\n$('saveInvoice').onclick", helperStart);
assert.ok(helperStart >= 0 && helperEnd > helperStart, "Invoice validation helper must exist");
const source = dateSource + "\n" + html.slice(helperStart, helperEnd);
const {validISODate, validateInvoiceInput} = new Function(source + "\nreturn {validISODate,validateInvoiceInput};")();

const good = {name:"Asha Stores",item:"Notebook",date:"2026-12-24",values:{qty:2,price:100,rate:18,total:236},no:"INV-100",invoices:[],editId:""};
assert.equal(validateInvoiceInput(good), "", "valid invoice should pass");
assert.notEqual(validateInvoiceInput({...good,name:""}), "", "blank customer must fail");
assert.notEqual(validateInvoiceInput({...good,item:""}), "", "blank item must fail");
assert.equal(validISODate("2024-02-29"), true, "valid leap day should pass");
assert.equal(validISODate("2025-02-29"), false, "invalid leap day should fail");
assert.notEqual(validateInvoiceInput({...good,date:"2025-02-29"}), "", "invalid calendar date must fail");
assert.notEqual(validateInvoiceInput({...good,values:{...good.values,qty:0}}), "", "zero quantity must fail");
assert.notEqual(validateInvoiceInput({...good,values:{...good.values,qty:-1}}), "", "negative quantity must fail");
assert.notEqual(validateInvoiceInput({...good,values:{...good.values,price:-1}}), "", "negative price must fail");
assert.notEqual(validateInvoiceInput({...good,values:{...good.values,rate:100.01}}), "", "GST above 100 must fail");
assert.notEqual(validateInvoiceInput({...good,values:{...good.values,total:0}}), "", "zero total must fail");
const prior=[{id:7,no:"inv-100"}];
assert.match(validateInvoiceInput({...good,invoices:prior}), /already exists/, "duplicate invoice number must fail case-insensitively");
assert.equal(validateInvoiceInput({...good,invoices:prior,editId:"7"}), "", "editing the same invoice should pass uniqueness check");
assert.equal(validateInvoiceInput({...good,no:"INV-101",invoices:prior}), "", "unique invoice number should pass");

console.log("Invoice validation tests passed: 14 scenarios.");
