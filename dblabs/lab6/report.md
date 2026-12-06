# Лабораторна робота 6: Міграції

Мета: Опанувати навички міграцій бази даних за допомогою Prisma ORM, налаштування зв'язку з базою даних, виконати серію з трьох міграцій з видаленням атрибуту, створення таблиці та розширення існуючої таблиці, перевірити модель за допомогою Prisma Client

# 1 Початок роботи

На початку було виконано команду npx prisma db pull, що успішно імпортувала структуру БД до prisma/schema.prisma.

В порівнянні із фізичною схемою БД, Prisma не підтримує складні бізнес-правила, такі як pages > 0, end_date >= start_date тощо, над таблицями adm_fine, issue, loan, loan_fine згенеровано коментар /// This table contains check constraints and requires additional setup for migrations. Також стовпці з generated always as identity Prisma відобразила як @default(autoincrement()).

# 2 Створення Baseline

Так як база вже містила таблиці та дані, запуск prisma migrate dev спричинив би дрейф схеми та пропозицію reset.
Для запобігання було створено нульову міграцію 0_init
```bash
mkdir -p prisma/migrations/0_init
npx prisma migrate diff --from-empty --to-schema prisma/schema.prisma --script -o prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```
Було створено таблицю _prisma_migrations у БД, внесено запис про 0_init.
Скрін: 01_init.png
# 3 Міграція 1. Створення нової таблиці

Було створено таблицю серій, що об'єднувала видання 
Команда npx prisma migrate dev --name add-book-series-table
Зміни в schema.prisma:
```prisma
model book_series {
  book_series_id          Int     @id @default(autoincrement())
  book_series_name        String  @unique @db.VarChar(256)
  book_series_description String? @db.VarChar(2048)
}
```
SQL:
```sql
-- CreateTable
CREATE TABLE "book_series" (
    "book_series_id" SERIAL NOT NULL,
    "book_series_name" VARCHAR(256) NOT NULL,
    "book_series_description" VARCHAR(2048),

    CONSTRAINT "book_series_pkey" PRIMARY KEY ("book_series_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "book_series_book_series_name_key" ON "book_series"("book_series_name");
```
Скрін: 02add_book_series_table.png
# 4 Міграція 2. Додавання атрибуту зв'язку до таблиці видань

Було додано атрибут зв'язку конкретного видання із серією
Поле book_series_id створено як nullable та встановлено правило onDelete: SetNull
Команда npx prisma migrate dev --name add-book-series-to-issue
До:
```prisma
model issue {
  issue_id         Int              @id @default(autoincrement())
  isbn             String?          @unique @db.VarChar(32)
  title            String           @db.VarChar(256)
  publication_year Int?             @db.SmallInt
  pages            Int
  copy             copy[]
  issue_creator    issue_creator[]
  issue_genre      issue_genre[]
  issue_language   issue_language[]
}

model book_series {
  book_series_id Int @id @default(autoincrement())
  book_series_name String @unique @db.VarChar(256)
  book_series_description String? @db.VarChar(2048)
}
```
Після
```prisma
model issue {
  issue_id         Int              @id @default(autoincrement())
  isbn             String?          @unique @db.VarChar(32)
  title            String           @db.VarChar(256)
  publication_year Int?             @db.SmallInt
  pages            Int
  copy             copy[]
  issue_creator    issue_creator[]
  issue_genre      issue_genre[]
  issue_language   issue_language[]
  book_series_id Int?
  book_series book_series? @relation(fields: [book_series_id], references: [book_series_id], onDelete: SetNull, onUpdate: NoAction)
}

model book_series {
  book_series_id Int @id @default(autoincrement())
  book_series_name String @unique @db.VarChar(256)
  book_series_description String? @db.VarChar(2048)
  issue issue[]
}
```
```sql
-- AlterTable
ALTER TABLE "issue" ADD COLUMN     "book_series_id" INTEGER;

-- AddForeignKey
ALTER TABLE "issue" ADD CONSTRAINT "issue_book_series_id_fkey" FOREIGN KEY ("book_series_id") REFERENCES "book_series"("book_series_id") ON DELETE SET NULL ON UPDATE NO ACTION;
```
Скрін: 03add_book_series_to_issue.png
# 5 Міграція 3. Видалення стовпця

Було видалено атрибут additional_description, так як атрибут був надлишковим і містив виключно null.
Команда npx prisma migrate dev --name drop-genre-additional-description
До:
```prisma
model genre {
  genre_id               Int           @id @default(autoincrement())
  genre_name             String        @unique @db.VarChar(64)
  short_description      String?       @db.VarChar(2056)
  additional_description Json?
  issue_genre            issue_genre[]
}
```
Після:
```prisma
model genre {
  genre_id               Int           @id @default(autoincrement())
  genre_name             String        @unique @db.VarChar(64)
  short_description      String?       @db.VarChar(2056)
  issue_genre            issue_genre[]
}
```
```SQL
-- AlterTable
ALTER TABLE "genre" DROP COLUMN "additional_description";
```
Скрін: 04drop_genre_additional_description.png

# 6 Тестування схеми за допомогою Prisma Client

Було створено скрипт test.js для перевірки міграцій, що додає нову книжкову серію, вносить до визначеного видання інформацію про айді серії до атрибуту book_series_id

```JavaScript
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main()
{
    const newSeries = await prisma.book_series.upsert({
        where: {
            book_series_name: 'The Lord of the Rings',
        },
        update: {},
        create: {
            book_series_name: 'The Lord of the Rings',
        }
    });
    console.log(newSeries);

    const issue = await prisma.issue.findMany({
        where: {
            title: {
                contains: 'Fellowship',
            }
        }
    });

    if (issue.length === 0) {
        throw new Error('No issue');
    }
    console.log(issue);

    const updatedIssue = await prisma.issue.update({
        where: {
            issue_id: issue[0].issue_id,
        },
        data: {
            book_series_id: newSeries.book_series_id,
        },
        include: {
            book_series: true,
        }
    });
    console.log(updatedIssue);
}



main()
    .catch(e => {
        console.error(e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
```

Результат виконання:
PS D:\db-intro-course\dblabs\lab6> node test.js
{
  book_series_id: 1,
  book_series_name: 'The Lord of the Rings',
  book_series_description: null
}
[
  {
    issue_id: 5,
    isbn: '978-0-261-10235-4',
    title: 'The Fellowship of the Ring',
    publication_year: 1954,
    pages: 423,
    book_series_id: null
  }
]
{
  issue_id: 5,
  isbn: '978-0-261-10235-4',
  title: 'The Fellowship of the Ring',
  publication_year: 1954,
  pages: 423,
  book_series_id: 1,
  book_series: {
    book_series_id: 1,
    book_series_name: 'The Lord of the Rings',
    book_series_description: null
  }
}

# 7 Висновки
Під час виконання лабораторної роботи було освоєно навички з використання Prisma ORM, проведено 3 міграції із створенням таблиці book_series, розширення таблиці issue зовнішнім ключем, видалення застарілого стовпця, проведено перевірку коректності міграцій за допомогою тестового скрипту та  Prisma Client.

