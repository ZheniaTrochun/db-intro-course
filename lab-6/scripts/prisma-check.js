const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

async function main() {
  const customers = await prisma.customer.findMany({
    take: 5,
    orderBy: { customerId: "asc" }
  });

  console.log("Кількість знайдених клієнтів:", customers.length);

  if (customers.length > 0) {
    const reviews = await prisma.trainingReview.findMany({
      where: { customerId: customers[0].customerId },
      include: {
        customer: true,
        training: true
      }
    });

    console.log("Відгуки першого клієнта:", reviews);
  }

  console.log("Перевірка Prisma Client завершена.");
}

main()
  .catch((error) => {
    console.error("Помилка під час запиту до бази:", error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
