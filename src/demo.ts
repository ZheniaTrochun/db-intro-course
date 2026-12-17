import { db } from './prisma/db';
import { closeSql } from './shared/sql';
import { runVenuesDemo } from './venues/demo';
import { runReviewsDemo } from './reviews/demo';
import { runBusinessDemo } from './business/demo';

async function main() {
  for (const [name, run] of [
    ['Venues and moderation', runVenuesDemo],
    ['Reviews and comments', runReviewsDemo],
    ['Owners, promotions, accounts', runBusinessDemo],
  ] as const) {
    console.log(`\n=== ${name} ===`);
    await run();
  }
}

main()
  .catch((e) => { console.error(e); process.exitCode = 1; })
  .finally(async () => { await closeSql(); await db.close(); });