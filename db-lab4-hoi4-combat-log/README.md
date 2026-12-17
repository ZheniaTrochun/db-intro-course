# Лабораторна робота №4. Аналітичні SQL-запити (OLAP)

Набір із 12 аналітичних запитів до бази `hoi4_combat_log`: агрегації з `GROUP BY` і `HAVING`, чотири види `JOIN` (`INNER`, `LEFT`, `RIGHT`, `FULL OUTER`) та підзапити у `WHERE`, `SELECT` і `HAVING`.

## Файли в каталозі

- `olap_queries.sql`: 12 аналітичних запитів.
- `results/olap_output.txt`: вивід виконання скрипту в `psql`.
- `REPORT.md`: пояснення кожного запиту й короткий аналіз результатів.

## Порядок запуску

Запускається поверх чистої бази з Лаби 2 (`schema.sql` + `seed.sql`):

```bash
psql -U postgres -d hoi4_combat_log -f olap_queries.sql
```
