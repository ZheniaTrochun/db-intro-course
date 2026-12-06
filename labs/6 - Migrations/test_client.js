// test_client.js
async function main() {
  await import("dotenv/config");

  // tsx у CommonJS-режимі кладе експорти в .default, тому підтримуємо обидва варіанти
  const unwrap = (mod) => (mod && mod.default && !mod.PrismaClient && !mod.PrismaPg ? mod.default : mod);

  const { PrismaPg } = unwrap(await import("@prisma/adapter-pg"));
  const { PrismaClient } = unwrap(await import("./generated/prisma/client"));

  const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
  const prisma = new PrismaClient({ adapter });

  const suffix = Date.now().toString().slice(-8);


  async function expectFail(label, fn) {
    try {
      await fn();
      console.log(`⚠️  ${label}: запис ПРИЙНЯТО (обмеження не спрацювало)`);
    } catch (e) {
      const msg = String(e.message).trim().split("\n").pop();
      console.log(`✅ ${label}: відхилено -> ${msg}`);
    }
  }

  try {
    // --- 1. INSERT ---
    const owner = await prisma.property_owner.create({
      data: {
        last_name: "Коваленко",
        first_name: "Олег",
        middle_name: "Іванович",
        phone_number: `+38050${suffix}`,
        passport_data: `AA${suffix}`,
      },
    });

    const realtor = await prisma.realtor.create({
      data: {
        last_name: "Мельник",
        first_name: "Ірина",
        phone_number: `+38067${suffix}`,
        commission_rate: "5.50",
      },
    });

    const tenant = await prisma.tenant.create({
      data: {
        last_name: "Шевченко",
        first_name: "Андрій",
        phone_number: `+38093${suffix}`,
      },
    });

    const property = await prisma.property.create({
      data: {
        owner_id: owner.owner_id,
        city: "Житомир",
        street: "Київська",
        building_number: "12",
        apartment_number: "34",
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

    // --- 2. SELECT зі зв'язками ---
    const result = await prisma.property.findUnique({
      where: { property_id: property.property_id },
      include: {
        property_owner: true,
        application: true,
        lease_agreement: { include: { tenant: true, realtor: true } },
        property_review: true,
      },
    });
    console.log("=== Property з пов'язаними записами ===");
    console.dir(result, { depth: null });

    // --- 3. Перевірка обмежень ---
    console.log("\n=== Перевірка обмежень ===");

    await expectFail("Дублікат phone_number у tenant (UNIQUE)", () =>
      prisma.tenant.create({
        data: { last_name: "Тест", first_name: "Тест", phone_number: tenant.phone_number },
      })
    );

    await expectFail("Другий відгук того ж орендаря на ту ж нерухомість (UNIQUE)", () =>
      prisma.property_review.create({
        data: { property_id: property.property_id, tenant_id: tenant.tenant_id, rating: 4 },
      })
    );

    await expectFail("FK: неіснуючий owner_id", () =>
      prisma.property.create({
        data: { owner_id: 999999, city: "X", street: "Y", building_number: "1", area_sq_m: 30 },
      })
    );

    // Наступні дві перевірки спрацюють, лише якщо CHECK додано в SQL міграцій
    await expectFail("rating = 6 (CHECK 1..5)", async () => {
      const t2 = await prisma.tenant.create({
        data: { last_name: "Тест2", first_name: "Тест2", phone_number: `+38099${suffix}` },
      });
      return prisma.property_review.create({
        data: { property_id: property.property_id, tenant_id: t2.tenant_id, rating: 6 },
      });
    });

    await expectFail("area_sq_m = -10 (CHECK > 0)", () =>
      prisma.property.create({
        data: {
          owner_id: owner.owner_id,
          city: "X",
          street: "Y",
          building_number: "2",
          area_sq_m: -10,
        },
      })
    );

    // --- 4. Очищення (лише з прапорцем --cleanup) ---
    if (process.argv.includes("--cleanup")) {
      await prisma.property_review.deleteMany({ where: { property_id: property.property_id } });
      await prisma.lease_agreement.deleteMany({ where: { property_id: property.property_id } });
      await prisma.application.deleteMany({ where: { property_id: property.property_id } });
      await prisma.property.delete({ where: { property_id: property.property_id } });
      await prisma.tenant.deleteMany({ where: { phone_number: { endsWith: suffix } } });
      await prisma.realtor.delete({ where: { realtor_id: realtor.realtor_id } });
      await prisma.property_owner.delete({ where: { owner_id: owner.owner_id } });
      console.log("\n🧹 Тестові дані видалено");
    }
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((e) => {
  console.error("❌ Помилка:", e);
  process.exit(1);
});