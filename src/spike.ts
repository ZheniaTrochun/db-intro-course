import 'dotenv/config';
import { db } from './prisma/db';

async function step(name: string, fn: () => Promise<unknown>) {
  try { console.log(`[${name}] OK`, JSON.stringify(await fn())?.slice(0, 300)); }
  catch (e) { console.log(`[${name}] ERR`, (e as Error).message.slice(0, 200)); }
}

async function main() {
  const plan = () => (db as any).raw.sql`SELECT COUNT(*)::int AS n, 'x' AS t FROM venue WHERE status = ${'approved'}`;
  await step('query await', async () => await (db as any).query(plan()));
  await step('query toArray', async () => await (db as any).query(plan()).toArray());
  await step('query for-await', async () => {
    const out: unknown[] = [];
    for await (const row of (db as any).query(plan())) out.push(row);
    return out;
  });
  await step('execute', async () => await (db as any).execute(plan()));
  await step('tx.query forupdate', () => db.transaction(async (tx: any) =>
    await tx.query(tx.raw.sql`SELECT venue_id FROM venue WHERE venue_id = ${1} FOR UPDATE`).toArray()));
  await step('count via groupBy/aggregate', async () =>
    await (db.orm.public.Venue as any).where({ status: 'approved' }).aggregate((a: any) => ({ n: a.count() })));
  await step('chained include', async () =>
    await (db.orm.public.Venue as any).where({ venueId: 1 }).include('menuItems').include('workingHours').first());
  await step('where date cmp', async () =>
    await (db.orm.public.Review as any).where((r: any) => r.createdAt.gt(new Date('2026-03-10'))).limit(1).all());
}
main().catch((e) => console.dir(e, { depth: 2 })).finally(() => process.exit(0));