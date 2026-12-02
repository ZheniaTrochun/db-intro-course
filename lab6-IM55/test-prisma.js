const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  // Поліщук — review: додати або оновити відгук клієнта 1 на книгу 1
  await prisma.review.upsert({
    where: { book_id_customer_id: { book_id: 1, customer_id: 1 } },
    update: { rating: 5, comment: 'Чудова книга' },
    create: { book_id: 1, customer_id: 1, rating: 5, comment: 'Чудова книга' },
  });

  // Варенко — address.is_active
  console.log('Адреси (is_active):');
  console.log(await prisma.address.findMany({
    select: { id: true, city: true, street: true, is_active: true },
  }));

  // Поліщук — книги з відгуками
  console.log('Книги з відгуками:');
  console.log(JSON.stringify(await prisma.book.findMany({
    select: { id: true, title: true, review: { select: { rating: true, comment: true, customer_id: true } } },
  }), null, 2));

  // Сітковська — payment без note
  console.log('Платежі (стовпця note немає):');
  console.log(await prisma.payment.findMany());

  // Лобода — orders.order_date
  console.log('Замовлення (order_date):');
  console.log(await prisma.orders.findMany({
    select: { id: true, order_date: true, status: true },
  }));
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());