// Перевірка змін схеми через Prisma Client (лабораторна №6).
// Запуск: node scripts/verify.js  (після `npx prisma migrate deploy` і `npx prisma generate`)
const { PrismaClient, Prisma } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
  // 1. Нова таблиця reviews: створюємо відгук (upsert — щоб скрипт можна було запускати повторно)
  const review = await prisma.reviews.upsert({
    where: { product_id_account_id: { product_id: 2, account_id: 1 } },
    update: { rating: 5, comment: 'Чудовий смартфон, швидка доставка' },
    create: { product_id: 2, account_id: 1, rating: 5, comment: 'Чудовий смартфон, швидка доставка' },
  });
  console.log('1) Створено/оновлено відгук:', review);

  // 2. Новий стовпець products.is_available: знімаємо ноутбук з продажу
  const laptop = await prisma.products.update({
    where: { product_id: 4 },
    data: { is_available: false },
    select: { product_id: true, model: true, is_available: true },
  });
  console.log('2) Оновлено is_available:', laptop);

  // 3. Запит зі зв'язками: товари з брендом, категорією та відгуками.
  //    Поля name у products більше немає — назву будуємо з бренду й моделі.
  const products = await prisma.products.findMany({
    orderBy: { product_id: 'asc' },
    include: {
      brands: { select: { name: true } },
      categories: { select: { name: true } },
      reviews: { select: { rating: true, comment: true } },
    },
  });
  console.log('3) Каталог після міграцій:');
  console.table(
    products.map((p) => ({
      id: p.product_id,
      title: `${p.brands.name} ${p.model}`,
      category: p.categories.name,
      price: p.price.toString(),
      is_available: p.is_available,
      reviews: p.reviews.length,
      has_name_field: 'name' in p,
    })),
  );

  // 4. Перевірка CHECK-обмеження з міграції: оцінка 6 має бути відхилена
  try {
    await prisma.reviews.create({ data: { product_id: 1, account_id: 2, rating: 6 } });
    console.log('4) ПОМИЛКА: оцінку 6 збережено');
  } catch (e) {
    const code = e instanceof Prisma.PrismaClientKnownRequestError ? e.code : e.constructor.name;
    console.log('4) Оцінку 6 відхилено базою, як і очікувалось:', code);
  }

  // Повертаємо ноутбук у продаж, щоб скрипт можна було запускати повторно
  await prisma.products.update({ where: { product_id: 4 }, data: { is_available: true } });
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
