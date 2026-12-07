const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
    await prisma.reviews.create({
        data: { reader_id: 1, book_id: 1, rating: 5, comment: 'Улюблена збірка' }
    });

    await prisma.reviews.create({
        data: { reader_id: 2, book_id: 1, rating: 4 }
    });

    await prisma.books.update({
        where: { book_id: 1 },
        data: { isbn: '9789660345461' }
    });

    const book = await prisma.books.findUnique({
        where: { book_id: 1 },
        select: {
            title: true,
            isbn: true,
            reviews: {
                select: { rating: true, comment: true, readers: { select: { last_name: true } } }
            }
        }
    });
    console.log(JSON.stringify(book, null, 2));

    try {
        await prisma.reviews.create({
            data: { reader_id: 1, book_id: 999, rating: 3 }
        });
    } catch (e) {
        console.log('Помилка:', e.code);
    }
}

main().finally(() => prisma.$disconnect());
