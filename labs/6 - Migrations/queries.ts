import "dotenv/config";
import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

async function main() {

  const driversWithDocs = await prisma.driver.findMany({
    select: {
      driver_id: true,
      first_name: true,
      last_name: true,
      driver_document: {
        select: { document_type: true, expires_at: true },
      },
    },
  });
  console.log("Водії з документами:", JSON.stringify(driversWithDocs, null, 2));

  const expiring2027 = await prisma.driver_document.findMany({
    where: {
      expires_at: {
        gte: new Date("2027-01-01"),
        lt: new Date("2028-01-01"),
      },
    },
  });
  console.log("документи, які закінчуються в 2027:", expiring2027);

  
  const blockedPassengers = await prisma.passenger.findMany({
    where: { isBlocked: true },
    select: { passenger_id: true, first_name: true, isBlocked: true },
  });
  console.log("Заблоковані пасажири:", blockedPassengers);

  const activePassengers = await prisma.passenger.count({
    where: { isBlocked: false },
  });
  console.log("Кількість активних пасажирів:", activePassengers);
}

main()
  .catch((e) => {
    console.error("Помилка виконання запитів:", e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());