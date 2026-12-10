const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  // 1. Проверка Миграции 2: новое поле is_active в player
  const activePlayers = await prisma.player.findMany({
    where: { is_active: true },
    select: { player_id: true, nickname: true, level: true, is_active: true },
    take: 3,
  });
  console.log('=== Active players (Migration 2: player.is_active) ===');
  console.table(activePlayers);

  const firstPlayer = activePlayers[0];
  const firstItem = await prisma.item.findFirst();

  if (!firstPlayer || !firstItem) {
    throw new Error('В таблицах player или item нет тестовых данных.');
  }

  // 2. Проверка Миграции 1: запись в новую таблицу item_review
  const newReview = await prisma.item_review.create({
    data: {
      item_id: firstItem.item_id,
      player_id: firstPlayer.player_id,
      rating: 5,
      comment: 'Отличный предмет, проверка миграции 1 через Prisma Client',
    },
    include: {
      player: { select: { nickname: true } },
      item: { select: { name: true } },
    },
  });
  console.log('\n=== Created item_review (Migration 1) ===');
  console.log(newReview);

  // 3. Проверка Миграции 3: player_inventory без acquired_date
  const inventory = await prisma.player_inventory.findMany({
    take: 3,
    include: {
      player: { select: { nickname: true } },
      item: { select: { name: true } },
    },
  });
  console.log('\n=== Player inventory without acquired_date (Migration 3) ===');
  console.log(inventory);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });