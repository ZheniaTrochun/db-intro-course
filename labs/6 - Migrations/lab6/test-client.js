// Перевірка міграцій через Prisma
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  // 1. Знайти клієнта за електронною поштою і товар за кодом.
  const customer = await prisma.customer.findUniqueOrThrow({
    where: { email: 'oleksandr.o@example.com' }
  });
  const product = await prisma.product.findUniqueOrThrow({
    where: { sku: 'PU-003' }
  });

  // Додати «Шен Цзінмай» до обраного й перевірити запис
  const item = { customer_id: customer.customer_id, product_id: product.product_id };
  await prisma.wishlistItem.upsert({
    where: { customer_id_product_id: item },
    create: item,
    update: {}
  });

  const wishlist = await prisma.wishlistItem.findMany({
    where: item,
    include: { customer: true, product: true }
  });
  console.log('1. Обрані товари (wishlist_items)');
  for (const row of wishlist) {
    console.log(row.customer.full_name, row.product.sku, row.product.name);
    console.log('customer_id =', row.customer_id, 'product_id =', row.product_id);
  }

  // 3 Зняти Шен Улян з продажу й повернути початкове значення
  await prisma.$transaction(async (db) => {
    const where = { sku: 'PU-008' };
    const tea = await db.product.findUniqueOrThrow({ where });
    await db.product.update({ where, data: { is_active: false } });
    const hidden = await db.product.findUniqueOrThrow({ where });
    const restored = await db.product.update({ where, data: { is_active: tea.is_active } });
    console.log('\n2. Доступність товару (products.is_active)');
    console.log(tea.sku, tea.name);
    console.log('До зміни:', tea.is_active);
    console.log('Після зміни:', hidden.is_active);
    console.log('Після відновлення:', restored.is_active);
  });

  // 4 Перевірити чи залишилося поле phone у таблиці клієнтів
  const columns = await prisma.$queryRaw`
    SELECT column_name
    FROM information_schema.columns
    WHERE table_schema = current_schema() AND table_name = 'customers'
    ORDER BY ordinal_position
  `;
  const fields = columns.map(row => row.column_name);
  console.log('\n3. Поля таблиці customers');
  console.log(fields.join(', '));
  console.log('Поле phone існує:', fields.includes('phone'));
}

main()
  .catch(error => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
