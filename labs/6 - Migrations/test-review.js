require("dotenv").config();

const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

async function main() {
  const client = await prisma.client.findFirst({
    orderBy: { clientid: "asc" },
  });

  const movie = await prisma.movie.findFirst({
    orderBy: { movieid: "asc" },
  });

  if (!client || !movie) {
    throw new Error(
      "У CLIENT та MOVIE мають бути тестові записи з лабораторної роботи 5."
    );
  }

  const review = await prisma.movieReview.upsert({
    where: {
      clientid_movieid: {
        clientid: client.clientid,
        movieid: movie.movieid,
      },
    },
    create: {
      clientid: client.clientid,
      movieid: movie.movieid,
      rating: 5,
      comment: "Тестовий відгук для перевірки Prisma Client.",
    },
    update: {
      rating: 5,
      comment: "Тестовий відгук для перевірки Prisma Client.",
    },
    include: {
      client: { select: { fullname: true } },
      movie: { select: { title: true } },
    },
  });

  console.log("Збережений відгук:");
  console.log({
    reviewid: review.reviewid,
    movie: review.movie.title,
    client: review.client.fullname,
    rating: review.rating,
    comment: review.comment,
    reviewdate: review.reviewdate,
  });

  const reviews = await prisma.movieReview.findMany({
    include: {
      client: { select: { fullname: true } },
      movie: { select: { title: true } },
    },
    orderBy: { reviewid: "asc" },
  });

  console.log("\nУсі відгуки:");
  console.dir(reviews, { depth: null });
}

main()
  .catch((error) => {
    console.error("Помилка під час перевірки Prisma Client:");
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
