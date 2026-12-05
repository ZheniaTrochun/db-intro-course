import "dotenv/config";
import { db } from "./prisma/db";

async function main() {
  const city = await db.orm.public.City.create({ name: "Київ", region: "Київська" });

  const venue = await db.orm.public.Venue.create({
    cityId: city.cityId,
    name: "Test Shawarma",
    description: "Тестовий заклад",
    address: "вул. Тестова, 1",
    latitude: 50.45,
    longitude: 30.52,
    phoneNumber: "+380000000000",
  });

  await db.orm.public.VenueSocialLink.create({
    venueId: venue.venueId,
    platform: "instagram",
    url: "https://example.com",
  });

  await db.orm.public.MenuItem.create({
    venueId: venue.venueId,
    name: "Шаурма класична",
    description: "350 г",
    price: "150.00",
    category: "шаурма",
  });

  const result = await db.orm.public.Venue
    .where({ venueId: venue.venueId })
    .include("socialLinks")
    .include("menuItems")
    .all();

  console.dir(result, { depth: null });
}

main()
  .catch(console.error)
  .finally(() => db.close());