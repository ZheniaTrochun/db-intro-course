const assert = require('node:assert/strict');
const { PrismaClient } = require('@prisma/client');
if (!process.env.DATABASE_URL) throw new Error('Set DATABASE_URL');
const prisma = new PrismaClient();
const rollback = new Error('ROLLBACK_DEMO');
(async () => {
  try {
    for (const [table, count] of Object.entries({author:5, edition:6, authorship:6, copy:8, reader:6, loan:10, publisher:3, edition_review:0})) {
      assert.equal(await prisma[table].count(), count);
    }
    const editions = await prisma.edition.findMany({orderBy:{edition_id:'asc'}, include:{publisher:true}});
    assert.deepEqual(editions.map(e=>e.publisher?.name ?? null),
      ['Навчальна книга','Навчальна книга','Класика','Класика','Обрій',null]);
    console.log('PASS original row counts and all six publisher values preserved');
    assert.equal((await prisma.$queryRaw`SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name='edition' AND column_name='publisher_name'`).length, 0);
    console.log('PASS old publisher_name column removed');
    try {
      await prisma.$transaction(async tx => {
        await tx.reader.update({where:{reader_id:1}, data:{email:'olena@example.test'}});
        await tx.edition_review.create({data:{reader_id:1, edition_id:1, rating:5, note:'Зручне видання для читання.'}});
        const review = await tx.edition_review.findUnique({
          where:{reader_id_edition_id:{reader_id:1,edition_id:1}},
          include:{reader:true,edition:{include:{publisher:true}}}
        });
        assert.equal(review.rating,5);
        assert.equal(review.reader.email,'olena@example.test');
        assert.equal(review.edition.title,'Лісова пісня');
        assert.equal(review.edition.publisher.name,'Навчальна книга');
        console.log(JSON.stringify({reader:review.reader.given_name,email:review.reader.email,
          title:review.edition.title,publisher:review.edition.publisher.name,rating:review.rating,note:review.note},null,2));
        console.log('PASS Prisma Client INSERT, UPDATE and related SELECT');
        throw rollback;
      });
    } catch(e) { if(e!==rollback) throw e; }
    assert.equal(await prisma.edition_review.count(),0);
    assert.equal((await prisma.reader.findUnique({where:{reader_id:1}})).email,null);
    console.log('PASS demonstration rolled back; original data preserved');
    async function invalid(name, data, expectedCode) {
      let error;
      try { await prisma.$transaction(async tx=>{await tx.edition_review.create({data}); throw rollback;}); }
      catch(e) { error=e; }
      assert.ok(error && error!==rollback, name+' must be rejected');
      if(expectedCode) assert.equal(error.code,expectedCode);
      else assert.match(error.message,/review_rating_range/);
      console.log('PASS '+name);
    }
    await invalid('rating outside 1..5',{reader_id:1,edition_id:1,rating:6});
    await invalid('unknown reader FK',{reader_id:999,edition_id:1,rating:5},'P2003');
    let duplicate;
    try { await prisma.$transaction(async tx=>{
      await tx.edition_review.create({data:{reader_id:1,edition_id:1,rating:5}});
      await tx.edition_review.create({data:{reader_id:1,edition_id:1,rating:4}});
      throw rollback;
    }); } catch(e) { duplicate=e; }
    assert.equal(duplicate?.code,'P2002');
    console.log('PASS one review per reader and edition');
    assert.equal(await prisma.edition_review.count(),0);
    console.log('ALL PRISMA CHECKS PASSED');
  } finally { await prisma.$disconnect(); }
})().catch(e=>{console.error(e);process.exitCode=1;});
