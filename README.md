# Shawarmap

Backend для платформи пошуку, огляду й оцінки закладів, що продають шаурму, буріто, донер-кебаб та подібні страви. Курсова робота з баз даних: PostgreSQL, нормалізована схема (3НФ), транзакційні сценарії, аналітичні SQL-запити, інтеграційні тести, Docker Compose.

HTTP API немає: кожен сценарій це TypeScript-функція в `src/<зріз>/`, яку викликають тести та демо-скрипт `src/demo.ts` (узгоджено з викладачем).

## Команда

| Учасник | Зріз |
|---|---|
| Олег | Заклади й модерація (`src/venues`) |
| Андрій | Відгуки й коментарі (`src/reviews`) |
| Роман | Власники, реклама, акаунти (`src/business`) + каркас проєкту |

Хто що зробив: [docs/CONTRIBUTIONS.md](docs/CONTRIBUTIONS.md).

## Технологічний стек

- TypeScript 7, Node.js 24 (образ `node:24-slim` у `Dockerfile`)
- PostgreSQL 17
- Prisma ORM 8 (rc) через `@prisma/orm-postgres` для типізованих запитів: `db.orm.public.<Модель>`
- `pg` для складних аналітичних запитів (CTE, віконні функції) з параметризацією
- Vitest для тестів
- Docker Compose

## Налаштування

1. Клонуйте репозиторій.
2. Створіть `.env` на основі `.env.example`:
   ```bash
   cp .env.example .env
   ```
   Для запуску з хоста (без контейнера застосунку) значення мають збігатися з `docker-compose.yml`:
   ```
   DATABASE_URL="postgresql://postgres:password123@localhost:5432/shawarmap_db?schema=public"
   TEST_DATABASE_URL="postgresql://postgres:password123@localhost:5432/shawarmap_test?schema=public"
   ```
3. Встановіть залежності (для запуску поза Docker): `npm ci`.

## Запуск застосунку

Усе в контейнерах (міграції, сід, демо-скрипт):

```bash
docker compose up --build
```

Контейнер `app` по черзі виконує `npm run db:migrate`, `npm run db:seed` і `npm run demo`. pgAdmin доступний на http://localhost:8080.

Локально (база в Docker, застосунок на хості):

```bash
docker compose up -d db
npm run db:migrate    # застосовує migrations/*.sql і підписує базу для Prisma (prisma db sign)
npm run db:seed       # очищає таблиці й завантажує seed/seed.sql в одній транзакції
npm run demo          # викликає сценарії всіх зрізів
```

### Що виводить `npm run demo`

Три секції: «Venues and moderation», «Reviews and comments», «Owners, promotions, accounts». У кожній секції демо-функція зрізу викликає його сценарії (створення, оновлення, видалення, вибірки, аналітика) і друкує результати.

## Запуск тестів

```bash
docker compose run --rm tests                                            # усі тести в контейнері
docker compose run --rm tests npx vitest run test/integration/venues.test.ts   # один файл
npm test                                                                 # локально (потрібна запущена БД)
npm run test:unit                                                        # лише модульні
npm run test:coverage                                                    # покриття
```

Інтеграційні тести працюють з окремою базою `shawarmap_test` (її створює `test/global-setup.ts`, міграції накочуються автоматично). Між тестами всі таблиці очищаються (`TRUNCATE ... RESTART IDENTITY CASCADE`), дані створюються фабриками з `test/helpers/factories.ts`.

## Структура проєкту

```
migrations/          SQL-міграції: 001_initial_schema.sql (25 таблиць, 7 тригерів), 002_add_indexes.sql (5 індексів під запити)
seed/seed.sql        демо-дані
scripts/             запускач міграцій і сіду (pg)
src/prisma/          контракт Prisma 8 (contract.prisma, contract.json, contract.d.ts) і клієнт db.ts
src/shared/          errors.ts (типізовані помилки), tx.ts (withTransaction), sql.ts (параметризований SQL)
src/venues/          зріз: заклади й модерація
src/reviews/         зріз: відгуки й коментарі
src/business/        зріз: власники, реклама, акаунти
src/demo.ts          демо-скрипт
test/integration/    інтеграційні тести (реальна БД)
test/unit/           модульні тести (без БД)
test/helpers/        очищення БД, фабрики
docs/                schema.md, queries.md, orm-cheatsheet.md
```

У кожному зрізі: `validators.ts` (чисті функції, без БД), `service.ts` (бізнес-логіка й транзакції), `analytics.ts` / `repository.ts` (запити), `demo.ts`. Роль `models/` виконує `src/prisma/contract.prisma`.

## Правила коду

1. Транзакції лише через `withTransaction(async (tx) => ...)`, а всередині лише `tx`, ніколи `db`: інакше запит піде поза транзакцією.
2. Сирий SQL лише через `sql(text, params)` з `$1, $2...` і масивом параметрів. Конкатенація значень у рядок заборонена (захист від SQL-ін'єкцій).
3. Помилки лише типи з `src/shared/errors.ts` (`ValidationError`, `NotFoundError`, `ConflictError`, `ForeignKeyError`, `ForbiddenError`). Помилки БД перетворюються за SQLSTATE.
4. Схема заморожена: змінюємо лише через новий файл у `migrations/`. `prisma migrate dev` не запускаємо.
5. Типи в ORM: `price`, `visitedOn`, `opensAt`, `closesAt`, `statDate` це рядки; `createdAt` та інші `timestamptz` це `Date`.

Шпаргалка по ORM: [docs/orm-cheatsheet.md](docs/orm-cheatsheet.md).

## Документація

- [docs/schema.md](docs/schema.md): схема БД, ER-діаграма, рішення щодо дизайну
- [docs/queries.md](docs/queries.md): складні запити з поясненнями
- [docs/CONTRIBUTIONS.md](docs/CONTRIBUTIONS.md): внесок кожного учасника

## Приклад використання

```ts
import { proposeVenue } from './src/venues';

const venue = await proposeVenue({
  cityId: 1, createdBy: 2,
  name: 'Нова шаурмічна', description: '...', address: 'вул. Прикладна, 1',
  latitude: 50.45, longitude: 30.52, phone: '+380000000000', website: 'https://example.com',
  typeIds: [1], featureIds: [1],
  hours: [{ weekday: 1, opensAt: '09:00:00', closesAt: '21:00:00' }],
  menu: [{ name: 'Шаурма', description: 'класична', price: '120.00' }],
});
```
