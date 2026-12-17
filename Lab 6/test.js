const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const createdComment = await prisma.dealComment.create({
    data: {
      comment: 'Клієнт погодив комерційну пропозицію та очікує договір.',
      deal_id: 3
    }
  });
  console.log('Створений коментар:', createdComment);

  const dealsWithComments = await prisma.deals.findMany({
    where: { id: 3 },
    include: {
      clients: {
        include: { companies: true }
      },
      comments: true
    }
  });
  console.log('Угода з коментарями:', JSON.stringify(dealsWithComments, null, 2));
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
