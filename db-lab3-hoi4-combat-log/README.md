# Лабораторна робота №3. SQL OLTP (маніпулювання даними)

Транзакційні операції `SELECT`, `INSERT`, `UPDATE`, `DELETE` і перевірка `BEGIN` / `COMMIT` / `ROLLBACK` поверх бази даних `hoi4_combat_log` із Лаби 2.

## Файли в каталозі

- `oltp_queries.sql`: скрипт з усіма OLTP-запитами та перевірками до і після змін.
- `results/oltp_output.txt`: вивід виконання скрипту в `psql`.
- `REPORT.md`: опис кожного запиту, його мети й результату.

## Порядок запуску

Спершу розгортається база з Лаби 2 (`schema.sql` та `seed.sql`), після чого запускається скрипт:

```bash
psql -U postgres -d hoi4_combat_log -f oltp_queries.sql
```
