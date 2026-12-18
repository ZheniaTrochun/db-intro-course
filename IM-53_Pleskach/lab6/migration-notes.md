# ЛР6. Міграції схеми за допомогою Prisma ORM

**Тема:** Система управління бібліотекою  
**Виконав:** Плескач Арсен Олександрович, група ІМ-53  
**База даних:** `library` (PostgreSQL, схема після ЛР5)  
**ORM:** Prisma 6

Як запустити проєкт - див. [RUN.md](RUN.md).

## Мета роботи

Навчитися керувати схемою бази даних за допомогою Prisma ORM: підключити Prisma до існуючої бази бібліотеки з ЛР5, отримати з неї схему командою db pull, внести кілька послідовних змін (нова таблиця, нове поле, видалення поля) у вигляді окремих міграцій і перевірити результат через Prisma Client.

## 1. Підготовка проєкту

Проєкт створено в окремій папці prisma-lab6. Prisma працює з тією самою базою library, яку було нормалізовано в ЛР5 (10 таблиць, подання v_loan_fine, тригер правил видачі).

```bash
npm init -y
npm install prisma --save-dev
npm install @prisma/client
npx prisma init --datasource-provider postgresql
```

Після ініціалізації в .env вказано рядок підключення до бази. Сам файл .env у репозиторій не потрапляє, бо в ньому пароль: замість нього закомічено .env.example з тим самим рядком без пароля.

```env
DATABASE_URL="postgresql://postgres:ВАШ_ПАРОЛЬ@localhost:5432/library?schema=public"
```

Структура проєкту:

```
prisma-lab6/
|-- package.json
|-- .env.example
|-- .gitignore
|-- prisma/
|   |-- schema.prisma               фінальна схема після всіх міграцій
|   `-- migrations/
|       |-- migration_lock.toml
|       |-- 0_init/                 базова міграція (стан після ЛР5)
|       |-- 20261218201500_add_reservation_table/
|       |-- 20261218203000_add_member_email_notifications/
|       `-- 20261218204500_drop_member_address/
|-- scripts/
|   |-- check.js                    перевірка через Prisma Client
|   `-- show-tables.js              нова таблиця та історія міграцій
`-- docs/
    `-- schema-history/             schema.prisma до і після кожної зміни
```

## 2. Аналіз існуючої схеми (db pull)

Команда npx prisma db pull прочитала базу і записала в schema.prisma десять моделей, по одній на кожну таблицю. Назви моделей і полів збігаються з назвами таблиць і стовпців, тому нічого перейменовувати через @@map не довелося. Ось як виглядають дві з них:

```bash
npx prisma db pull
```

```prisma
/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model book {
  book_id      Int           @id(map: "pk_book") @default(autoincrement())
  title        String        @db.VarChar(255)
  isbn         String?       @unique(map: "uq_book_isbn") @db.Char(13)
  publish_year Int           @db.SmallInt
  publisher_id Int
  genre_id     Int
  page_count   Int           @db.SmallInt
  language     String        @default("українська") @db.VarChar(50)
  genre        genre         @relation(fields: [genre_id], references: [genre_id], onUpdate: NoAction, map: "fk_book_genre")
  publisher    publisher     @relation(fields: [publisher_id], references: [publisher_id], onUpdate: NoAction, map: "fk_book_publisher")
  book_author  book_author[]
  book_copy    book_copy[]

  @@index([genre_id], map: "idx_book_genre")
  @@index([publisher_id], map: "idx_book_publisher")
}

/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model loan {
  loan_id       BigInt         @id(map: "pk_loan") @default(autoincrement())
  copy_id       Int
  member_id     Int
  librarian_id  Int
  loan_date     DateTime       @default(dbgenerated("CURRENT_DATE")) @db.Date
  due_date      DateTime       @default(dbgenerated("(CURRENT_DATE + 14)")) @db.Date
  return_date   DateTime?      @db.Date
  renewal_count Int            @default(0) @db.SmallInt
  fine_payment  fine_payment[]
  book_copy     book_copy      @relation(fields: [copy_id], references: [copy_id], onUpdate: NoAction, map: "fk_loan_copy")
  librarian     librarian      @relation(fields: [librarian_id], references: [librarian_id], onUpdate: NoAction, map: "fk_loan_librarian")
  member        member         @relation(fields: [member_id], references: [member_id], onUpdate: NoAction, map: "fk_loan_member")

  @@index([member_id], map: "idx_loan_member")
}
```

Під час аналізу стало видно, що Prisma бачить не всю схему:

- CHECK-обмеження Prisma не описує. Над такими моделями вона лише додає коментар /// This table contains check constraints...;
- частковий унікальний індекс uq_loan_active_copy (одна активна позика на примірник) не має відповідника в синтаксисі schema.prisma;
- тригер check_loan_rules і подання v_loan_fine у schema.prisma не потрапляють.

Усе це залишається в базі і працює, але Prisma про це не знає. Тому базову міграцію 0_init я не генерував із schema.prisma, а склав з DDL-скрипту ЛР5. Так у ній є і CHECK-обмеження, і індекс, і тригер з поданням. Інакше тіньова база Prisma, на якій перевіряються нові міграції, відрізнялася б від справжньої.

Оскільки ця база вже існує і заповнена, базову міграцію виконувати не потрібно. Її лише позначено як застосовану:

```bash
npx prisma migrate resolve --applied 0_init
```

## 3. Міграція 1: нова таблиця reservation

Ще в ЛР1 завідувачка бібліотеки згадувала бронювання книг, але тоді я його відклав. Тепер воно з'являється як нова модель reservation. Читач бронює не конкретний примірник, а книгу (видання), тому зв'язок іде до book, а не до book_copy. Під час видалення читача чи книги їхні бронювання видаляються разом з ними (onDelete: Cascade).

До (фрагмент моделі member):

```prisma
/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model member {
  member_id         Int      @id(map: "pk_member") @default(autoincrement())
  card_number       String   @unique(map: "uq_member_card") @db.VarChar(20)
  last_name         String   @db.VarChar(100)
  first_name        String   @db.VarChar(100)
  birth_date        DateTime @db.Date
  phone             String   @db.VarChar(20)
  email             String?  @unique(map: "uq_member_email") @db.VarChar(255)
  address           String?  @db.VarChar(255)
  registration_date DateTime @default(dbgenerated("CURRENT_DATE")) @db.Date
  status            String   @default("ACTIVE") @db.VarChar(10)
  loan              loan[]
}
```

Після: нова модель і зворотні зв'язки в member та book:

```prisma
/// Бронювання книги читачем (ЛР6). Допустимі значення status
/// (ACTIVE, FULFILLED, CANCELLED, EXPIRED) перевіряються CHECK-обмеженням,
/// яке додано вручну в SQL міграції add_reservation_table.
model reservation {
  reservation_id Int      @id @default(autoincrement())
  member_id      Int
  book_id        Int
  reserved_at    DateTime @default(now())
  expires_on     DateTime @db.Date
  status         String   @default("ACTIVE") @db.VarChar(10)
  member         member   @relation(fields: [member_id], references: [member_id], onDelete: Cascade)
  book           book     @relation(fields: [book_id], references: [book_id], onDelete: Cascade)

  @@index([member_id])
  @@index([book_id])
}

model member {
  ...
  loan              loan[]
  reservation       reservation[]
}

model book {
  ...
  book_copy    book_copy[]
  reservation  reservation[]
}
```

Міграцію я спочатку створив без застосування (--create-only), бо Prisma не вміє описати допустимі значення status. Два CHECK-обмеження дописано в згенерований SQL вручну, і лише після цього міграцію застосовано:

```bash
npx prisma migrate dev --create-only --name add-reservation-table
# дописано CHECK-обмеження в migration.sql
npx prisma migrate dev
```

```sql
-- CreateTable
CREATE TABLE "reservation" (
    "reservation_id" SERIAL NOT NULL,
    "member_id" INTEGER NOT NULL,
    "book_id" INTEGER NOT NULL,
    "reserved_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_on" DATE NOT NULL,
    "status" VARCHAR(10) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT "reservation_pkey" PRIMARY KEY ("reservation_id")
);

-- CreateIndex
CREATE INDEX "reservation_member_id_idx" ON "reservation"("member_id");

-- CreateIndex
CREATE INDEX "reservation_book_id_idx" ON "reservation"("book_id");

-- AddForeignKey
ALTER TABLE "reservation" ADD CONSTRAINT "reservation_member_id_fkey" FOREIGN KEY ("member_id") REFERENCES "member"("member_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reservation" ADD CONSTRAINT "reservation_book_id_fkey" FOREIGN KEY ("book_id") REFERENCES "book"("book_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Додано вручну (migrate dev --create-only): Prisma не описує CHECK-обмеження
ALTER TABLE "reservation" ADD CONSTRAINT "chk_reservation_status"
    CHECK ("status" IN ('ACTIVE', 'FULFILLED', 'CANCELLED', 'EXPIRED'));
ALTER TABLE "reservation" ADD CONSTRAINT "chk_reservation_expires"
    CHECK ("expires_on" >= "reserved_at"::date);
```

## 4. Міграція 2: нове поле email_notifications

Бібліотека планує надсилати читачам листи про строк повернення та готові бронювання. Не всі читачі цього хочуть, тому в member додано булеве поле email_notifications. Значення за замовчуванням true, отже наявні читачі отримують його автоматично, і міграція не ламає жоден рядок.

До:

```prisma
model member {
  ...
  registration_date DateTime @default(dbgenerated("CURRENT_DATE")) @db.Date
  status            String   @default("ACTIVE") @db.VarChar(10)
  loan              loan[]
  reservation       reservation[]
}
```

Після:

```prisma
model member {
  ...
  registration_date   DateTime      @default(dbgenerated("CURRENT_DATE")) @db.Date
  status              String        @default("ACTIVE") @db.VarChar(10)
  email_notifications Boolean       @default(true)
  loan                loan[]
  reservation         reservation[]
}
```

```bash
npx prisma migrate dev --name add-member-email-notifications
```

```sql
-- AlterTable
ALTER TABLE "member" ADD COLUMN     "email_notifications" BOOLEAN NOT NULL DEFAULT true;
```

## 5. Міграція 3: видалення поля address

Домашня адреса читача за весь час не знадобилася в жодному запиті: читачі приходять у бібліотеку самі, а для нагадувань є телефон і email. Зберігати зайві персональні дані без потреби не варто, тому стовпець address видалено. Prisma попереджає, що дані цього стовпця буде втрачено, і в ЛР6 це саме те, що потрібно.

До:

```prisma
model member {
  ...
  email               String?       @unique(map: "uq_member_email") @db.VarChar(255)
  address             String?       @db.VarChar(255)
  registration_date   DateTime      @default(dbgenerated("CURRENT_DATE")) @db.Date
  ...
}
```

Після:

```prisma
/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model member {
  member_id           Int           @id(map: "pk_member") @default(autoincrement())
  card_number         String        @unique(map: "uq_member_card") @db.VarChar(20)
  last_name           String        @db.VarChar(100)
  first_name          String        @db.VarChar(100)
  birth_date          DateTime      @db.Date
  phone               String        @db.VarChar(20)
  email               String?       @unique(map: "uq_member_email") @db.VarChar(255)
  registration_date   DateTime      @default(dbgenerated("CURRENT_DATE")) @db.Date
  status              String        @default("ACTIVE") @db.VarChar(10)
  email_notifications Boolean       @default(true)
  loan                loan[]
  reservation         reservation[]
}
```

```bash
npx prisma migrate dev --name drop-member-address
```

```sql
/*
  Warnings:

  - You are about to drop the column `address` on the `member` table. All the data in the column will be lost.

*/
-- AlterTable
ALTER TABLE "member" DROP COLUMN "address";
```

## 6. Перевірка стану міграцій

Після трьох міграцій стан історії перевіряється командою:

```bash
npx prisma migrate status
```

Окремо я перевірив SQL усіх міграцій безпосередньо в PostgreSQL 16 двома способами. Спершу три нові міграції застосовано до бази з даними ЛР5. Потім на порожній базі послідовно виконано всі чотири, починаючи з 0_init. В обох випадках помилок немає, а структура вийшла однакова: стовпці, типи, значення за замовчуванням, обмеження й індекси збіглися повністю. Отже, 0_init справді відповідає базі після ЛР5.

![Структура нової таблиці reservation](docs/sql-check/struct.png)

*Структура нової таблиці reservation*

![Стовпці member після міграцій 2 і 3](docs/sql-check/member_cols.png)

*Стовпці member після міграцій 2 і 3*

## 7. Перевірка через Prisma Client

Для перевірки написано скрипт scripts/check.js. Він створює бронювання в новій таблиці, читає його разом з пов'язаними читачем і книгою, змінює нове поле email_notifications, показує, що поля address більше немає, і перевіряє, що старі таблиці працюють разом з новою.

```js
// ЛР6. Перевірка схеми після міграцій за допомогою Prisma Client.
// Запуск: npm run check   (або node scripts/check.js)
// Перед запуском: npx prisma generate

const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

const day = (d) => (d ? d.toISOString().slice(0, 10) : null);

async function main() {
  // --- Міграція 1: нова таблиця reservation -------------------------------
  // Читачка Мороз (LB-1005) бронює "Московіаду": єдиний примірник зараз на руках.
  const member = await prisma.member.findUnique({ where: { card_number: 'LB-1005' } });
  const book = await prisma.book.findUnique({ where: { isbn: '9786176791874' } });

  const created = await prisma.reservation.create({
    data: {
      member_id: member.member_id,
      book_id: book.book_id,
      expires_on: new Date('2027-01-08'),
    },
  });
  console.log('1. Створено бронювання:');
  console.log({ ...created, reserved_at: created.reserved_at.toISOString(), expires_on: day(created.expires_on) });

  // Бронювання разом із пов'язаними записами (зв'язки reservation -> member, book)
  const reservations = await prisma.reservation.findMany({
    include: {
      member: { select: { card_number: true, last_name: true } },
      book: { select: { title: true } },
    },
    orderBy: { reservation_id: 'asc' },
  });
  console.log('\n2. Усі бронювання з читачем і книгою:');
  console.table(reservations.map((r) => ({
    id: r.reservation_id,
    reader: `${r.member.last_name} (${r.member.card_number})`,
    book: r.book.title,
    status: r.status,
    expires_on: day(r.expires_on),
  })));

  // --- Міграція 2: нове поле member.email_notifications -------------------
  // Литвин попросив не надсилати йому листи.
  await prisma.member.update({
    where: { card_number: 'LB-1003' },
    data: { email_notifications: false },
  });
  const members = await prisma.member.findMany({
    select: { card_number: true, last_name: true, email: true, email_notifications: true },
    orderBy: { card_number: 'asc' },
  });
  console.log('\n3. Читачі та нове поле email_notifications:');
  console.table(members);

  // --- Міграція 3: поле member.address видалено ---------------------------
  const one = await prisma.member.findFirst();
  console.log('\n4. Поля моделі member після міграцій:');
  console.log(Object.keys(one).join(', '));
  console.log('Поле address присутнє:', Object.prototype.hasOwnProperty.call(one, 'address'));

  // --- Старі таблиці продовжують працювати разом із новою -----------------
  const books = await prisma.book.findMany({
    select: {
      title: true,
      publisher: { select: { name: true } },
      _count: { select: { book_copy: true, reservation: true } },
    },
    orderBy: { title: 'asc' },
  });
  console.log('\n5. Книги: видавництво, кількість примірників і бронювань:');
  console.table(books.map((b) => ({
    title: b.title,
    publisher: b.publisher.name,
    copies: b._count.book_copy,
    reservations: b._count.reservation,
  })));
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
```

```bash
npx prisma generate
npm run check
```

Ті самі операції я продублював SQL-запитами в psql, щоб перевірити поведінку бази незалежно від Prisma. Бронювання створюється, і для нього автоматично підставляються дата та статус ACTIVE:

![Створення бронювання](docs/sql-check/insert.png)

*Створення бронювання*

Обмеження працюють: недопустимий статус відхиляє CHECK, дописаний у міграцію вручну, а бронювання для неіснуючого читача відхиляє зовнішній ключ, створений Prisma:

![Перевірка обмежень таблиці reservation](docs/sql-check/checks.png)

*Перевірка обмежень таблиці reservation*

Нове поле email_notifications у всіх наявних читачів дорівнює true, а для Литвина змінено на false:

![Нове поле member.email_notifications](docs/sql-check/update.png)

*Нове поле member.email_notifications*

Нова таблиця коректно пов'язана зі старими. Бронювання враховується тільки для "Московіади":

![Книги з кількістю примірників і бронювань](docs/sql-check/books.png)

*Книги з кількістю примірників і бронювань*

Вміст нової таблиці та історію міграцій можна переглянути в Prisma Studio (npx prisma studio), але я зробив це ще одним коротким скриптом scripts/show-tables.js. Службова таблиця _prisma_migrations не має моделі в schema.prisma, тому вона читається через $queryRaw.

```js
// ЛР6. Перегляд нової таблиці та історії міграцій через Prisma Client
// (замість Prisma Studio).
// Запуск: npm run show   (або node scripts/show-tables.js)

const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
  const reservations = await prisma.reservation.findMany({
    orderBy: { reservation_id: 'asc' },
  });
  console.log('Таблиця reservation:');
  console.table(reservations.map((r) => ({
    reservation_id: r.reservation_id,
    member_id: r.member_id,
    book_id: r.book_id,
    reserved_at: r.reserved_at.toISOString(),
    expires_on: r.expires_on.toISOString().slice(0, 10),
    status: r.status,
  })));

  // Службова таблиця Prisma не має моделі в schema.prisma,
  // тому її читаємо звичайним SQL-запитом через $queryRaw.
  const history = await prisma.$queryRaw`
    SELECT migration_name, finished_at, applied_steps_count
    FROM _prisma_migrations
    ORDER BY started_at`;
  console.log('\nІсторія міграцій (_prisma_migrations):');
  console.table(history.map((m) => ({
    migration_name: m.migration_name,
    finished_at: m.finished_at ? m.finished_at.toISOString() : null,
    applied_steps_count: m.applied_steps_count,
  })));
}

main()
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
```

```bash
npm run show
```

## 8. Повторний аналіз схеми

Після всіх міграцій виконано npx prisma db pull --print. Ключ --print виводить схему на екран і не перезаписує schema.prisma, тому результат можна спокійно порівняти з файлом. У виводі мають з'явитися модель reservation, поле email_notifications і не має бути поля address.

```bash
npx prisma db pull --print
```

## Висновки

У роботі до бази даних бібліотеки підключено Prisma ORM. Існуючу схему з ЛР5 прочитано командою db pull і зафіксовано як базову міграцію 0_init, після чого виконано три окремі міграції: додано таблицю бронювань reservation, поле email_notifications у member та видалено стовпець address. Кожна міграція має власну папку з SQL, тому історію змін схеми можна відновити крок за кроком.

Найцікавішим у роботі виявилося те, що Prisma бачить схему не повністю: CHECK-обмеження, частковий індекс, тригер і подання залишаються поза schema.prisma. Тому базову міграцію довелося складати з SQL-скрипту ЛР5, а CHECK для нової таблиці дописувати вручну через --create-only. Зате звичайні зміни - нові таблиці, поля, зв'язки - Prisma генерує сама, акуратно і з попередженнями про можливу втрату даних. Після міграцій усі старі дані залишились на місці, а Prisma Client працює і з новими, і зі старими таблицями.
