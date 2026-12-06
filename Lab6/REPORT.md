# Лабораторна робота №6: Міграція  

Із текстовою схемою бази даних та ER-діаграмою можна ознайомитись в [datamodel.md](.\data-model.md) та [ERD.mmd](.\ERD.mmd).
Файли міграції знаходяться за шляхом [../prisma/migrations](../prisma/migrations)

## Короткий опис
У ході виконання роботи існуючу базу даних PostgreSQL онлайн-бібліотеки було підключено до Prisma ORM, виконано інтроспекцію початкової схеми (`prisma db pull`), створено базову міграцію (Baseline) та послідовно застосовано 3 ізольовані міграції схеми за допомогою `prisma migrate dev`.

## Baseline

Після налаштування підключення до PostgreSQL виконано інтроспекцію 13 існуючих таблиць у prisma/schema.prisma:

```
npx prisma db pull
```

Для збереження наявних даних у базі без скидання схеми створено початкову міграцію 0_init та позначено її як застосовану:

```
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script -o prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```

## Міграція 1 - додавання таблиці 
Таблиця для відстеження прогресу читання книги користувачем 

**reading_progress**
- id - UUID
- user_id - UUID
- book_isbn - VARCHR(50)
- current_page - INTEGER - DEFAULT 1
- updated_at - TIMESTAMP - DEFAULT now
- UNIQUE (user_id, book_isbn)

В [schema.prisma](..\prisma\schema.prisma) було додано такі строки:
```
model reading_progress {
  id           String   @id @default(dbgenerated("gen_random_uuid()")) @db.Uuid
  user_id      String   @db.Uuid
  book_isbn    String   @db.VarChar(20)
  current_page Int      @default(1)
  updated_at   DateTime @default(now()) @db.Timestamp(6)
  users        users    @relation(fields: [user_id], references: [id], onDelete: Cascade, onUpdate: NoAction)
  book         book     @relation(fields: [book_isbn], references: [isbn], onDelete: Cascade, onUpdate: NoAction)

  @@unique([user_id, book_isbn], map: "uq_user_book_progress")
}
```
Та зворотні зв'язки:
```
reading_progress reading_progress[]
```

Схему міграції зафіксовано в [migration.sql](..\prisma\migrations\20261206195700_add_reading_progress_table\migration.sql)

## Міграція 2 - зміна існуючої таблиці
Додамо в users прапорець верифікації пошти та дату реєстрації

users:
- is_verified - BOOL
- created_at - TIMESTAMP - DEFAULT now
- [other attributes]


В [schema.prisma](..\prisma\schema.prisma), а саме в модель users було додано такі строки:
```
is_verified Boolean   @default(false)
created_at  DateTime  @default(now()) @db.Timestamp(6)
```

Схему міграції зафіксовано в [migration.sql](..\prisma\migrations\20261206201131_add_user_verification_and_created_at\migration.sql)


## Міграція 3 - Видалення стовпця
Буде видалено номер телефону з профілю користувачів

Зі [schema.prisma](..\prisma\schema.prisma), а саме з моделі user_profile було видалено таку строку:
```
phone String? @unique @db.VarChar(20)
```

Схему міграції зафіксовано в [migration.sql](..\prisma\migrations\20261206203012_drop_profile_phone\migration.sql)


## Тести:

Для перевірки коректності оновленої схеми база даних була відкрита через Prisma Studio та візуально переглянуто зміни в таблицях: наявність нової таблиці, 2х нових колонок в таблиці users (+ 1 колонка зв'язку) та відсутність колонки з номерами телефонів в профілях юзерів

![](./test-screenshots/test-prisma-profiles.png)
![](./test-screenshots/test-prisma-users.png)

Далі для перевірки були виконані [INSERT](./src/05-additional-test-info.sql) запити та зафіксовано нову інформацію в таблицях:

![](./test-screenshots/users.png)
![](./test-screenshots/user-profiles.png)
![](./test-screenshots/reading-progress.png)