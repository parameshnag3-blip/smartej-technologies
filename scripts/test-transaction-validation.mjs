#!/usr/bin/env node
/**
 * Tests production transaction validation for income and expenses.
 * Run: node scripts/test-transaction-validation.mjs
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const dateStart = html.indexOf("function validISODate(v){");
const dateEnd = html.indexOf("\n", dateStart);
assert.ok(dateStart >= 0 && dateEnd > dateStart, "Production date validator must exist");
const helperStart = html.indexOf("function validateTransactionInput(");
const helperEnd = html.indexOf("\n$('saveTx').onclick", helperStart);
assert.ok(helperStart >= 0 && helperEnd > helperStart, "Transaction validation helper must exist");
const source = html.slice(dateStart, dateEnd) + "\n" + html.slice(helperStart, helperEnd);
const {validISODate, validateTransactionInput} = new Function(source + "\nreturn {validISODate,validateTransactionInput};")();

const base = {amountRaw:"125.50",type:"income",date:"2026-12-24",amount:125.5,transactions:[],invoices:[],editId:"",transactionId:101};
assert.equal(validateTransactionInput(base), "", "valid income should pass");
assert.equal(validateTransactionInput({...base,type:"expense"}), "", "valid expense should pass");
assert.notEqual(validateTransactionInput({...base,amountRaw:""}), "", "blank amount must fail");
assert.notEqual(validateTransactionInput({...base,amountRaw:"abc",amount:NaN}), "", "non-numeric amount must fail");
assert.notEqual(validateTransactionInput({...base,amount:Infinity}), "", "infinite amount must fail");
assert.notEqual(validateTransactionInput({...base,amount:0}), "", "zero amount must fail");
assert.notEqual(validateTransactionInput({...base,amount:-1}), "", "negative amount must fail");
assert.notEqual(validateTransactionInput({...base,type:"transfer"}), "", "unsupported transaction type must fail");
assert.notEqual(validateTransactionInput({...base,date:"2025-02-29"}), "", "invalid calendar date must fail");
assert.match(validateTransactionInput({...base,transactions:[{id:101}]}), /identifier already exists/, "duplicate transaction ID must fail");
assert.match(validateTransactionInput({...base,editId:"7",transactionId:"7",invoices:[{transactionId:7}]}), /linked to an invoice/, "invoice-linked transaction edit must fail");
assert.equal(validateTransactionInput({...base,editId:"7",transactionId:"7",transactions:[{id:7}]}), "", "unlinked existing transaction edit should pass");
assert.equal(validateTransactionInput({...base,transactions:[{id:55,type:"expense",amount:125.5,date:"2026-12-24"}]}), "", "separate legitimate transactions with same values should pass");
assert.equal(validISODate("2024-02-29"), true, "leap day should pass");
assert.equal(validISODate("2025-02-29"), false, "invalid leap day should fail");

console.log("Transaction validation tests passed: 15 scenarios.");
