const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const product = await prisma.products.findFirst();
  const customer = await prisma.customers.findFirst();

  if (!product || !customer) {
    throw new Error('У базі немає товарів або клієнтів для перевірки');
  }

  //вставка запису в нову таблицю reviews(міграція 1)
  const newReview = await prisma.reviews.create({
    data: {
      product_id: product.product_id,
      customer_id: customer.customer_id,
      rating: 5,
      comment: 'Чудовий товар, повністю відповідає опису!',
    },
  });
  console.log('1. Створений відгук:', newReview);

  //перевірка таблиці products та нового поля is_available(міграція 2)
  const productWithReviews = await prisma.products.findUnique({
    where: { product_id: product.product_id },
    select: {
      product_id: true,
      name: true,
      price: true,
      is_available: true,
      reviews: true,
    },
  });
  console.log('2. Товар із полем is_available та відгуками:');
  console.log(JSON.stringify(productWithReviews, null, 2));

  //перевірка таблиці categories без стовпця description(міграція 3)
  const categories = await prisma.categories.findMany();
  console.log('3. Категорії після видалення description:', categories);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });