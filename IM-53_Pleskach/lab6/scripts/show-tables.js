// ЛР6. Перегляд нової таблиці та історії міграцій через Prisma Client
// (замість Prisma Studio).
// Запуск: npm run show   (або node scripts/show-tables.js)

const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const reservations = await prisma.reservation.findMany({
    orderBy: { reservation_id: 'asc' },
  });
  console.log('Таблиця reservation:');
  console.table(reservations.map((r) => ({
    reservation_id: r.reservation_id,
    member_id: r.member_id,
    book_id: r.book_id,
    reserved_at: r.reserved_at.toISOString(),
    expires_on: r.expires_on.toISOString().slice(0, 10),
    status: r.status,
  })));

  const history = await prisma.$queryRaw`
    SELECT migration_name, finished_at, applied_steps_count
    FROM _prisma_migrations
    ORDER BY started_at`;
  console.log('\nІсторія міграцій (_prisma_migrations):');
  console.table(history.map((m) => ({
    migration_name: m.migration_name,
    finished_at: m.finished_at ? m.finished_at.toISOString() : null,
    applied_steps_count: m.applied_steps_count,
  })));
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
