import "dotenv/config";
import { PrismaClient } from "./generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

// Якщо Prisma не вимагає адаптера: const prisma = new PrismaClient();
const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }),
});

const show = (label: string, data: unknown) =>
  console.log(
    `\n=== ${label} ===\n` +
      JSON.stringify(data, (_, v) => (typeof v === "bigint" ? v.toString() : v), 2)
  );

async function main() {
  // 0. Тестові дані (користувач, виконавець, трек)
  const user = await prisma.users.upsert({
    where: { user_email: "verify@example.com" },
    update: {},
    create: { user_email: "verify@example.com", user_password_hash: "hash" },
  });

  const artist = await prisma.artists.upsert({
    where: { artist_user_id: user.user_id },
    update: {},
    create: { artist_user_id: user.user_id, artist_name: "Verify Artist" },
  });

  const track = await prisma.tracks.upsert({
    where: { track_audio_url: "https://example.com/verify.mp3" },
    update: {},
    create: {
      track_artist_id: artist.artist_id,
      track_name: "Verify Track",
      track_duration_milliseconds: 180000,
      track_audio_url: "https://example.com/verify.mp3",
      explicit: true, // нове поле з міграції add-track-explicit
    },
  });

  // 1. Міграція add-track-reviews: вставка у нову таблицю
  await prisma.track_reviews.upsert({
    where: { track_id_user_id: { track_id: track.track_id, user_id: user.user_id } },
    update: {},
    create: {
      track_id: track.track_id,
      user_id: user.user_id,
      rating: 5,
      comment: "Great!",
    },
  });

  // 2. Читання зв'язаних записів
  show(
    "tracks + track_reviews + explicit",
    await prisma.tracks.findMany({
      where: { track_id: track.track_id },
      select: { track_name: true, explicit: true, track_reviews: true },
    })
  );

  // 3. Міграція drop-artist-bio: у рядку немає поля artist_bio
  show("artists (без artist_bio)", await prisma.artists.findMany({ take: 3 }));

  // 4. CHECK-обмеження з ручної правки SQL: рейтинг 6 має бути відхилений
  try {
    await prisma.track_reviews.create({
      data: { track_id: track.track_id, user_id: user.user_id, rating: 6 },
    });
    console.log("\nПОМИЛКА: рейтинг 6 прийнято, CHECK не працює");
  } catch (e) {
    console.log("\nCHECK спрацював, рейтинг 6 відхилено (очікувана помилка).");
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());