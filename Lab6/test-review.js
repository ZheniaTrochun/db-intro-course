require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const ingredients = await prisma.ingredient.findMany({
    include: { reviews: true },
  });
  console.log(JSON.stringify(ingredients, null, 2));
}

main().finally(() => prisma.$disconnect());