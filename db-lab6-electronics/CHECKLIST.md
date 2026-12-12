# Checklist перед здачею

- [x] Prisma ініціалізовано для PostgreSQL, `DATABASE_URL` вказує на базу лаби №5 (`.env.example`).
- [x] Початкову схему отримано через `prisma db pull`, зафіксовано baseline `0_init`.
- [x] Додано нову таблицю (`reviews`) — окрема міграція.
- [x] Змінено наявну таблицю (`products.is_available`) — окрема міграція.
- [x] Видалено стовпець (`products.name`) — окрема міграція.
- [x] `prisma/schema.prisma`, уся тека `prisma/migrations/` і `migration_lock.toml` у репозиторії.
- [x] `migration-notes.md` описує кожну міграцію з фрагментами «до/після» і SQL.
- [x] Є скрипт Prisma Client (`scripts/verify.js`), що вставляє й читає дані в нових/змінених таблицях.
- [x] Міграції виконано в PostgreSQL 16, результат у `verification.txt`.
