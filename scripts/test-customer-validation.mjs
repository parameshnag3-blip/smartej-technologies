#!/usr/bin/env node
/**
 * Focused tests for Customer Management validation.
 * Run: node scripts/test-customer-validation.mjs
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const start = html.indexOf("function validateCustomerInput(");
const end = html.indexOf("\n$('saveCustomer').onclick", start);
assert.ok(start >= 0 && end > start, "Customer validation function must exist");
const source = html.slice(start, end);
const validateCustomerInput = new Function(source + "\nreturn validateCustomerInput;")();
const base = {name:"Asha Stores",email:"asha@example.com",customers:[],editId:""};
const existing = [{id:12,name:"Asha Stores",email:"asha@example.com"}];

assert.equal(validateCustomerInput({...base}), "", "valid customer should pass");
assert.notEqual(validateCustomerInput({...base,name:""}), "", "blank customer name must be rejected");
assert.notEqual(validateCustomerInput({...base,email:"not-an-email"}), "", "invalid email must be rejected");
assert.match(validateCustomerInput({...base,customers:existing}), /already used/, "duplicate email must be rejected");
assert.match(validateCustomerInput({...base,email:"ASHA@example.com",customers:[{...existing[0],email:" asha@example.com "}]}), /already used/, "duplicate email comparison must trim stored values and ignore case");
assert.equal(validateCustomerInput({...base,customers:existing,editId:"12"}), "", "editing same customer must be allowed");
assert.equal(validateCustomerInput({...base,email:"",customers:existing}), "", "blank email must remain optional");
assert.equal(validateCustomerInput({...base,email:"other@example.com",customers:existing}), "", "unique email should pass");

console.log("Customer validation tests passed: 8 scenarios.");
