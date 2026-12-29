(function(root,factory){const api=factory();if(typeof module==='object'&&module.exports)module.exports=api;root.SmartejBusinessData=api})(typeof globalThis!=='undefined'?globalThis:this,function(){'use strict';
function unique(values){return new Set(values.map(v=>String(v).trim().toLocaleLowerCase())).size===values.length}
function validateBackupIntegrity(data){
  if(!data||typeof data!=='object')return{ok:false,error:'Backup data is missing.'};
  const invoices=Array.isArray(data.invoices)?data.invoices:[];
  const stock=Array.isArray(data.stock)?data.stock:[];
  const customers=Array.isArray(data.customers)?data.customers:[];
  const transactions=Array.isArray(data.transactions)?data.transactions:[];
  const movements=Array.isArray(data.movements)?data.movements:[];
  if(!unique(invoices.map(x=>x.no)))return{ok:false,error:'Backup contains duplicate invoice numbers.'};
  if(!unique(stock.filter(x=>typeof x.sku==='string'&&x.sku.trim()).map(x=>x.sku)))return{ok:false,error:'Backup contains duplicate stock SKUs.'};
  if(!unique(customers.filter(x=>typeof x.email==='string'&&x.email.trim()).map(x=>x.email)))return{ok:false,error:'Backup contains duplicate customer emails.'};
  if(new Set(movements.map(x=>String(x.id))).size!==movements.length)return{ok:false,error:'Backup contains duplicate stock movement IDs.'};
  const movementGroups=new Map();
  for(const movement of movements){
    if(movement.stockId===undefined)continue;
    const key=String(movement.stockId);
    movementGroups.set(key,(movementGroups.get(key)||0)+Number(movement.change||0));
  }
  for(const item of stock){
    const key=String(item.id);
    if(movementGroups.has(key)&&Math.abs(movementGroups.get(key)-Number(item.qty||0))>0.01)
      return{ok:false,error:'Backup stock quantities do not reconcile with movement history.'};
  }
  const stockIds=new Set(stock.map(x=>String(x.id)));
  for(const [stockId,net] of movementGroups){
    if(!stockIds.has(stockId)&&Math.abs(net)>0.01)
      return{ok:false,error:'Backup has movement history for a missing stock item.'};
  }
  const linked=invoices.filter(x=>x.transactionId!==undefined);
  for(const invoice of linked){
    const matches=transactions.filter(t=>String(t.id)===String(invoice.transactionId));
    if(matches.length!==1||matches[0].type!=='income'||Math.abs(matches[0].amount-invoice.total)>0.01)
      return{ok:false,error:'Backup contains mismatched invoice sales records.'};
  }
  return{ok:true};
}
return{validateBackupIntegrity};
});
