# Лабораторна робота №6: Міграція  

Із текстовою схемою бази даних та ER-діаграмою можна ознайомитись в [datamodel.md](.\data-model.md) та [ERD.mmd](.\ERD.mmd).
Файли міграції знаходяться за шляхом [../prisma/migrations](../prisma/migrations)

## Короткий опис
У ході виконання роботи існуючу базу даних PostgreSQL онлайн-бібліотеки було підключено до Prisma ORM, виконано інтроспекцію початкової схеми (`prisma db pull`), створено базову міграцію (Baseline) та послідовно застосовано 3 ізольовані міграції схеми за допомогою `prisma migrate dev`.

## Baseline

Після налаштування підключення до PostgreSQL виконано інтроспекцію 13 існуючих таблиць у prisma/schema.prisma:

```
npx prisma db pull
```

Для збереження наявних даних у базі без скидання схеми створено початкову міграцію 0_init та позначено її як застосовану:

```
npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script -o prisma/migrations/0_init/migration.sql
npx prisma migrate resolve --applied 0_init
```
