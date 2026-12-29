'use strict';
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const source=fs.readFileSync(require('node:path').join(__dirname,'../v2/assets/business-suite-i18n.js'),'utf8');
const window={};
vm.runInNewContext(source,{window,document:{getElementById:()=>null}});
const translations=window.SmartejBusinessSuiteTranslations;
const locales=['or','hi','bn','ta','te','mr','gu'];
const required=[
'Business Manager','GST Calculator','Invoice & Billing','Stock Manager','Income & Expenses','Profit & Loss','Profit Planner','Customers','Business Assistant','Sales recorded','Expenses recorded','Estimated profit','Stock items','Welcome to your business workspace','Create invoice','Add stock item','Record expense','Add GST','GST already included','Save invoice & record sale','Print current invoice','Saved invoices','Add / update stock','Save stock item','Inventory','Record income or expense','Save transaction','Transactions','Profit & loss summary','Test a simple pricing scenario before you buy stock or set a selling price. Enter amounts excluding GST.','Selling price per unit (₹)','Variable cost per unit (₹)','Monthly fixed costs (₹)','Expected units sold per month','Target monthly profit (₹)','Contribution per unit','Contribution margin','Break-even units / month','Estimated monthly profit','Export transactions CSV','Download full backup (JSON)','Restore backup (JSON)','Add customer','Save customer','Customer list','Show practical steps','No records yet.','Edit','Delete','Low stock','Income','Expense','Date','Name','Phone','Email','Notes','Quantity','Amount (₹)','Category','Note','Customer name','Optional','Item name','SKU / code','Cost per unit (₹)','Low-stock alert at','GST rate (%)','From date','To date','Apply date range','Clear date range','Current stock value at recorded cost','All recorded dates','Date range: ','All','stock value is current, not historical'
];
test('Business Suite core controls are translated for all seven non-English locales',()=>{
 assert.ok(translations,'locale dictionary export is available');
 const missing={};
 for(const locale of locales){missing[locale]=required.filter(key=>!translations[locale]||!translations[locale][key]);}
 const failures=Object.entries(missing).filter(([,keys])=>keys.length);
 assert.deepEqual(failures,[], 'Missing Business Suite translations: '+JSON.stringify(missing));
});
