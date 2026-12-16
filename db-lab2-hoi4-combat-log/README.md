# Лабораторна робота №2. Схема PostgreSQL (DDL)

Реалізація ER-моделі журналу боїв і втрат (Hearts of Iron IV, Theater Combat Log) у PostgreSQL.

## Файли в каталозі

- `schema.sql`: створення 9 таблиць з первинними і зовнішніми ключами, обмеженнями `NOT NULL`, `UNIQUE`, `CHECK` та значеннями `DEFAULT`.
- `seed.sql`: заповнення таблиць тестовими даними (від 5 до 24 рядків у кожній).
- `inspect.sql`: перевірочні запити `COUNT(*)` та `SELECT *` по всіх таблицях.
- `results/inspect.txt`: збережений вивід виконання `inspect.sql` у `psql`.
- `REPORT.md`: опис таблиць, ключів, обмежень і результатів перевірки.

## Порядок запуску

```bash
psql -U postgres -d hoi4_combat_log -f schema.sql
psql -U postgres -d hoi4_combat_log -f seed.sql
psql -U postgres -d hoi4_combat_log -f inspect.sql
```
