const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

async function main() {
  const book = await prisma.books.findFirst({
    orderBy: { book_id: "asc" },
    select: { book_id: true, title: true, weight_grams: true },
  });

  const review = await prisma.reviews.create({
    data: {
      rating: 5,
      comment: "Чудова книга, швидко приїхала.",
      book_id: book.book_id,
      customer_id: 1,
    },
  });

  const withReviews = await prisma.books.findMany({
    where: { book_id: book.book_id },
    select: {
      book_id: true,
      title: true,
      weight_grams: true,
      reviews: {
        select: {
          review_id: true,
          rating: true,
          comment: true,
          customer_id: true,
        },
      },
    },
  });

  console.log(JSON.stringify({ reviewId: review.review_id, withReviews }, null, 2));
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
