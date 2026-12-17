import "dotenv/config";
import { Pool } from "pg";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/prisma/index.js";

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const adapter = new PrismaPg(pool);
const prisma = new PrismaClient({ adapter });

async function main() {
  const order = await prisma.orders.findFirst();
  if (!order) {
    console.log("No orders found");
    return;
  }

  await prisma.comments.create({
    data: {
      order_id: order.order_id,
      rating: 5,
      text: "Great!",
    },
  });

  const ordersWithComments = await prisma.orders.findMany({
    include: { comments: true },
  });
  console.dir(ordersWithComments, { depth: null });
}

main()
  .finally(async () => {
    await prisma.$disconnect();
    await pool.end();
  });
