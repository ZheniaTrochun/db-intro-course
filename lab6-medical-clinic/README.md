# Лабораторна робота №6: міграції схеми через Prisma ORM

**Предметна область:** система обліку амбулаторних прийомів (`medical_clinic`).

У роботі схема з лабораторної №5 розвивається трьома послідовними міграціями Prisma: email пацієнтів переноситься в окрему таблицю, до лікарів додається ознака доступності для нових пацієнтів, а старе поле email видаляється після копіювання даних.

## Файли

- `prisma/schema.initial.prisma` — початкова Prisma-модель схеми після ЛР5.
- `prisma/schema.prisma` — фінальна схема після трьох змін.
- `prisma/migrations/0_init/migration.sql` — baseline, що описує стан БД після ЛР5, включно з PostgreSQL обмеженнями й тригерами.
- `prisma/migrations/20261219090000_add_patient_emails/` — таблиця контактних адрес і перенесення наявних email.
- `prisma/migrations/20261219091000_add_doctor_availability/` — поле доступності лікаря з типовим значенням `true`.
- `prisma/migrations/20261219092000_drop_patients_email/` — видалення старого поля після перенесення адрес.
- `migration-notes.md` — звіт із метою, середовищем, описом міграцій і перевірки.
- `scripts/verify.js` — демонстрація Prisma Client: upsert контакту, оновлення лікаря та читання пацієнтів із прийомами.
- `scripts/verify.sql` — відповідні запити для pgAdmin або psql.
- `package.json` — Prisma CLI, Prisma Client і команди проєкту.
- `.env.example` — шаблон URL підключення без пароля.

## Середовище

- Node.js 18 або новіший;
- PostgreSQL 17.5 (у курсі використовується Docker);
- Prisma ORM 6;
- схема `medical_clinic` та тестові записи з лабораторної роботи №5.

## Налаштування

Створи локальний файл середовища з шаблону та вкажи дані свого PostgreSQL-підключення:

```powershell
Copy-Item .env.example .env
```

У `.env` потрібно замінити `YOUR_PASSWORD`. Параметр `?schema=medical_clinic` у `DATABASE_URL` вибирає схему клініки. Не додавай локальний `.env` із паролем до Git.

## Як застосувати міграції до наявної бази ЛР5

Baseline фіксує вже наявну структуру, тому його не можна запускати поверх створених таблиць. Спочатку познач його застосованим, а тоді застосуй три нові міграції:

```bash
npm install
npx prisma generate
npx prisma migrate resolve --applied 0_init
npx prisma migrate deploy
npx prisma migrate status
```

Команда `migrate resolve` додає baseline до історії Prisma і не перебудовує таблиці. `migrate deploy` послідовно застосує нові зміни.

Якщо схема ще не приведена до фінального стану ЛР5, спочатку виконай `lab5-medical-clinic/migrate_to_3nf.sql` для збереження наявних даних або створи схему за допомогою `schema_3nf.sql` та `test_data_3nf.sql`. Після цього познач baseline застосованим і продовжуй кроки вище.

## Перевірка

Для демонстрації через Prisma Client виконай:

```bash
npm run verify
```

Скрипт використовує тестового пацієнта та лікаря з ID 1. Він додає або оновлює email, тимчасово змінює доступність лікаря, показує список пацієнтів із контактами та прийомами й повертає лікарю початкове значення доступності. Для перевірки без Node.js відкрий `scripts/verify.sql` у pgAdmin або виконай у psql.

Для перегляду таблиць у вебінтерфейсі Prisma Studio:

```bash
npx prisma studio
```

Результати запуску та опис міграцій наведені в `migration-notes.md`.
