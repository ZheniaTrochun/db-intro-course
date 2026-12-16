# Лабораторна робота №6. Міграції схем (Prisma ORM)

Еволюція нормалізованої 3НФ-схеми `hoi4_combat_log` за допомогою Prisma ORM (`prisma db pull`, baseline-міграція та три ізольовані міграції через Prisma Migrate).

## Файли в каталозі

- `prisma/schema.prisma`: фінальна схема Prisma після інтроспекції та трьох міграцій.
- `prisma/migrations/`: історія міграцій (`0_init` + 3 послідовні міграції з SQL-файлами та `migration_lock.toml`).
- `verify.js`: скрипт перевірки через `@prisma/client` (додавання запису в нову таблицю, оновлення нового поля, читання пов'язаних даних).
- `results/migrate_status.txt` та `results/client_output.txt`: вивід `prisma migrate status` і виконання `node verify.js`.
- `migration-notes.md`: документація кожної міграції з фрагментами коду до і після.

## Порядок запуску

1. Скопіювати `.env.example` у `.env` і перевірити `DATABASE_URL`.
2. Встановити залежності та перевірити статус міграцій:

```bash
npm install
npx prisma generate
npx prisma migrate status
npm run verify
```
