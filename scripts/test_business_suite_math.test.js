'use strict';
const test=require('node:test');
const assert=require('node:assert/strict');
const math=require('../v2/assets/business-suite-math.js');
test('GST exclusive calculation rounds to currency cents',()=>assert.deepEqual(math.calculateGST('1000','18',false),{ok:true,base:1000,tax:180,total:1180,rate:18,included:false}));
test('GST inclusive calculation extracts tax from gross amount',()=>{const r=math.calculateGST('1180','18',true);assert.equal(r.base,1000);assert.equal(r.tax,180);assert.equal(r.total,1180)});
test('zero GST is valid',()=>assert.equal(math.calculateGST('250','0',false).total,250));
test('GST rejects blank, negative and over-limit input',()=>{assert.equal(math.calculateGST('','18',false).ok,false);assert.equal(math.calculateGST('-1','18',false).ok,false);assert.equal(math.calculateGST('10','101',false).ok,false)});
test('invoice computes subtotal, tax and total consistently',()=>assert.deepEqual(math.calculateInvoice('2','125.50','18'),{ok:true,qty:2,price:125.5,rate:18,base:251,tax:45.18,total:296.18}));
test('invoice rejects zero quantity and invalid price',()=>{assert.equal(math.calculateInvoice('0','10','5').ok,false);assert.equal(math.calculateInvoice('1','-2','5').ok,false)});
test('invoice rejects non-finite values',()=>assert.equal(math.calculateInvoice('Infinity','10','5').ok,false));
test('profit plan computes break-even and target units',()=>{const r=math.calculateProfitPlan('100','60','800','30','400');assert.equal(r.contribution,40);assert.equal(r.breakEvenUnits,20);assert.equal(r.monthlyProfit,400);assert.equal(r.targetUnits,30)});
test('profit plan marks zero or negative contribution unreachable',()=>{assert.equal(math.calculateProfitPlan('50','50','100','10','20').reachable,false);assert.equal(math.calculateProfitPlan('40','50','100','10','20').reachable,false)});
test('profit plan rejects blank and negative values',()=>{assert.equal(math.calculateProfitPlan('100','','10','2','3').ok,false);assert.equal(math.calculateProfitPlan('100','50','-1','2','3').ok,false)});
test('currency rounding avoids floating point display tails',()=>assert.equal(math.round2(0.1+0.2),0.3));

test('GST rejects arithmetic overflow',()=>assert.equal(math.calculateGST('1.7976931348623157e308','100',false).ok,false));
test('invoice rejects arithmetic overflow',()=>assert.equal(math.calculateInvoice('1e308','1e308','100').ok,false));

test('profit plan rejects arithmetic overflow',()=>assert.equal(math.calculateProfitPlan('1e308','0','1e308','1e308','1e308').ok,false));
