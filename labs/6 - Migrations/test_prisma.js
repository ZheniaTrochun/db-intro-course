const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const createdReview = await prisma.reviews.create({
    data: {
      rating: 5,
      comment: 'Чудовий ноутбук, швидка доставка!',
      product_id: 1,
      customer_id: 1,
    },
  });
  console.log('Додано новий відгук:');
  console.log(createdReview);

  const products = await prisma.products.findMany({
    where: { is_available: true },
    include: {
      brands: true,
      categories: true,
      reviews: true,
    },
    orderBy: { product_id: 'asc' },
  });
  console.log('\nДоступні товари та їх відгуки:');
  console.dir(products, { depth: null });
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(async () => { await prisma.$disconnect(); });
