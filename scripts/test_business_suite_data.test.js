'use strict';
const test=require('node:test');
const assert=require('node:assert/strict');
const {validateBackupIntegrity}=require('../v2/assets/business-suite-data.js');
const base=()=>({invoices:[{id:1,no:'INV-1',transactionId:2,total:118}],stock:[{id:3,name:'Item',sku:'SKU-1'}],customers:[{id:4,name:'Customer',email:'a@example.com'}],transactions:[{id:2,type:'income',amount:118}],movements:[{id:5,change:1}]});
test('accepts unique, internally linked backup records',()=>assert.deepEqual(validateBackupIntegrity(base()),{ok:true}));
test('rejects duplicate invoice numbers case-insensitively',()=>{const d=base();d.invoices.push({id:6,no:'inv-1',total:2});assert.match(validateBackupIntegrity(d).error,/invoice numbers/)});
test('rejects duplicate stock SKUs case-insensitively',()=>{const d=base();d.stock.push({id:7,sku:'sku-1'});assert.match(validateBackupIntegrity(d).error,/stock SKUs/)});
test('rejects duplicate customer email addresses',()=>{const d=base();d.customers.push({id:8,email:'A@example.com'});assert.match(validateBackupIntegrity(d).error,/customer emails/)});
test('rejects duplicate stock movement IDs',()=>{const d=base();d.movements.push({id:5});assert.match(validateBackupIntegrity(d).error,/movement IDs/)});
test('rejects invoice transaction amount mismatch',()=>{const d=base();d.transactions[0].amount=117;assert.match(validateBackupIntegrity(d).error,/mismatched invoice sales/)});
test('rejects invoice linked to non-income transaction',()=>{const d=base();d.transactions[0].type='expense';assert.match(validateBackupIntegrity(d).error,/mismatched invoice sales/)});
test('permits legacy invoice without transaction link',()=>{const d=base();delete d.invoices[0].transactionId;assert.deepEqual(validateBackupIntegrity(d),{ok:true})});

test('rejects stock quantity that does not reconcile with movement history',()=>{const d=base();d.stock[0].qty=5;d.movements=[{id:10,stockId:3,change:4}];assert.match(validateBackupIntegrity(d).error,/do not reconcile/)});
test('accepts stock quantity reconciled with opening and adjustment movements',()=>{const d=base();d.stock[0].qty=5;d.movements=[{id:10,stockId:3,change:7},{id:11,stockId:3,change:-2}];assert.deepEqual(validateBackupIntegrity(d),{ok:true})});
test('accepts deleted stock item with zero net movement history',()=>{const d=base();d.stock=[];d.movements=[{id:10,stockId:3,change:7},{id:11,stockId:3,change:-7}];assert.deepEqual(validateBackupIntegrity(d),{ok:true})});
test('rejects non-zero movement history for a missing stock item',()=>{const d=base();d.stock=[];d.movements=[{id:10,stockId:3,change:-7}];assert.match(validateBackupIntegrity(d).error,/missing stock item/)});
