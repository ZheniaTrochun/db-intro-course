const fs=require('node:fs');
const path=require('node:path');
const assert=require('node:assert/strict');
const {Client}=require('../db-lab2-library/node_modules/pg');
if(!process.env.DATABASE_URL) throw new Error('Set DATABASE_URL');
(async()=>{
 const db=new Client({connectionString:process.env.DATABASE_URL}); await db.connect();
 const results={};
 try {
  for(const file of fs.readdirSync(path.join(__dirname,'queries')).filter(f=>f.endsWith('.sql')).sort()) {
   results[file]=(await db.query(fs.readFileSync(path.join(__dirname,'queries',file),'utf8'))).rows;
  }
  const a=results['A1_summary.sql'][0];
  assert.deepEqual(Object.fromEntries(Object.entries(a).map(([k,v])=>[k,Number(v)])),
   {total:10,returned:8,active:2,total_days:91,avg_days:11.375,min_days:0,max_days:17});
  assert.deepEqual(results['A2_months.sql'],[{month:'2026-09',loans:'5'},{month:'2026-10',loans:'5'}]);
  assert.deepEqual(results['A3_active_readers.sql'],[{reader_id:1,loans:'4'},{reader_id:2,loans:'2'},{reader_id:3,loans:'2'}]);
  assert.deepEqual(results['A4_edition_popularity.sql'].map(r=>[r.edition_id,Number(r.loans)]),[[1,5],[2,1],[3,1],[4,1],[5,1],[6,1]]);
  assert.deepEqual(results['J1_inner.sql'].map(r=>[r.loan_id,r.reader_id,r.inventory_number]),
   [[1,1,101],[2,2,101],[3,1,102],[4,3,201],[5,4,301],[6,2,401],[7,3,501],[8,1,101],[9,1,102],[10,5,601]]);
  assert.deepEqual(results['J2_left.sql'].map(r=>Number(r.loans)),[4,2,2,1,1,0]);
  assert.deepEqual(results['J3_cross.sql'].map(r=>[r.reader_id,r.month,Number(r.loans)]),
   [[1,'2026-09',2],[1,'2026-10',2],[2,'2026-09',1],[2,'2026-10',1],[3,'2026-09',1],[3,'2026-10',1],
    [4,'2026-09',1],[4,'2026-10',0],[5,'2026-09',0],[5,'2026-10',1],[6,'2026-09',0],[6,'2026-10',0]]);
  assert.deepEqual(results['S1_where.sql'],[{inventory_number:202}]);
  assert.deepEqual(results['S2_select.sql'].map(r=>Number(r.copies)),[2,2,1,1,1,1]);
  assert.deepEqual(results['S3_having.sql'],results['A3_active_readers.sql']);
  console.log(JSON.stringify(results,null,2));
  console.log('PASS: 10 queries match independently calculated results');
 } finally {await db.end();}
})().catch(e=>{console.error(e);process.exitCode=1;});
