'use strict';
const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const source=fs.readFileSync(require('node:path').join(__dirname,'../v2/assets/business-suite-i18n.js'),'utf8');
const locales=['or','hi','bn','ta','te','mr','gu'];
const required=['From date','To date','Apply date range','Clear date range','Current stock value at recorded cost','All recorded dates','Date range: ','All','stock value is current, not historical'];
test('business report controls have complete translations in all seven non-English locales',()=>{
 const start=source.indexOf('const reportUiTranslations={');
 assert.notEqual(start,-1,'report translation bundle must exist');
 const end=source.indexOf('\n};',start);
 assert.notEqual(end,-1,'report translation bundle must close');
 const bundle=source.slice(start,end);
 for(const locale of locales){
  const match=bundle.match(new RegExp('(?:^|\\n)'+locale+':\\{([^}]+)\\}'));
  assert.ok(match,'missing report translations for '+locale);
  for(const key of required)assert.ok(match[1].includes("'"+key.replace(/'/g,"\\'")+"'"),locale+' missing translation key '+key);
 }
});
