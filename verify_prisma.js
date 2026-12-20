const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();

async function main() {
  const userId = 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11';   // ivan_dev
  const movieId = 'f47ac10b-58cc-4372-a567-0e02b2c3d479';  // Inception

  // 1. Вставка запису в нову таблицю review (Міграція 1)
  const createdReview = await prisma.review.create({
    data: {
      user_id: userId,
      movie_id: movieId,
      title: 'Шедевр наукової фантастики',
      body: 'Захопливий сюжет про багаторівневі сни, чудова операторська робота та саундтрек Ганса Ціммера.',
    },
  });

  console.log('1) Створено відгук у таблиці review:');
  console.log(
    JSON.stringify(
      createdReview,
      (_, value) => (typeof value === 'bigint' ? value.toString() : value),
      2
    )
  );

  // 2. Оновлення нового поля is_featured у таблиці movie (Міграція 2)
  const updatedMovie = await prisma.movie.update({
    where: { movie_id: movieId },
    data: { is_featured: true },
  });

  console.log('\n2) Оновлено поле is_featured для фільму:');
  console.log({
    movie_id: updatedMovie.movie_id,
    title: updatedMovie.title,
    release_year: updatedMovie.release_year,
    is_featured: updatedMovie.is_featured,
  });

  // 3. Вибірка рекомендованих фільмів разом із пов'язаними відгуками та авторами
  const featuredMovies = await prisma.movie.findMany({
    where: { is_featured: true },
    include: {
      review: {
        include: {
          user: {
            select: { username: true, email: true },
          },
        },
      },
    },
  });

  console.log('\n3) Рекомендовані фільми з відгуками (JOIN через Prisma Client):');
  console.log(
    JSON.stringify(
      featuredMovies,
      (_, value) => (typeof value === 'bigint' ? value.toString() : value),
      2
    )
  );
}

main()
  .catch((err) => {
    console.error('Помилка під час перевірки Prisma Client:', err);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
