const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
  await prisma.review.upsert({
    where: { customer_id_film_id: { customer_id: 1, film_id: 1 } },
    update: { rating: 5, comment: 'Чудовий фільм' },
    create: { customer_id: 1, film_id: 1, rating: 5, comment: 'Чудовий фільм' },
  });

  await prisma.review.upsert({
    where: { customer_id_film_id: { customer_id: 3, film_id: 1 } },
    update: { rating: 4, comment: null },
    create: { customer_id: 3, film_id: 1, rating: 4 },
  });

  await prisma.film.update({
    where: { film_id: 7 },
    data: { is_active: false },
  });

  const film = await prisma.film.findUnique({
    where: { film_id: 1 },
    select: {
      title: true,
      is_active: true,
      review: {
        orderBy: { review_id: 'asc' },
        select: {
          rating: true,
          comment: true,
          customer: { select: { last_name: true } },
        },
      },
    },
  });
  console.log('Фільм із відгуками:');
  console.log(JSON.stringify(film, null, 2));

  const inactive = await prisma.film.findMany({
    where: { is_active: false },
    select: { film_id: true, title: true },
  });
  console.log('Неактивні фільми:', inactive);

  const director = await prisma.director.findFirst({ orderBy: { director_id: 'asc' } });
  console.log('Режисер без birth_year:', director);

  try {
    await prisma.review.create({ data: { customer_id: 2, film_id: 3, rating: 10 } });
    console.log('ПОМИЛКА: оцінку 10 прийнято');
  } catch (error) {
    console.log('Оцінку 10 відхилено базою:', error.message.includes('review_rating_check'));
  }
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
