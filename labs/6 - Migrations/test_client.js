import { PrismaClient } from "../generated/prisma/client.js";
import { PrismaPg } from "@prisma/adapter-pg";
import pg from "pg";

const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter: new PrismaPg(pool) });

console.log("Файл завантажився")

async function main() {
  const kyiv = await prisma.city.upsert({
    where: { city_name: "Kyiv" },
    update: {},
    create: { city_name: "Kyiv" },
  });

  const statusActive = await prisma.application_status.upsert({
    where: { status_name: "APPROVED" },
    update: {},
    create: { status_name: "APPROVED" },
  });

  const owner = await prisma.new_property_owner.upsert({
    where: { phone_number: "+380501112233" },
    update: {},
    create: {
      phone_number: "+380501112233",
      passport_data: "AA123456",
      last_name: "Kovalenko",
      first_name: "Oleh",
      middle_name: "Ivanovych",
    },
  });

  const tenant = await prisma.new_tenant.upsert({
    where: { phone_number: "+380679998877" },
    update: {},
    create: {
      phone_number: "+380679998877",
      last_name: "Shevchenko",
      first_name: "Iryna",
      middle_name: "Petrenko",
    },
  });

  const property = await prisma.new_property.upsert({
    where: {
      city_id_street_building_number_apartment_number: {
        city_id: kyiv.city_id,
        street: "Khreshchatyk",
        building_number: "24",
        apartment_number: "10",
      },
    },
    update: {},
    create: {
      owner_id: owner.owner_id,
      city_id: kyiv.city_id,
      street: "Khreshchatyk",
      building_number: "24",
      apartment_number: "10",
    },
  });

  await prisma.new_lease_agreement.create({
    data: {
      property_id: property.property_id,
      tenant_id: tenant.tenant_id,
      start_date: new Date("2026-01-01"),
      end_date: new Date("2026-12-31"),
      rental_amount: "25000.00",
    },
  });

  await prisma.new_application.create({
    data: {
      tenant_id: tenant.tenant_id,
      property_id: property.property_id,
      submission_date: new Date("2025-12-20"),
      status_id: statusActive.status_id,
    },
  });

  const review = await prisma.property_review.create({
    data: {
      property_id: property.property_id,
      tenant_id: tenant.tenant_id,
      rating: 5,
      comment: "Great apartment in the center!",
    },
  });

  console.log("Seed completed. Created review:", review);
}

main()
  .catch((err) => {
    console.error("Seed error:", err);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
    await pool.end();
  });