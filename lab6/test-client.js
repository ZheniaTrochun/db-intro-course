// Лабораторна 6: перевірка схеми через Prisma Client.
// Запускати з папки lab6 після всіх міграцій: node test-client.js
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

function show(title, value) {
  console.log('\n=== ' + title + ' ===');
  console.log(JSON.stringify(value, null, 2));
}

async function main() {
  // 1. нова таблиця review: додаємо відгук до першого завершеного сеансу
  const session = await prisma.gaming_session.findFirst({
    where: { ended_at: { not: null } },
    orderBy: { session_id: 'asc' },
  });

  const review = await prisma.review.upsert({
    where: { session_id: session.session_id },
    update: { rating: 5, comment: 'Все чудово!' },
    create: { session_id: session.session_id, rating: 5, comment: 'Все чудово!' },
  });
  show('Створений відгук (таблиця review)', review);

  // 2. вибираємо сеанси з відгуками разом з клієнтом (зв'язок gaming_session - review)
  const reviewed = await prisma.gaming_session.findMany({
    where: { review: { isNot: null } },
    include: { review: true, client: true },
  });
  show(
    'Сеанси з відгуками',
    reviewed.map((s) => ({
      session_id: s.session_id,
      client: s.client.last_name + ' ' + s.client.first_name,
      rating: s.review.rating,
      comment: s.review.comment,
    }))
  );

  // 3. змінена таблиця client: нове поле is_vip
  await prisma.client.update({
    where: { phone: '+380501112233' },
    data: { is_vip: true },
  });
  const vips = await prisma.client.findMany({
    where: { is_vip: true },
    select: { client_id: true, last_name: true, first_name: true, is_vip: true },
  });
  show('VIP-клієнти (нове поле client.is_vip)', vips);

  // 4. таблиця zone після видалення стовпця description
  const zones = await prisma.zone.findMany({
    select: { zone_id: true, name: true, cpu: true, gpu: true, ram_gb: true },
    orderBy: { zone_id: 'asc' },
  });
  show('Зони (стовпця description більше немає)', zones);
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
