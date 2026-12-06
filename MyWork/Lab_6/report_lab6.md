<div style="text-align: center; font-size: 22px; margin-top: 60px;">

Міністерство освіти і науки України

Національний технічний університет України

«Київський політехнічний інститут імені Ігоря Сікорського»

Факультет інформатики та обчислювальної техніки

Кафедра обчислювальної техніки

</div>

<div style="text-align: center; margin-top: 120px;">

<h1 style="font-size: 30px;">Лабораторна робота №6</h1>

<h2 style="font-size: 24px;">з дисципліни «Бази даних»</h2>

</div>

<div style="text-align: right; margin-top: 120px; font-size: 18px;">

<strong>Виконав:</strong><br>
Степаненко Денис<br>
студент групи ІМ-051<br>
номер у списку групи: 16<br><br>

<strong>Перевірив:</strong><br>
Хмельницький Арсеній Андрійович

</div>

<div style="text-align: center; margin-top: 120px; font-size: 22px;">

Київ 2026

</div>

---

## Короткий виклад вимог

**Завдання:**

Використати Prisma ORM для роботи з базою даних VideoHub. Описати схему в `schema.prisma`, створити міграції для зміни схеми, перевірити результат через Prisma Studio та Prisma Client.

**Що таке Prisma ORM:**

Prisma — Object-Relational Mapping (ORM) інструмент для Node.js/TypeScript. Замість написання SQL-запитів вручну, Prisma генерує типобезпечний клієнт з `schema.prisma`. Міграції автоматично створюють SQL для зміни структури БД.

**Що таке міграція:**

Міграція — контрольована зміна структури БД. Prisma порівнює `schema.prisma` з поточним станом БД і генерує SQL-файл з потрібними змінами (CREATE TABLE, ALTER TABLE, DROP). Кожна міграція зберігається в `prisma/migrations/` — це історія змін схеми.

**Поняття:**

- **schema.prisma** — декларативний опис моделей БД (аналог SQL CREATE TABLE, але зручніший)
- **prisma migrate dev** — команда для створення та застосування міграції
- **prisma generate** — генерація TypeScript-клієнта з schema.prisma
- **prisma studio** — GUI для перегляду та редагування даних
- **@relation** — опис зв'язку між моделями (FK)
- **@map** — мапінг імені поля в БД (наприклад, `authorId` → `author_id`)

---

## Порядок запуску і перевірки

```bash
npm install                    # залежності (prisma, @prisma/client)
copy .env.example .env         # і вписати реальний DATABASE_URL
npx prisma migrate deploy      # застосувати чотири готові міграції: init → add_video_duration → add_video_category → drop_user_banner
psql -U postgres -d videohub -f prisma/seed.sql   # тестові дані
node test.js                   # insert + query через Prisma Client
npx prisma studio              # GUI-перегляд результату
```

Очікуваний результат — схема з 6 моделей застосована до бази `videohub`, таблиці заповнені тестовими даними з `seed.sql`, `test.js` успішно створює й читає пов'язані записи через Prisma Client, а дані також видно у Prisma Studio.

---

## Ініціалізація Prisma

Створюємо Node.js-проєкт з Prisma:

```bash
npm init -y
npm install prisma --save-dev
npm install @prisma/client
npx prisma init --datasource-provider postgresql
```

Після налаштування `DATABASE_URL` виконано зворотне зчитування існуючої бази з Lab 5:

```bash
npx prisma db pull
```

`db pull` аналізує реальні таблиці PostgreSQL і генерує початкові моделі у `schema.prisma`. Далі схема редагується вручну, а кожна зміна оформлюється окремою міграцією.

```json
{
  "name": "videohub-prisma",
  "version": "1.0.0",
  "devDependencies": {
    "prisma": "^6.0.0"
  },
  "dependencies": {
    "@prisma/client": "^6.0.0"
  }
}
```

Підключення до PostgreSQL через `.env` (пароль — плейсхолдер; реальний `.env` не комітиться):

```
DATABASE_URL="postgresql://postgres:password@localhost:5432/videohub?schema=public"
```

---

## schema.prisma — схема VideoHub

Початковий `db pull` відповідав фінальній SQL-схемі з Lab 2: композитні первинні ключі Like/Subscription, TIMESTAMPTZ для часових міток, генерація UUID через `uuid_generate_v4()`. Далі схема розвивалась міграціями: додано `Video.duration`, додано довідник `Category` + зв'язок `Video → Category`, а застаріле поле `User.banner` видалено окремою drop-миграцією. Нижче — фінальний стан `schema.prisma` після всіх міграцій:

```prisma
// ============================================
// Lab 6: Prisma ORM — schema.prisma
// Проєкт: VideoHub (відеохостинг-платформа)
// Степаненко Денис, ІМ-051
// ============================================

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// ============================================
// МОДЕЛІ (стартують від фінальної схеми Lab 2:
// композитні PK, TIMESTAMPTZ, uuid_generate_v4;
// далі еволюціонують міграціями)
// ============================================

model User {
  id          String   @id @default(dbgenerated("uuid_generate_v4()")) @db.Uuid
  email       String   @unique @db.VarChar(255)
  username    String   @unique @db.VarChar(100)
  password    String?  @db.VarChar(255)
  googleId    String?  @unique @map("google_id") @db.VarChar(255)
  description String?
  avatar      String?  @db.VarChar(500)
  createdAt   DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz

  videos        Video[]
  comments      Comment[]
  likes         Like[]
  subscribers   Subscription[] @relation("SubscriberRelation")
  subscriptions Subscription[] @relation("ChannelRelation")

  @@map("User")
}

model Video {
  id          String   @id @default(dbgenerated("uuid_generate_v4()")) @db.Uuid
  title       String   @db.VarChar(255)
  description String?
  url         String   @db.VarChar(500)
  thumbnail   String?  @db.VarChar(500)
  views       Int      @default(0)
  duration    Int?
  createdAt   DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz
  authorId    String   @map("author_id") @db.Uuid
  categoryId  Int?     @map("category_id")

  author      User     @relation(fields: [authorId], references: [id], onDelete: Cascade)
  category    Category? @relation(fields: [categoryId], references: [id])
  comments    Comment[]
  likes       Like[]

  @@map("Video")
}

model Comment {
  id        String   @id @default(dbgenerated("uuid_generate_v4()")) @db.Uuid
  text      String
  createdAt DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz
  userId    String   @map("user_id") @db.Uuid
  videoId   String   @map("video_id") @db.Uuid

  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  video     Video    @relation(fields: [videoId], references: [id], onDelete: Cascade)

  @@map("Comment")
}

model Like {
  userId    String   @map("user_id") @db.Uuid
  videoId   String   @map("video_id") @db.Uuid
  createdAt DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz

  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  video     Video    @relation(fields: [videoId], references: [id], onDelete: Cascade)

  @@id([userId, videoId])

  @@map("Like")
}

model Subscription {
  subscriberId String   @map("subscriber_id") @db.Uuid
  channelId    String   @map("channel_id") @db.Uuid
  createdAt    DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz

  subscriber User @relation("SubscriberRelation", fields: [subscriberId], references: [id], onDelete: Cascade)
  channel    User @relation("ChannelRelation", fields: [channelId], references: [id], onDelete: Cascade)

  @@id([subscriberId, channelId])

  @@map("Subscription")
}

// ============================================
// МОДЕЛІ ДОДАНІ ЧЕРЕЗ МІГРАЦІЇ
// ============================================

model Category {
  id    Int    @id @default(autoincrement())
  name  String @unique @db.VarChar(100)

  videos Video[]

  @@map("Category")
}
```

**Особливості schema.prisma:**

- `@id @default(dbgenerated("uuid_generate_v4()"))` — первинний ключ; генерація UUID на рівні БД тим самим механізмом, що в Lab 2 (розширення `uuid-ossp`)
- `@db.Uuid` — нативний тип колонки UUID (16 байт), не TEXT
- `@db.VarChar(n)` — точний тип колонки як в Lab 2 (VARCHAR(255) тощо); без нього Prisma створила б TEXT
- `@db.Timestamptz` — час з часовою зоною (UTC всередині), як у фінальній схемі Lab 2
- `@@id([userId, videoId])` — **композитний первинний ключ**: пара і є ідентичність лайка — окремий сурогатний `id` не потрібен (те саме рішення, що в Lab 2)
- `@unique` — унікальне обмеження
- `@map("column_name")` / `@@map("table_name")` — мапінг імен (camelCase в коді → snake_case в БД)
- `@relation(fields: [fk], references: [pk], onDelete: Cascade)` — зв'язок FK з каскадним видаленням
- `String?` — nullable поле (знак питання)

---

## Міграція 1: init

Початкова схема — створення всіх таблиць VideoHub:

```bash
npx prisma migrate dev --name init
```

SQL-файл `migration.sql` (згенерований зі схеми; CHECK-обмеження додані вручну — Prisma їх не виражає):

```sql
-- CreateTable
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE "User" (
    "id" UUID NOT NULL DEFAULT uuid_generate_v4(),
    "email" VARCHAR(255) NOT NULL,
    "username" VARCHAR(100) NOT NULL,
    "password" VARCHAR(255),
    "google_id" VARCHAR(255),
    "description" TEXT,
    "avatar" VARCHAR(500),
    "banner" VARCHAR(500),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT "check_auth_method" CHECK (password IS NOT NULL OR google_id IS NOT NULL),
    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Video" (
    "id" UUID NOT NULL DEFAULT uuid_generate_v4(),
    "title" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "url" VARCHAR(500) NOT NULL,
    "thumbnail" VARCHAR(500),
    "views" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
    "author_id" UUID NOT NULL,

    CONSTRAINT "Video_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "Like" (
    "user_id" UUID NOT NULL,
    "video_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT "Like_pkey" PRIMARY KEY ("user_id", "video_id")
);

CREATE TABLE "Subscription" (
    "subscriber_id" UUID NOT NULL,
    "channel_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT "check_no_self_subscribe" CHECK (subscriber_id <> channel_id),
    CONSTRAINT "Subscription_pkey" PRIMARY KEY ("subscriber_id", "channel_id")
);

-- Унікальні індекси
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");
CREATE UNIQUE INDEX "User_username_key" ON "User"("username");
CREATE UNIQUE INDEX "User_google_id_key" ON "User"("google_id");

-- Зовнішні ключі (ON DELETE CASCADE — як у Lab 2)
ALTER TABLE "Video" ADD CONSTRAINT "Video_author_id_fkey"
    FOREIGN KEY ("author_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Like" ADD CONSTRAINT "Like_user_id_fkey"
    FOREIGN KEY ("user_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Like" ADD CONSTRAINT "Like_video_id_fkey"
    FOREIGN KEY ("video_id") REFERENCES "Video"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_subscriber_id_fkey"
    FOREIGN KEY ("subscriber_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_channel_id_fkey"
    FOREIGN KEY ("channel_id") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
```

Міграція відтворює фінальну схему Lab 2 один в один: композитні PK, TIMESTAMPTZ, CHECK-и, каскадні FK. Таблиці Comment — за тим самим зразком (id, text, created_at, два FK з CASCADE).

---

## Міграція 2: add-video-duration

Додаємо поле `duration` (тривалість відео в секундах) до моделі Video:

```prisma
model Video {
  // ... існуючі поля
  duration    Int?     @map("duration")    // нове поле
}
```

```bash
npx prisma migrate dev --name add_video_duration
```

Згенерований SQL:

```sql
ALTER TABLE "Video" ADD COLUMN "duration" INTEGER;
```

`Int?` — nullable (не всі відео мають відому тривалість при завантаженні). `ALTER TABLE ADD COLUMN` додає колонку до існуючої таблиці без втрати даних.

---

## Міграція 3: add-video-category

Додаємо таблицю `Category` та зв'язок Video → Category (M:1):

```prisma
model Category {
  id    Int    @id @default(autoincrement())
  name  String @unique @db.VarChar(100)

  videos Video[]

  @@map("Category")
}

model Video {
  // ... існуючі поля
  category    Category? @relation(fields: [categoryId], references: [id])
  categoryId  Int?      @map("category_id")    // нове поле FK
}
```

```bash
npx prisma migrate dev --name add_video_category
```

Згенерований SQL:

```sql
CREATE TABLE "Category" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "Category_name_key" ON "Category"("name");

ALTER TABLE "Video" ADD COLUMN "category_id" INTEGER;

ALTER TABLE "Video" ADD CONSTRAINT "Video_category_id_fkey"
    FOREIGN KEY ("category_id") REFERENCES "Category"("id")
    ON DELETE SET NULL ON UPDATE CASCADE;
```

`Category?` — nullable FK (відео може не мати категорії). `ON DELETE SET NULL` — при видаленні категорії, `category_id` відео стає NULL (не видаляється відео). `@default(autoincrement())` — автоінкремент для id категорії (SERIAL в PostgreSQL).

---

## Міграція 4: drop-user-banner

Останній обов'язковий тип зміни — **видалення колонки**. Поле `User.banner` дублювало декоративну частину профілю: для поточної версії VideoHub достатньо `avatar`, а окремий баннер не використовується інтерфейсом. Тому схема спрощується — менше зайвих nullable-полів і менше місця для неузгоджених даних.

**До зміни у моделі User було поле:**

```prisma
model User {
  // ... інші поля
  avatar      String?  @db.VarChar(500)
  banner      String?  @db.VarChar(500)
  createdAt   DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz
}
```

**Після зміни поле прибране з моделі:**

```prisma
model User {
  // ... інші поля
  avatar      String?  @db.VarChar(500)
  createdAt   DateTime @default(dbgenerated("now()")) @map("created_at") @db.Timestamptz
}
```

```bash
npx prisma migrate dev --name drop_user_banner
```

Згенерований SQL:

```sql
ALTER TABLE "User" DROP COLUMN "banner";
```

Це деструктивна міграція: на відміну від `ADD COLUMN`, вона видаляє дані без можливості автоматичного відкоту. Саме тому вона ізольована окремим кроком після некритичних змін (`duration`, `Category`) і документується явно. У реальному продакшені перед таким DROP роблять backup і спочатку прибирають використання поля з коду застосунку.

---

## Перевірка через Prisma Client

Окремо від Prisma Studio створено скрипт `test.js`, який доводить обидві операції, потрібні за завданням: **insert** і **query** через `@prisma/client`. Скрипт створює тимчасову категорію та відео, читає відео разом із пов'язаними `author` і `category`, виводить результат, після чого видаляє саме ті два тестові записи, які сам створив.

```javascript
const category = await prisma.category.create({
  data: { name: `Prisma Test ${stamp}` },
});

const video = await prisma.video.create({
  data: {
    title: `Prisma Client Insert Test ${stamp}`,
    url: `https://cdn.videohub.com/videos/prisma-test-${stamp}.mp4`,
    duration: 42,
    authorId: author.id,
    categoryId: category.id,
  },
});

const inserted = await prisma.video.findUnique({
  where: { id: video.id },
  include: { author: true, category: true },
});
```

Фактичний вивід успішного прогону:

```text
INSERT + QUERY OK
{
  title: 'Prisma Client Insert Test 1796595889164',
  duration: 42,
  author: 'anna_travel',
  category: 'Prisma Test 1796595889164'
}
CLEANUP OK
```

Важливо, що перевірка задіює саме нові/змінені частини схеми: `Category` з міграції 3, `duration` з міграції 2 та фінальну модель `Video`. `include: { author: true, category: true }` замінює ручний JOIN: Prisma Client піднімає пов'язані записи одним типізованим запитом.

---

## Prisma Studio

Перевірка даних через Prisma Studio — GUI для перегляду та редагування:

```bash
npx prisma studio
```

Prisma Studio відкривається в браузері на порту 5555. Показує всі таблиці з `schema.prisma`, дозволяє переглядати, додавати, редагувати та видаляти записи.

---

## Скріншоти

### schema.prisma — опис моделей VideoHub (частина 1: generator, datasource, User)

<div style="text-align: center;">

<img src="screenshots/schema_prisma_1.png" alt="schema.prisma — generator, datasource, модель User" style="width: 100%; max-width: 800px;">

</div>

### schema.prisma — моделі Video, Comment, Like (частина 2)

<div style="text-align: center;">

<img src="screenshots/schema_prisma_2.png" alt="schema.prisma — моделі Video, Comment, Like" style="width: 100%; max-width: 800px;">

</div>

### schema.prisma — моделі Subscription, Category (частина 3)

<div style="text-align: center;">

<img src="screenshots/schema_prisma_3.png" alt="schema.prisma — моделі Subscription, Category" style="width: 100%; max-width: 800px;">

</div>

### Міграція 1 — init: CREATE TABLE (частина 1)

<div style="text-align: center;">

<img src="screenshots/migration_init_1.png" alt="Міграція init — CREATE TABLE (частина 1)" style="width: 100%; max-width: 800px;">

</div>

### Міграція 1 — init: індекси та зовнішні ключі (частина 2)

<div style="text-align: center;">

<img src="screenshots/migration_init_2.png" alt="Міграція init — індекси та FK (частина 2)" style="width: 100%; max-width: 800px;">

</div>

### Міграція 2 — add-video-duration (ALTER TABLE)

<div style="text-align: center;">

<img src="screenshots/migration_duration.png" alt="Міграція add_video_duration — ALTER TABLE" style="width: 100%; max-width: 800px;">

</div>

### Міграція 3 — add-video-category (нова таблиця + FK)

<div style="text-align: center;">

<img src="screenshots/migration_category.png" alt="Міграція add_video_category — Category + FK" style="width: 100%; max-width: 800px;">

</div>

### Prisma Studio — таблиця User з даними

<div style="text-align: center;">

<img src="screenshots/prisma_studio_users.png" alt="Prisma Studio — таблиця User" style="width: 100%; max-width: 800px;">

</div>

### Prisma Studio — таблиця Like з даними (композитний PK: без колонки id)

<div style="text-align: center;">

<img src="screenshots/prisma_studio_likes.png" alt="Prisma Studio — таблиця Like без id" style="width: 100%; max-width: 800px;">

</div>

### Prisma Studio — таблиця Comment з даними

<div style="text-align: center;">

<img src="screenshots/prisma_studio_comment.png" alt="Prisma Studio — таблиця Comment" style="width: 100%; max-width: 800px;">

</div>

### Prisma Studio — таблиця Subscription (subscriberId + channelId)

<div style="text-align: center;">

<img src="screenshots/prisma_studio_subscription.png" alt="Prisma Studio — таблиця Subscription" style="width: 100%; max-width: 800px;">

</div>

---

## Походження бази даних

База даних **VideoHub** була взята з реального проєкту — відеохостинг-платформи на стеку Next.js + Prisma + PostgreSQL. Проєкт знаходиться в розробці, і схема БД продовжує дороблюватись в процесі проходження лабораторних робіт.

**Як БД використовувалась у лабораторних:**

- **Lab 1** — концептуальна модель (ER-діаграма) на основі схеми VideoHub
- **Lab 2** — DDL: фізична схема в PostgreSQL (CREATE TABLE, INSERT) на основі Prisma-схеми проєкту
- **Lab 3** — OLTP: CRUD-операції (SELECT, INSERT, UPDATE, DELETE) на тестових даних
- **Lab 4** — OLAP: агрегація, GROUP BY, HAVING, JOIN на тестових даних
- **Lab 5** — нормалізація: перевірка схеми на 1NF, 2NF, 3NF, виправлення через ALTER TABLE
- **Lab 6** — Prisma ORM: опис фінальної схеми в `schema.prisma`, міграції, перевірка через Prisma Client і Prisma Studio

**Тестові дані:**

Для тестування БД використовувались тестові дані з файлу `prisma/seed.sql` — 5 користувачів, 5 відео, 5 коментарів, 5 лайків, 5 підписок. Ці дані дозволяють перевірити всі операції (CRUD, агрегацію, JOIN, нормалізацію) на реалістичних прикладах.

| Таблиця | Кількість | Приклади |
|---------|-----------|----------|
| User | 5 | denys_dev, maria_gaming, oleg_cook, anna_travel, max_music |
| Video | 5 | PostgreSQL Tutorial, Elden Ring, Pasta Carbonara, Tokyo, Wonderwall |
| Comment | 5 | коментарі до відео різних авторів |
| Like | 5 | лайки між користувачами (композитний PK — пара) |
| Subscription | 5 | підписки між користувачами (композитний PK — пара) |

**Чому БД з проєкту, а не з нуля:**

Використання реальної схеми проєкту дає кілька переваг:
- Схема відповідає реальним вимогам і вже нормалізована
- Тестові дані реалістичні (користувачі, відео, коментарі)
- Лабораторні роботи логічно пов'язані — кожна наступна будується на попередній
- Початкова Prisma-схема відтворює фінальний стан Lab 2, а наступні міграції показують реальну еволюцію БД: нові поля/таблиці додаються, застарілі — видаляються контрольовано

---

## Будь які припущення чи обмеження

- `DATABASE_URL` містить облікові дані PostgreSQL. В реальному проєкті `.env` не комітиться в Git (в `.gitignore`). Для лабораторної створено `.env.example` з плейсхолдером замість пароля.

- CHECK-обмеження (`check_auth_method`, `views >= 0`, `check_no_self_subscribe`) не виражаються в schema.prisma — вони додані вручну в SQL міграції. Це стандартна практика: Prisma описує структуру, спеціальні перевірки — на рівні БД.

- `@map` та `@@map` використовуються для мапінгу camelCase (Prisma/TypeScript) → snake_case (PostgreSQL). Наприклад, `authorId` в коді → `author_id` в БД.

- `onDelete: Cascade` на @relation — при видаленні батьківського запису автоматично видаляються дочірні (як ON DELETE CASCADE в SQL з Lab 2).

- `ON DELETE SET NULL` на Video→Category — при видаленні категорії відео не видаляється, `category_id` стає NULL. Це безпечніше за CASCADE для категорій.

- `@default(autoincrement())` для Category.id — SERIAL в PostgreSQL, автоінкремент. На відміну від UUID, числовий id зручніший для категорій (невеликий справочник).

- `dbgenerated("uuid_generate_v4()")` — генерація UUID на рівні БД через розширення `uuid-ossp` (той самий механізм, що в Lab 2). Альтернатива Prisma — `@default(uuid())` генерує `gen_random_uuid()` (вбудований в PostgreSQL 13+); обидва дають UUID v4.

- Prisma migrate dev автоматично: 1) порівнює schema.prisma з БД, 2) генерує SQL-міграцію, 3) застосовує до БД, 4) генерує клієнт. В продакшені використовується `prisma migrate deploy` (без генерації).

- Міграції зберігаються в `prisma/migrations/` — це історія змін схеми. Кожна міграція має timestamp + name + migration.sql. Дозволяє відкотити зміни або відтворити схему на новій БД.

- Міграція `drop_user_banner` навмисно ізольована окремим кроком, бо `DROP COLUMN` — деструктивна зміна. Після неї `seed.sql` оновлено: колонка `banner` більше не вставляється, тому скрипт відповідає фінальній схемі, а не проміжному стану після `init`.

- У реальному робочому процесі після клонування репозиторію використовується `npx prisma migrate deploy`, бо міграції вже готові й закомічені. `npx prisma migrate dev --name ...` потрібен під час розробки, коли нова зміна схеми тільки створюється.
