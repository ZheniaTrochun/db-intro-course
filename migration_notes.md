# Міграції схем за допомогою Prisma

## Міграція 0: `0_init` (baseline)
База вже існувала (створена SQL-скриптом), тому історії міграцій не було. Без baseline `migrate dev` запропонував би скинути базу.

**Команди:**

```bash
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script
npx prisma migrate resolve --applied 0_init
```

**Що довелося виправити вручну:**
1. Файл створився в UTF-16 (через `>` у PowerShell), його перекодовано в UTF-8.
2. `CREATE UNIQUE INDEX ... DEFERRABLE` недопустимий у PostgreSQL, замінено на `ALTER TABLE ... ADD CONSTRAINT ... UNIQUE (...) DEFERRABLE INITIALLY DEFERRED`.
3. `CHECK`-обмеження Prisma не моделює, тому їх додано вручну в кінець `migration.sql`.

**Результат:** `npx prisma migrate status` → `Database schema is up to date!`

## Міграція 1: `add-track-reviews`
Нова таблиця `track_reviews` (відгуки користувачів на треки).

**Schema до:**
```prisma
model tracks {
  track_id                    BigInt            @id @default(autoincrement())
  track_artist_id             BigInt
  track_name                  String            @db.VarChar(100)
  track_duration_milliseconds Int
  track_audio_url             String            @unique @db.VarChar(100)
  released_at                 DateTime          @default(now()) @db.Timestamp(6)
  album_tracks                album_tracks?
  playlist_tracks             playlist_tracks[]
  track_features              track_features[]
  artists                     artists           @relation(fields: [track_artist_id], references: [artist_id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([track_id, track_artist_id], map: "unique_track_artist_id")
}

model users {
  user_id            BigInt          @id @default(autoincrement())
  user_email         String          @unique @db.VarChar(100)
  user_password_hash String          @db.VarChar(100)
  registered_at      DateTime        @default(now()) @db.Timestamp(6)
  artists            artists?
  playlists          playlists[]
}
```

**Schema після:**
```prisma
model track_reviews {
  review_id  BigInt   @id @default(autoincrement())
  track_id   BigInt
  user_id    BigInt
  rating     Int
  comment    String?  @db.VarChar(500)
  created_at DateTime @default(now()) @db.Timestamp(6)
  tracks     tracks   @relation(fields: [track_id], references: [track_id], onDelete: Cascade, onUpdate: NoAction)
  users      users    @relation(fields: [user_id], references: [user_id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([track_id, user_id])
}

model tracks {
  track_id                    BigInt            @id @default(autoincrement())
  track_artist_id             BigInt
  track_name                  String            @db.VarChar(100)
  track_duration_milliseconds Int
  track_audio_url             String            @unique @db.VarChar(100)
  released_at                 DateTime          @default(now()) @db.Timestamp(6)
  explicit                    Boolean           @default(false)
  album_tracks                album_tracks?
  playlist_tracks             playlist_tracks[]
  track_features              track_features[]
  track_reviews               track_reviews[]
  artists                     artists           @relation(fields: [track_artist_id], references: [artist_id], onDelete: Cascade, onUpdate: NoAction)

  @@unique([track_id, track_artist_id], map: "unique_track_artist_id")
}

model users {
  user_id            BigInt          @id @default(autoincrement())
  user_email         String          @unique @db.VarChar(100)
  user_password_hash String          @db.VarChar(100)
  registered_at      DateTime        @default(now()) @db.Timestamp(6)
  artists            artists?
  playlists          playlists[]
  track_reviews      track_reviews[]
}
```

**Згенерований SQL:**

```sql
-- CreateTable
CREATE TABLE "track_reviews" (
    "review_id" BIGSERIAL NOT NULL,
    "track_id" BIGINT NOT NULL,
    "user_id" BIGINT NOT NULL,
    "rating" INTEGER NOT NULL,
    "comment" VARCHAR(500),
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "track_reviews_pkey" PRIMARY KEY ("review_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "track_reviews_track_id_user_id_key" ON "track_reviews"("track_id", "user_id");

-- AddForeignKey
ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_track_id_fkey" FOREIGN KEY ("track_id") REFERENCES "tracks"("track_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("user_id") ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE "track_reviews" ADD CONSTRAINT "track_reviews_rating_check" CHECK (rating BETWEEN 1 AND 5);
```

`"track_reviews_rating_check" CHECK` дописано вручну через `--create-only`, бо Prisma не підтримує check-обмежень.

## Міграція 2: `add-track-explicit`
До `tracks` додано поле `explicit Boolean @default(false)`.

**Було додано рядок до моделі `tracks`**
```prisma
explicit Boolean @default(false)
```

**SQL:**

```sql
ALTER TABLE "tracks" ADD COLUMN "explicit" BOOLEAN NOT NULL DEFAULT false;
```
## Міграція 3: `drop-artist-bio`
З `artists` видалено стовпець `artist_bio`.

**Було видалено стовпець**
```prisma
model artists {
  ...
  artist_bio String? @db.VarChar(500)
  ...
}
```

**SQL:**
```sql
ALTER TABLE "artists" DROP COLUMN "artist_bio";
```
Оскільки в поточній базі даних не було записів у `artist_bio` (`NULL`) то Prisma не видав попередження про втрату даних.

## Перевірка через Prisma Client
Додано скрипт `verify.ts`. Його результат:
```bash
=== tracks + track_reviews + explicit ===
[
  {
    "track_name": "Verify Track",
    "explicit": true,
    "track_reviews": [
      {
        "review_id": "1",
        "track_id": "12",
        "user_id": "4",
        "rating": 5,
        "comment": "Great!",
        "created_at": "2026-12-02T12:01:34.192Z"
      }
    ]
  }
]

=== artists (без artist_bio) ===
[
  {
    "artist_id": "1",
    "artist_user_id": "1",
    "artist_name": "Eminem"
  },
  {
    "artist_id": "2",
    "artist_user_id": "2",
    "artist_name": "Rihanna"
  },
  {
    "artist_id": "8",
    "artist_user_id": "3",
    "artist_name": "Artist Without Tracks"
  }
]

CHECK спрацював, рейтинг 6 відхилено (очікувана помилка).
```

Підтверджено: вставка в `track_reviews`, читання через `include`, нове поле `explicit` у `tracks`, відсутність `artist_bio` в `artists`.
Остаточний стан: `npx prisma migrate status` → `4 migrations found`, `Database schema is up to date!`
