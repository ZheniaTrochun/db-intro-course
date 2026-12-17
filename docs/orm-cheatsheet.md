# Prisma 8 ORM: перевірені виклики

Усе нижче перевірено на цьому проєкті. Модель доступна як `db.orm.public.<Модель>` (або `tx.orm.public.<Модель>` у транзакції).

## Читання

- `X.where({ f: v }).first()`: рядок або `null`
- `X.where(...).all()`: масив
- Фільтр-колбек: `X.where((r) => r.name.ilike('%ів%'))`, також `eq`, `gt`, `like`; порівняння дат `r.createdAt.gt(new Date(...))`
- Сортування лише колбеком: `.orderBy((r) => r.name.asc())` / `.desc()` (форма `{ name: 'asc' }` не працює)
- Пагінація: `.limit(n).offset(m)`
- Зв'язки: `.include('menuItems').include('workingHours')`
- Агрегат: `X.where(...).aggregate((a) => ({ n: a.count() }))`

## Запис

- `create(obj)`: повертає рядок
- `createAll([...])`: повертає масив
- `where(...).update(obj)`: повертає рядок
- `where(...).updateAndCount(obj)`: повертає кількість змінених рядків (зручно для оптимістичного блокування)
- `where(...).delete()` / `deleteAndCount()`

## Блокування й транзакції

- Транзакції лише через `withTransaction(async (tx) => ...)` з `src/shared/tx.ts`; усередині лише `tx`
- Песимістичне блокування: `tx.orm.public.X.where(...).forUpdate().first()`
- Оптимістичне: `where({ id, updatedAt }).updateAndCount({...})`, `0` означає конфлікт. Завжди задавайте `updatedAt: new Date()` явно (в БД мікросекунди, у JS мілісекунди)

## Складна аналітика

`sql(text, params)` з `src/shared/sql.ts`: лише `$1, $2...` і масив параметрів. `COUNT`/`SUM`/`AVG` приводьте в SQL (`::int`, `ROUND(x::numeric, 2)::float`).

## Типи значень

- Рядки: `price`, `visitedOn` (`'2026-03-02'`), `opensAt`/`closesAt` (`'10:00:00'`), `statDate`
- `Date`: `createdAt`, `updatedAt` та інші `timestamptz`
- Enum: рядкові літерали (`'approved'`, `'pending'`)

## Не працює

- `orderBy({ name: 'asc' })`
- `count()` поза `include(...)` (рахуйте через `aggregate` або `sql`)
- `db.raw.sql` разом з `db.query` / `db.execute`

## Помилки БД

Перетворюються на типи з `src/shared/errors.ts` за SQLSTATE: `23505` → `ConflictError`, `23503` → `ForeignKeyError`, `23514` → `ValidationError`. Тригери фото й скарг («must have exactly one target») → `ValidationError`.
