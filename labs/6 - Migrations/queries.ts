import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import "dotenv/config";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

async function main() {
  await prisma.$connect();
  const result = await prisma.$queryRaw`SELECT * from driver`;
  console.log("Підключено:", result);
}

main()
  .catch((e) => {
    console.error("Помилка підключення:", e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());