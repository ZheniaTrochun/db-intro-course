const assert = require('node:assert/strict');
const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();
const rollbackDemo = new Error('ROLLBACK_DEMO');
const demoDescription = 'Тестовий опис ЛР №6';

async function main() {
  const categories = await prisma.category.findMany({
    orderBy: { category_id: 'asc' },
    include: { details: true },
  });
  assert.deepEqual(categories.map((c) => [c.name, c.details?.description ?? null]), [
    ['Клавіатури', 'Клавіатури для роботи та ігор'],
    ['Миші', 'Комп’ютерні миші'],
    ['Аудіо', 'Навушники та колонки'],
    ['Аксесуари', 'Килимки та інші аксесуари'],
    ['Накопичувачі', null],
  ]);
  console.log('Перенесено описів без втрати даних: 4');

  const products = await prisma.product.findMany({ select: { is_active: true } });
  assert.equal(products.length, 7);
  assert(products.every((p) => p.is_active));
  console.log('Товарів із is_active = true: 7');

  const category_id = categories[4].category_id;
  const product = await prisma.product.findFirstOrThrow({
    where: { category_id }, orderBy: { product_id: 'asc' },
  });

  try {
    await prisma.$transaction(async (tx) => {
      await tx.category_details.create({ data: { category_id, description: demoDescription } });
      await tx.product.update({
        where: { product_id: product.product_id },
        data: { is_active: false },
      });
      const result = await tx.category.findUniqueOrThrow({
        where: { category_id }, include: { details: true },
      });
      const updated = await tx.product.findUniqueOrThrow({
        where: { product_id: product.product_id },
      });
      assert.equal(result.details?.description, demoDescription);
      assert.equal(updated.is_active, false);
      console.log('Створення і читання через Prisma Client: ' + result.name + ' — ' + result.details.description);
      console.log('Оновлення товару ' + updated.name + ': is_active = ' + updated.is_active);
      throw rollbackDemo;
    });
  } catch (error) {
    if (error !== rollbackDemo) throw error;
  }
  assert.equal(await prisma.category_details.findUnique({ where: { category_id } }), null);
  const restored = await prisma.product.findUniqueOrThrow({ where: { product_id: product.product_id } });
  assert.equal(restored.is_active, true);
  console.log('Тестові зміни відкотилися. Перевірка пройшла.');
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}).finally(() => prisma.$disconnect());
