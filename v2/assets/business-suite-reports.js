(function(root,factory){const api=factory();if(typeof module==='object'&&module.exports)module.exports=api;root.SmartejBusinessReports=api})(typeof globalThis!=='undefined'?globalThis:this,function(){'use strict';
function validDate(value){if(typeof value!=='string'||!/^\\d{4}-\\d{2}-\\d{2}$/.test(value))return false;const [y,m,d]=value.split('-').map(Number),dt=new Date(Date.UTC(y,m-1,d));return dt.getUTCFullYear()===y&&dt.getUTCMonth()===m-1&&dt.getUTCDate()===d}
function summarize(data,from='',to=''){
 if(!data||typeof data!=='object')return{ok:false,error:'Report data is missing.'};
 if(from&&!validDate(from))return{ok:false,error:'Start date is invalid.'};
 if(to&&!validDate(to))return{ok:false,error:'End date is invalid.'};
 if(from&&to&&from>to)return{ok:false,error:'Start date must not be after end date.'};
 const inRange=date=>(!from||date>=from)&&(!to||date<=to);
 const invoices=Array.isArray(data.invoices)?data.invoices:[];
 const transactions=Array.isArray(data.transactions)?data.transactions:[];
 const stock=Array.isArray(data.stock)?data.stock:[];
 const selectedInvoices=invoices.filter(x=>validDate(x.date)&&inRange(x.date));
 const invoiceIds=new Set(invoices.filter(x=>x.transactionId!==undefined).map(x=>String(x.transactionId)));
 const selectedTransactions=transactions.filter(x=>validDate(x.date)&&inRange(x.date));
 const invoiceSales=selectedInvoices.reduce((sum,x)=>sum+Number(x.total||0),0);
 const otherIncome=selectedTransactions.filter(x=>x.type==='income'&&!invoiceIds.has(String(x.id))).reduce((sum,x)=>sum+Number(x.amount||0),0);
 const expenses=selectedTransactions.filter(x=>x.type==='expense').reduce((sum,x)=>sum+Number(x.amount||0),0);
 const stockValue=stock.reduce((sum,x)=>sum+Number(x.qty||0)*Number(x.cost||0),0);
 const totals=[invoiceSales,otherIncome,expenses,stockValue];
 if(!totals.every(Number.isFinite))return{ok:false,error:'Report totals exceed the supported range.'};
 const round=n=>Math.round((n+Number.EPSILON)*100)/100;
 return{ok:true,from,to,invoiceSales:round(invoiceSales),otherIncome:round(otherIncome),expenses:round(expenses),netRecorded:round(invoiceSales+otherIncome-expenses),stockValue:round(stockValue),invoiceCount:selectedInvoices.length,otherIncomeCount:selectedTransactions.filter(x=>x.type==='income'&&!invoiceIds.has(String(x.id))).length,expenseCount:selectedTransactions.filter(x=>x.type==='expense').length};
}
return{validDate,summarize};
});
