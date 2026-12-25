const assert=require('node:assert/strict'), fs=require('node:fs'),vm=require('node:vm');
const box=vm.createContext({});
vm.runInContext(fs.readFileSync('server/runtime/main.js','utf8')+'\nObject.assign(this,{legalAccepted,legalNewest,acceptLegal,buyGems});this.packs=lifeData.packs;',box);
const data=new Map(),user='user-a';
const nk={storageRead:ks=>ks.map(k=>data.get([k.collection,k.key,k.userId].join('/'))).filter(Boolean),storageWrite:rs=>rs.forEach(r=>data.set([r.collection,r.key,r.userId].join('/'),r))};
const ctx={userId:user,env:{MODE:'sandbox'}};
assert.equal(box.legalAccepted(ctx,nk),false);
for(const [terms,privacy] of [['2026-12-24','2026-12-23-2'],['2026-12-23-2',''],[true,true]])assert.equal(JSON.parse(box.acceptLegal(ctx,null,nk,JSON.stringify({protocol:1,terms,privacy}))).code,'INVALID');
assert.equal(JSON.parse(box.acceptLegal(ctx,null,nk,JSON.stringify({protocol:1,terms:'2026-12-23-2',privacy:'2026-12-23-2'}))).code,'OK');
assert.equal(box.legalAccepted(ctx,nk),true);
// The older notice still opens the game, but not the leaderboards. A newer yes is never taken back by an older app.
const legal=(v)=>JSON.parse(box.acceptLegal(ctx,null,nk,JSON.stringify({protocol:1,terms:v,privacy:v}))).code;
assert.equal(box.legalNewest(ctx,nk),false);
assert.equal(JSON.parse(box.acceptLegal(ctx,null,nk,JSON.stringify({protocol:1,terms:'2026-12-25',privacy:'2026-12-23-2'}))).code,'INVALID');
assert.equal(legal('2026-12-25'),'OK');assert.equal(box.legalNewest(ctx,nk),true);
assert.equal(legal('2026-12-23-2'),'OK');assert.equal(box.legalNewest(ctx,nk),true);assert.equal(box.legalAccepted(ctx,nk),true);
const pack=box.packs[0],say=(code)=>({code});
const purchase={productId:pack.sku,transactionId:'test',userId:user,store:'APPLE_APP_STORE',environment:'SANDBOX',refundTime:0};
let proof={...purchase};
nk.purchaseValidateApple=()=>({validatedPurchases:[proof]});
ctx.env.APPLE_IAP_SECRET='test';
for(const invalid of [{environment:'PRODUCTION'},{environment:'UNKNOWN'},{userId:'other'},{store:'GOOGLE_PLAY_STORE'},{refundTime:1}]){
 proof={...purchase,...invalid};
 assert.equal(box.buyGems(ctx,{warn(){}},nk,{gems:0},{version:'1'},{platform:'apple',receipt:'proof'},say).code,'RECEIPT');
}
assert.equal(box.buyGems(ctx,{warn(){}},nk,{gems:0},{version:'1'},{platform:'test',sku:pack.sku},say).code,'SETUP');
console.log('PASS security: versioned terms without an age demand, sandbox-only purchases, correct owner/store, refunded and local test receipts refused');
