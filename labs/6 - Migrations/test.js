// Лабораторна робота 6: перевірка міграції add-trailers через Prisma Client
// Автор: Даша
// Запуск (з папки lab-6): node test.js

// Читаємо DATABASE_URL з файлу .env (якщо встановлено пакет dotenv)
try { require('dotenv').config(); } catch (e) { /* Prisma прочитає .env сама */ }

const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  // 1. Знаходимо фільм, до якого додамо трейлер
  const movie = await prisma.movies.findFirst({
    where: { title: 'Інтерстеллар' },
  });
  if (!movie) {
    throw new Error('Фільм "Інтерстеллар" не знайдено: перевірте, що база заповнена lab-2/02_seed.sql');
  }

  // 2. Вставляємо рядок у нову таблицю trailers
  const trailer = await prisma.trailers.create({
    data: {
      movie_id: movie.movie_id,
      url: 'https://example.com/trailers/interstellar',
      duration_sec: 150,
    },
  });
  console.log('Додано трейлер:');
  console.log(trailer);

  // 3. Читаємо фільми разом з їхніми трейлерами (зв'язок 1:N через Prisma)
  const movies = await prisma.movies.findMany({
    select: {
      movie_id: true,
      title: true,
      trailers: { select: { trailer_id: true, url: true, duration_sec: true } },
    },
    orderBy: { movie_id: 'asc' },
  });
  console.log('\nФільми з трейлерами:');
  console.log(JSON.stringify(movies, null, 2));
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
