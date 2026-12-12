# Лабораторна робота №6: міграції схеми за допомогою Prisma ORM

**Виконав:** Єремов Дмитро Миколайович, ІМ-51  
**Формат виконання:** індивідуально  
**Предметна область:** інтернет-магазин електроніки

## Файли

- `prisma/schema.prisma` — фінальна схема Prisma (після `db pull` і трьох змін).
- `prisma/migrations/` — `0_init` (baseline), `add_reviews_table`, `add_product_is_available`, `drop_product_name`, `migration_lock.toml`.
- `migration-notes.md` — звіт: що змінено в кожній міграції, фрагменти «до/після», SQL, перевірка.
- `scripts/verify.js` — перевірка через Prisma Client (вставка й запит даних у нових/змінених таблицях).
- `scripts/verify.sql` — та сама перевірка чистим SQL для pgAdmin/psql.
- `verification.txt` — результат виконання міграцій і перевірки в PostgreSQL 16.
- `package.json`, `.env.example` — залежності та налаштування підключення.

## Порядок запуску

Потрібні Node.js 18+ і PostgreSQL зі схемою з лабораторної №5 (`db-lab5-electronics/schema_3nf.sql`).

```bash
npm install
cp .env.example .env            # за потреби змініть логін/пароль/базу
npx prisma migrate resolve --applied 0_init   # baseline: база вже існує
npx prisma migrate deploy       # застосує 3 міграції
npx prisma generate
npm run verify                  # node scripts/verify.js
npx prisma migrate status       # перевірка, що всі міграції застосовані
```

Очікуваний результат `npm run verify`: створено відгук, у ThinkPad `is_available = false`, у таблиці каталогу немає поля `name`, оцінку 6 відхилено базою.

Без Node.js можна виконати SQL з `prisma/migrations/*/migration.sql` (крім `0_init`) по черзі, з `search_path = electronics_store`, а потім `scripts/verify.sql`.
