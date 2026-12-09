// test_client.js
// Запуск: npx tsx test_client.js [--cleanup]
import "dotenv/config";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/prisma/client";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });
const id = Date.now().toString().slice(-6);

async function main() {
  const owner = await prisma.property_owner.create({
    data: {
      last_name: "Коваленко",
      first_name: "Олег",
      phone_number: `+38050${id}`,
      passport_data: `AA${id}`,
    },
  });

  const realtor = await prisma.realtor.create({
    data: {
      last_name: "Мельник",
      first_name: "Ірина",
      phone_number: `+38067${id}`,
      commission_rate: "5.50",
    },
  });

  const tenant = await prisma.tenant.create({
    data: {
      last_name: "Шевченко",
      first_name: "Андрій",
      phone_number: `+38093${id}`,
    },
  });

  const property = await prisma.property.create({
    data: {
      owner_id: owner.owner_id,
      city: "Житомир",
      street: "Київська",
      building_number: "12",
      area_sq_m: 54.7,
    },
  });

  await prisma.application.create({
    data: {
      tenant_id: tenant.tenant_id,
      property_id: property.property_id,
      submission_date: new Date("2026-12-01"),
      status: "pending",
    },
  });

  await prisma.lease_agreement.create({
    data: {
      property_id: property.property_id,
      tenant_id: tenant.tenant_id,
      realtor_id: realtor.realtor_id,
      start_date: new Date("2027-01-01"),
      end_date: new Date("2027-12-31"),
      rental_amount: "12000.50",
    },
  });

  await prisma.property_review.create({
    data: {
      property_id: property.property_id,
      tenant_id: tenant.tenant_id,
      rating: 5,
      comment: "Чудова квартира!",
    },
  });

  const data = await prisma.property.findMany({
    where: { property_id: property.property_id },
    include: {
      property_owner: true,
      application: true,
      lease_agreement: true,
      property_review: true,
    },
  });
  console.dir(data, { depth: null });

  if (process.argv.includes("--cleanup")) {
    await prisma.property_review.deleteMany({ where: { property_id: property.property_id } });
    await prisma.lease_agreement.deleteMany({ where: { property_id: property.property_id } });
    await prisma.application.deleteMany({ where: { property_id: property.property_id } });
    await prisma.property.delete({ where: { property_id: property.property_id } });
    await prisma.tenant.delete({ where: { tenant_id: tenant.tenant_id } });
    await prisma.realtor.delete({ where: { realtor_id: realtor.realtor_id } });
    await prisma.property_owner.delete({ where: { owner_id: owner.owner_id } });
    console.log("Тестові дані видалено");
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());