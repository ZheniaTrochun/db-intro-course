# Лабораторна робота №6 — Prisma migrations

Предметна область: система медичної клініки `medical_clinic`.

У `prisma/` є початкова схема, фінальна схема, baseline та три послідовні SQL-міграції. `migration-notes.md` описує зміни та запуск. `scripts/verify.js` перевіряє Prisma Client, `scripts/verify.sql` дає еквівалент для SQL клієнта.

Потрібні Node.js і PostgreSQL зі схемою ЛР5. Налаштуй `.env` на основі `.env.example`, потім дивись порядок команд у `migration-notes.md`. Baseline позначається застосованим до вже наявної бази; його не запускають поверх таблиць.
