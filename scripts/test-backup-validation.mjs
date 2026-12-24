#!/usr/bin/env node
/**
 * Runtime tests for the extracted backup restore validator.
 * Run: node scripts/test-backup-validation.mjs
 */
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";

const html = readFileSync("v2/products.html", "utf8");
const start = html.indexOf("function validateBackupData(d){");
const end = html.indexOf("\n$('backupJson').onclick", start);
assert.ok(start >= 0 && end > start, "Backup validator must exist");
const validatorSource = html.slice(start, end);
const dateMatch = html.match(/function validISODate\(v\)\{[^\n]+\}/);
assert.ok(dateMatch, "Production date validator must exist");
const validISODate = new Function(dateMatch[0] + "\nreturn validISODate;")();
const validateBackupData = new Function("validISODate", validatorSource + "\nreturn validateBackupData;")(validISODate);

const empty = () => ({invoices:[],stock:[],transactions:[],customers:[]});
const validStock = {id:1,name:"Widget",sku:"W-01",qty:5,cost:2,low:1};
const validMovement = {id:10,stockId:1,date:"2026-12-24",item:"Widget",change:5,reason:"Opening stock"};
function rejected(data, label) {
  assert.throws(() => validateBackupData(data), /Backup contains invalid/, label);
}
assert.equal(validateBackupData(empty()), true, "empty backup should be valid");

let data=empty(); data.stock=[{...validStock}];
assert.equal(validateBackupData(data), true, "valid stock record should pass");
data=empty(); data.stock=[{...validStock,qty:-1}];
rejected(data,"negative stock quantity must be rejected");
data=empty(); data.stock=[{...validStock},{...validStock,id:2,sku:"w-01"}];
rejected(data,"duplicate case-insensitive SKU must be rejected");

data=empty(); data.stock=[{...validStock}]; data.movements=[{...validMovement}];
assert.equal(validateBackupData(data), true, "valid movement history should pass");
data=empty(); data.movements=[{...validMovement},{...validMovement}];
rejected(data,"duplicate movement IDs must be rejected");
data=empty(); data.movements=[{...validMovement,date:"2026-02-30"}];
rejected(data,"invalid calendar date must be rejected");

const invoice={id:20,no:"INV-20",date:"2026-12-24",customer:"Buyer",item:"Widget",qty:1,price:100,base:100,tax:18,total:118,rate:18,transactionId:30};
const income={id:30,type:"income",amount:118,category:"Invoice sale",date:"2026-12-24",note:"Invoice INV-20"};
data=empty(); data.invoices=[{...invoice}]; data.transactions=[{...income}];
assert.equal(validateBackupData(data), true, "consistent invoice and income link should pass");
data=empty(); data.invoices=[{...invoice}]; data.transactions=[{...income,amount:117}];
rejected(data,"mismatched linked income amount must be rejected");
data=empty(); data.invoices=[{...invoice}]; data.transactions=[];
rejected(data,"missing linked income transaction must be rejected");

console.log("Backup restore validation tests passed: 10 scenarios.");
