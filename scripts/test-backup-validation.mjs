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
data=empty(); data.stock=[{...validStock,name:"   "}];
rejected(data,"blank stock names must be rejected");
data=empty(); data.stock=[{...validStock,qty:-1}];
rejected(data,"negative stock quantity must be rejected");
data=empty(); data.stock=[{...validStock},{...validStock,id:2,sku:"w-01"}];
rejected(data,"duplicate case-insensitive SKU must be rejected");

data=empty(); data.stock=[{...validStock}]; data.movements=[{...validMovement}];
assert.equal(validateBackupData(data), true, "valid movement history should pass");
data=empty(); data.stock=[{...validStock}]; data.movements=[{...validMovement,reason:"   "}];
rejected(data,"blank movement reasons must be rejected");
data=empty(); data.movements=[{...validMovement},{...validMovement}];
rejected(data,"duplicate movement IDs must be rejected");
data=empty(); data.movements=[{...validMovement,date:"2026-02-30"}];
rejected(data,"invalid calendar date must be rejected");

const invoice={id:20,no:"INV-20",date:"2026-12-24",customer:"Buyer",item:"Widget",qty:1,price:100,base:100,tax:18,total:118,rate:18,transactionId:30};
const income={id:30,type:"income",amount:118,category:"Invoice sale",date:"2026-12-24",note:"Invoice INV-20"};
data=empty(); data.invoices=[{...invoice}]; data.transactions=[{...income}];
assert.equal(validateBackupData(data), true, "consistent invoice and income link should pass");
data=empty(); data.invoices=[{...invoice,no:"   "}]; data.transactions=[{...income}];
rejected(data,"blank invoice numbers must be rejected");
data=empty(); data.invoices=[{...invoice}]; data.transactions=[{...income,amount:117}];
rejected(data,"mismatched linked income amount must be rejected");
data=empty(); data.invoices=[{...invoice}]; data.transactions=[];
rejected(data,"missing linked income transaction must be rejected");


data=empty(); data.invoices=[{...invoice},{...invoice,id:21,no:"inv-20",transactionId:31}]; data.transactions=[{...income},{...income,id:31,note:"Invoice inv-20"}];
rejected(data,"duplicate case-insensitive invoice numbers must be rejected");
data=empty(); data.invoices=[{...invoice,rate:101}]; data.transactions=[{...income}];
rejected(data,"GST rate above 100 percent must be rejected");
data=empty(); data.invoices=[{...invoice,total:119}]; data.transactions=[{...income,amount:119}];
rejected(data,"invoice arithmetic mismatch must be rejected");
data=empty(); data.transactions=[{...income},{...income}];
rejected(data,"duplicate transaction IDs must be rejected");
data=empty(); data.transactions=[{...income,type:"transfer"}];
rejected(data,"unsupported transaction types must be rejected");
data=empty(); data.transactions=[{...income,date:"2026-02-30"}];
rejected(data,"invalid transaction calendar dates must be rejected");
data=empty(); data.customers=[{id:1,name:"Asha",phone:"",email:"asha@example.com",note:""},{id:2,name:"Bina",phone:"",email:" ASHA@example.com ",note:""}];
rejected(data,"duplicate normalized customer emails must be rejected");
data=empty(); data.customers=[{id:1,name:"   ",phone:"",email:"",note:""}];
rejected(data,"blank customer names must be rejected");
data=empty(); data.movements=[{...validMovement,stockId:0}];
rejected(data,"movement without a positive stock ID must be rejected");
data=empty(); data.invoices=[{...invoice}]; data.transactions=[{...income,date:"2026-12-25"}];
rejected(data,"invoice and linked income dates must match");

console.log("Backup restore validation tests passed: 23 scenarios.");

// Source-level guardrails for the browser restore boundary. These checks do not
// execute FileReader, confirm dialogs, localStorage, or browser download APIs.
assert.match(html, /file\.size\s*>\s*5\s*\*\s*1024\s*\*\s*1024/,
  "restore must reject files larger than 5 MiB before parsing");
assert.match(html, /d\[k\]\.length\s*<=\s*10000/,
  "restore must cap each primary collection at 10,000 records");
assert.match(html, /d\.movements\.length\s*>\s*50000/,
  "restore must cap stock movement history at 50,000 records");
assert.match(html, /parsed\.version\s*!==\s*1/,
  "restore must reject unsupported backup versions");

assert.match(html, /const validStoredId=x=>Number\.isSafeInteger\(x\.id\)&&x\.id>0/,
  "browser storage must reject non-positive or unsafe record IDs");
assert.match(html, /storedList\(saved\.invoices,10000/,
  "browser storage invoice hydration must be capped at 10,000 records");
assert.match(html, /storedList\(saved\.movements,50000/,
  "browser storage movement hydration must be capped at 50,000 records");
assert.match(html, /Number\.isSafeInteger\(x\.stockId\)&&x\.stockId>0/,
  "browser storage movement references must use positive safe stock IDs");

const restoreHandler = html.slice(html.indexOf("$('restoreJson').onchange="));
const validateAt = restoreHandler.indexOf("validateBackupData(d)");
const confirmAt = restoreHandler.indexOf("confirm(");
const replaceAt = restoreHandler.indexOf("db={invoices:d.invoices");
assert.ok(validateAt >= 0 && confirmAt > validateAt && replaceAt > confirmAt,
  "restore must validate first, ask for confirmation second, and replace current data last");
assert.match(restoreHandler, /db=previous;renderAll\(\)/,
  "failed persistence must restore the previous in-memory records");

const csvStart = html.indexOf("function csvCell(value)");
assert.ok(csvStart >= 0, "transaction CSV safety helper must exist");
const csvLine = html.slice(csvStart, html.indexOf("\n", csvStart));
const runCsvCell = new Function("value", csvLine + "\nreturn csvCell(value);");
for (const payload of ["=1+1", "+1+1", "-1+1", "@1+1", "\t=1+1", "\r=1+1", " \t=1+1"]) {
  const output = runCsvCell(payload);
  assert.equal(output, '"' + "'" + payload + '"',
    "formula-like CSV value must be quoted and prefixed: " + JSON.stringify(payload));
}
assert.equal(runCsvCell("ordinary text"), '"ordinary text"',
  "ordinary CSV values must remain quoted without an added apostrophe");
assert.equal(runCsvCell('quoted "text"'), '"quoted ""text"""',
  "CSV helper must escape embedded quotes");
