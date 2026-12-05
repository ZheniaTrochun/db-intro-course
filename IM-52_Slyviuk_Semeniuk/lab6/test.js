const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  // Міграція add_trainer_review: вставляємо відгук і читаємо тренерів разом з відгуками
  await prisma.trainer_review.create({
    data: { trainer_id: 1, client_id: 1, rating: 5, comment: 'Чудове заняття з йоги!' },
  });

  const trainers = await prisma.trainer.findMany({
    include: { trainerReviews: true },
  });
  console.log(JSON.stringify(trainers, null, 2));

  // Міграція add_client_is_active: у всіх клієнтів true за замовчуванням, одного деактивуємо
  await prisma.client.update({ where: { client_id: 4 }, data: { is_active: false } });

  const clients = await prisma.client.findMany({
    select: { client_id: true, first_name: true, last_name: true, is_active: true },
  });
  console.table(clients);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());