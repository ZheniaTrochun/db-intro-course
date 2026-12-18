// ЛР6. Перевірка схеми після міграцій за допомогою Prisma Client.
// Запуск: npm run check   (або node scripts/check.js)
// Перед запуском: npx prisma generate

const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

const day = (d) => (d ? d.toISOString().slice(0, 10) : null);

async function main() {
  const member = await prisma.member.findUnique({ where: { card_number: 'LB-1005' } });
  const book = await prisma.book.findUnique({ where: { isbn: '9786176791874' } });

  const created = await prisma.reservation.create({
    data: {
      member_id: member.member_id,
      book_id: book.book_id,
      expires_on: new Date('2027-01-08'),
    },
  });
  console.log('1. Створено бронювання:');
  console.log({ ...created, reserved_at: created.reserved_at.toISOString(), expires_on: day(created.expires_on) });

  const reservations = await prisma.reservation.findMany({
    include: {
      member: { select: { card_number: true, last_name: true } },
      book: { select: { title: true } },
    },
    orderBy: { reservation_id: 'asc' },
  });
  console.log('\n2. Усі бронювання з читачем і книгою:');
  console.table(reservations.map((r) => ({
    id: r.reservation_id,
    reader: `${r.member.last_name} (${r.member.card_number})`,
    book: r.book.title,
    status: r.status,
    expires_on: day(r.expires_on),
  })));

  await prisma.member.update({
    where: { card_number: 'LB-1003' },
    data: { email_notifications: false },
  });
  const members = await prisma.member.findMany({
    select: { card_number: true, last_name: true, email: true, email_notifications: true },
    orderBy: { card_number: 'asc' },
  });
  console.log('\n3. Читачі та нове поле email_notifications:');
  console.table(members);

  const one = await prisma.member.findFirst();
  console.log('\n4. Поля моделі member після міграцій:');
  console.log(Object.keys(one).join(', '));
  console.log('Поле address присутнє:', Object.prototype.hasOwnProperty.call(one, 'address'));

  const books = await prisma.book.findMany({
    select: {
      title: true,
      publisher: { select: { name: true } },
      _count: { select: { book_copy: true, reservation: true } },
    },
    orderBy: { title: 'asc' },
  });
  console.log('\n5. Книги: видавництво, кількість примірників і бронювань:');
  console.table(books.map((b) => ({
    title: b.title,
    publisher: b.publisher.name,
    copies: b._count.book_copy,
    reservations: b._count.reservation,
  })));
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
