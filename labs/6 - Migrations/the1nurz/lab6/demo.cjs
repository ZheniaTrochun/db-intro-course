const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient();
const demoBook = { book_id: -600, title: 'Демонстраційна книга' };
const isbn = '9780000000002';

async function main() {
  const result = await prisma.$transaction(async (tx) => {
    const book = await tx.book.upsert({
      where: { book_id: demoBook.book_id },
      create: demoBook,
      update: {},
    });

    if (book.title !== demoBook.title) {
      throw new Error('ID -600 уже належить іншій книзі.');
    }

    const entry = { book_id: book.book_id, isbn };
    const where = { book_id_isbn: entry };

    await tx.book_isbn.upsert({ where, create: entry, update: {} });

    return tx.book_isbn.findUniqueOrThrow({
      where,
      include: { book: { select: { book_id: true, title: true } } },
    });
  });

  console.log(JSON.stringify(result, null, 2));
}

main()
  .catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
