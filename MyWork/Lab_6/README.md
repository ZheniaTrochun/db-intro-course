# Lab 6 — Міграції схем (Prisma ORM)

## 🇺🇦 Українською

Управління схемою БД через **міграції Prisma ORM**: декларативна схема в `schema.prisma` (моделі, відношення, `@map`/`@@map`, `onDelete: Cascade`/`SetNull`) і чотири версійовані міграції — `init` → додано `Video.duration` → додано `Category` з `ON DELETE SET NULL` → видалено застаріле `User.banner`. Плюс `seed.sql` для наповнення, `test.js` для insert/query через Prisma Client та Prisma Studio як GUI-переглядач.

### Файли

- `prisma/schema.prisma` — моделі User, Video, Comment, Like, Subscription, Category
- `prisma/migrations/` — чотири міграції з SQL-файлами
- `prisma/seed.sql` — тестові дані (5 користувачів, відео, коментарі, лайки, підписки)
- `test.js` — перевірка insert + query через `@prisma/client`
- `package.json` — залежності та npm-скрипти
- `.env.example` — шаблон `DATABASE_URL` (реальний `.env` у `.gitignore`)
- `tasks.md` — завдання лабораторної
- `migration-notes.md` / `migration-notes.pdf` — required-звіт за формулюванням завдання
- `report_lab6.md` / `report_lab6.pdf` — той самий звіт у попередньому форматі назви
- `screenshots/` — Prisma Studio та migrate-команди

---

## 🇬🇧 English

Database schema management via **Prisma ORM migrations**: a declarative `schema.prisma` (models, relations, `@map`/`@@map`, `onDelete: Cascade`/`SetNull`) and four versioned migrations — `init` → added `Video.duration` → added `Category` with `ON DELETE SET NULL` → dropped legacy `User.banner`. Plus `seed.sql` for test data, `test.js` for insert/query through Prisma Client, and Prisma Studio as a GUI browser.

### Files

- `prisma/schema.prisma` — User, Video, Comment, Like, Subscription, Category models
- `prisma/migrations/` — four migrations with SQL files
- `prisma/seed.sql` — test data (5 users, videos, comments, likes, subscriptions)
- `test.js` — insert + query verification through `@prisma/client`
- `package.json` — dependencies and npm scripts
- `.env.example` — `DATABASE_URL` template (real `.env` is gitignored)
- `tasks.md` — lab assignment
- `migration-notes.md` / `migration-notes.pdf` — required report artifact per assignment wording
- `report_lab6.md` / `report_lab6.pdf` — same report in the previous naming format
- `screenshots/` — Prisma Studio and migrate commands
