require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const unit = await prisma.unit.upsert({
    where: { unitname: 'кг' },
    update: {},
    create: { unitname: 'кг' },
  });

  await prisma.category.create({
    data: { name: 'Борошно', unitid: unit.unitid },
  });

  const categories = await prisma.category.findMany({
    include: { unit: true },
  });
  console.log(JSON.stringify(categories, null, 2));
}

main().catch(console.error).finally(() => prisma.$disconnect());