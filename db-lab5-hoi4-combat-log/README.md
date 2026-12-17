# Лабораторна робота №5. Нормалізація бази даних (3НФ)

Приведення схеми `hoi4_combat_log` із Лаби 2 (9 таблиць) до третьої нормальної форми (14 таблиць).

## Файли в каталозі

- `normalization.md`: аудит аномалій, функціональні залежності, покроковий перехід `1НФ -> 2НФ -> 3НФ` та оновлена ER-діаграма.
- `normalize.sql`: транзакційна міграція існуючої бази Лаби 2 до 3НФ через `ALTER TABLE` зі збереженням даних.
- `schema_3nf.sql`: чистий DDL-скрипт фінальної 3НФ-схеми.
- `diagrams/er-diagram-3nf.png` та `diagrams/er-diagram-3nf.mmd`: оновлена ER-діаграма після нормалізації.
- `results/normalization_output.txt`: вивід виконання `normalize.sql` у `psql`.

## Порядок запуску

```bash
psql -U postgres -d hoi4_combat_log -f normalize.sql
```
