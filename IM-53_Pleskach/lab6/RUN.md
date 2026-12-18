# Як запустити ЛР6

Потрібно: Node.js 18 або новіший, PostgreSQL з базою бібліотеки після ЛР5.

## 1. Підготовка

```bash
npm install
cp .env.example .env      # у Windows: copy .env.example .env
```

У `.env` вкажіть свій пароль і назву бази. База має бути в стані після ЛР5.
Якщо її немає, створіть порожню базу `library` і виконайте в ній `lab5_schema.sql` з ЛР5.

## 2. Аналіз існуючої схеми

```bash
npx prisma db pull --print
```

Ключ `--print` виводить схему на екран і не перезаписує готовий `prisma/schema.prisma`.
Результат має збігатися з `docs/schema-history/0_after_db_pull.prisma`.

## 3. Варіант А - застосувати готові міграції (швидко)

```bash
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma migrate status
```

## 3. Варіант Б - створити міграції самостійно через migrate dev

Цей варіант повністю повторює хід роботи із завдання.

1. Видаліть три папки `prisma/migrations/2026...` (залишіть `0_init` і `migration_lock.toml`).
2. Позначте базову міграцію: `npx prisma migrate resolve --applied 0_init`.
3. Скопіюйте `docs/schema-history/0_after_db_pull.prisma` у `prisma/schema.prisma`.
4. Для кожного кроку скопіюйте відповідний файл з `docs/schema-history/` у `prisma/schema.prisma` і виконайте:

```bash
# крок 1 (1_add_reservation_table.prisma)
npx prisma migrate dev --create-only --name add-reservation-table
# допишіть у згенерований migration.sql два CHECK-обмеження
# (див. migration-notes.md, розділ 3), потім:
npx prisma migrate dev

# крок 2 (2_add_member_email_notifications.prisma)
npx prisma migrate dev --name add-member-email-notifications

# крок 3 (3_drop_member_address.prisma)
npx prisma migrate dev --name drop-member-address
```

Перед кожним застосуванням перегляньте згенерований SQL. Якщо Prisma додасть рядок
`DROP INDEX "uq_loan_active_copy"` (вона не підтримує часткові індекси), видаліть його:
цей індекс потрібен базі.

Нові папки отримають інші мітки часу - це нормально, SQL має збігатися з
папками з цього репозиторію.

## 4. Перевірка

```bash
npx prisma generate
npm run check                # бронювання, нове поле, відсутність address
npm run show                 # таблиця reservation та історія _prisma_migrations
npx prisma db pull --print   # схема бази після міграцій
```
