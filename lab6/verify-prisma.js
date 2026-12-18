require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const client = await prisma.client.upsert({
    where: { email: 'm.bondarenko@cinema-ua.com' },
    update: { is_vip: true },
    create: {
      last_name: 'Бондаренко',
      first_name: 'Максим',
      middle_name: 'Ігорович',
      email: 'm.bondarenko@cinema-ua.com',
      phone: '+380679876543',
      is_vip: true,
    },
  });

  const hallType = await prisma.hall_type.upsert({
    where: { type_name: 'Dolby Atmos 3D' },
    update: {},
    create: {
      type_name: 'Dolby Atmos 3D',
      description: 'Об’ємний звук Dolby Atmos та лазерна проєкція',
    },
  });

  const hall = await prisma.hall.upsert({
    where: { hallnumber: 'Червоний зал №2' },
    update: {},
    create: {
      hall_type_id: hallType.hall_type_id,
      hallnumber: 'Червоний зал №2',
      totalseats: 96,
    },
  });

  const seat = await prisma.seat.upsert({
    where: {
      hallid_rownumber_seatnumber: {
        hallid: hall.hallid,
        rownumber: 7,
        seatnumber: 12,
      },
    },
    update: {},
    create: {
      hallid: hall.hallid,
      rownumber: 7,
      seatnumber: 12,
    },
  });

  let movie = await prisma.movie.findFirst({ where: { title: 'Інтерстеллар' } });
  if (!movie) {
    movie = await prisma.movie.create({
      data: {
        title: 'Інтерстеллар',
        genre: 'Наукова фантастика / Драма',
        releaseyear: 2014,
        baseprice: 250.0,
      },
    });
  }

  let order = await prisma.ORDER.findFirst({ where: { clientid: client.clientid } });
  if (!order) {
    order = await prisma.ORDER.create({
      data: { clientid: client.clientid },
    });
  }

  const showtime = new Date('2026-12-12T19:45:00.000Z');
  const ticket = await prisma.ticket.upsert({
    where: {
      seatid_showtime: {
        seatid: seat.seatid,
        showtime,
      },
    },
    update: {},
    create: {
      orderid: order.orderid,
      movieid: movie.movieid,
      seatid: seat.seatid,
      showtime,
    },
  });

  const review = await prisma.screening_review.upsert({
    where: { ticketid: ticket.ticketid },
    update: {
      rating: 5,
      comment: 'Неймовірний саундтрек у залі Dolby Atmos та зручний 7-й ряд',
    },
    create: {
      ticketid: ticket.ticketid,
      rating: 5,
      comment: 'Неймовірний саундтрек у залі Dolby Atmos та зручний 7-й ряд',
    },
  });

  console.log('\n[1] Доданий відгук на сеанс (screening_review):');
  console.dir(review, { depth: null });

  const vipSummary = await prisma.client.findMany({
    where: { is_vip: true },
    select: {
      clientid: true,
      last_name: true,
      first_name: true,
      email: true,
      is_vip: true,
      _count: { select: { ORDER: true } },
    },
  });

  console.log('\n[2] VIP-клієнти кінотеатру (поле client.is_vip):');
  console.dir(vipSummary, { depth: null });

  const hallSeats = await prisma.seat.findMany({
    where: { hallid: hall.hallid },
    include: {
      hall: { select: { hallnumber: true, hall_type: { select: { type_name: true } } } },
    },
  });

  console.log('\n[3] Актуальна структура місць у залі (без поля seattype):');
  console.dir(hallSeats, { depth: null });
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });