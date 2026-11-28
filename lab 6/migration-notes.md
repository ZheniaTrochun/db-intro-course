# Лабораторна робота 6: Міграції схеми за допомогою Prisma ORM

Виконав: Коваленко Максим, ІМ-53  
База даних: tennis_club (PostgreSQL)

## Початковий стан

Спочатку підключив Prisma до вже існуючої бази тенісного клубу і виконав npx prisma db pull. У файл prisma/schema.prisma автоматично завантажилися всі 7 початкових таблиць: client, court, coach, equipment, booking, booking_equipment і payment.

Щоб не видаляти старі дані, зафіксував початковий стан бази як базову міграцію 0_init за допомогою npx prisma migrate diff та npx prisma migrate resolve --applied 0_init.

## Міграція 1: додавання таблиці review

Папка: prisma/migrations/20261128132329_add_review_table/  
Команда: npx prisma migrate dev --name add-review-table

Додав нову таблицю review, щоб клієнти могли залишати оцінку та коментар про корти. Таблиця зв'язана зовнішніми ключами з client і court.

Було: таблиці відгуків не було.  
Стало (schema.prisma):

```prisma
model review {
  review_id  Int      @id @default(autoincrement())
  client_id  Int
  court_id   Int
  rating     Int
  comment    String?
  created_at DateTime @default(now()) @db.Timestamp(6)
  client     client   @relation(fields: [client_id], references: [client_id], onDelete: NoAction, onUpdate: NoAction)
  court      court    @relation(fields: [court_id], references: [court_id], onDelete: NoAction, onUpdate: NoAction)
}
```

У моделях client і court також додав зворотний зв'язок review review[].

## Міграція 2: додавання поля is_active у court

Папка: prisma/migrations/20261128132440_add_court_is_active/  
Команда: npx prisma migrate dev --name add-court-is-active

Додав у таблицю court поле is_active, щоб можна було відключати корт на ремонт, не видаляючи його з бази. Поставив @default(true), тому що в таблиці вже є 5 записів і без значення за замовчуванням обов'язкову колонку додати не вийде.

Було (model court):

```prisma
  surface_type String    @db.VarChar(20)
  is_indoor    Boolean   @default(false)
  hourly_rate  Decimal   @db.Decimal(10, 2)
```

Стало (model court):

```prisma
  surface_type String    @db.VarChar(20)
  is_indoor    Boolean   @default(false)
  is_active    Boolean   @default(true)
  hourly_rate  Decimal   @db.Decimal(10, 2)
```

## Міграція 3: видалення поля is_indoor із court

Папка: prisma/migrations/20261128132746_drop_court_is_indoor/  
Команда: npx prisma migrate dev --name drop-court-is-indoor

Видалив поле is_indoor з таблиці court, бо воно більше не потрібне. Під час міграції Prisma попередила, що в колонці є 5 заповнених значень і вони видаляться. Після підтвердження міграція пройшла без помилок.

Було (model court):

```prisma
  surface_type String    @db.VarChar(20)
  is_indoor    Boolean   @default(false)
  is_active    Boolean   @default(true)
  hourly_rate  Decimal   @db.Decimal(10, 2)
```

Стало (model court):

```prisma
  surface_type String    @db.VarChar(20)
  is_active    Boolean   @default(true)
  hourly_rate  Decimal   @db.Decimal(10, 2)
```

## Перевірка

Через Prisma Studio (npx prisma studio) відкрив таблицю review і додав нові записи з прив'язкою до client і court. Поля review_id та created_at заповнилися автоматично. У таблиці court перевірив, що з'явилося поле is_active зі значенням true, а is_indoor зникло.

У pgAdmin перевірив таблицю _prisma_migrations: там відображаються всі 4 записи (0_init і три нові міграції).

## Висновок

У цій лабораторній роботі я підключив Prisma ORM до бази tennis_club, підтягнув існуючу схему через db pull і провів 3 окремі міграції: створення нової таблиці, додавання поля та видалення поля. Усі зміни збереглися у папці prisma/migrations і зафіксувалися в таблиці _prisma_migrations, а результат я перевірив у Prisma Studio.