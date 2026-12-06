# Lab 5 — Нормалізація БД (1NF–3NF)

## 🇺🇦 Українською

Аналіз схеми на нормальні форми та практичне лікування денормалізації. Головна схема VideoHub перевірена запитами й формально описана через функціональні залежності: 1NF (нуль колонок-масивів), 2NF (атрибути композитних ключів залежать від повної пари), 3NF (атрибути автора живуть у User) — чисто за дизайном. Навмисно створені демонстраційні порушення: `VideoDenormalized` для 1NF/3NF і тимчасова `VideoTagDenormalized` для реального порушення 2NF на складеному ключі. Лікування: junction `Tag`/`VideoTag` для M:N, ALTER-хірургія за золотим правилом (ADD → split_part → DROP → RENAME), наповнення через CROSS JOIN з ON CONFLICT, верифікація — той самий інфо-контент через JOIN. Фінальна 3NF-структура додатально зафіксована у `normalized_schema.sql` та на оновленій ER-діаграмі.

### Файли

- `queries.sql` — аналіз схеми + «хворі» таблиці + діагностика 1NF/2NF/3NF + лікування + верифікація
- `normalized_schema.sql` — канонічний DDL фінальної 3NF-схеми (7 таблиць)
- `er_normalized.mmd` — Mermaid-вихідник оновленої ER-діаграми
- `tasks.md` — завдання лабораторної
- `normalization.md` / `normalization.pdf` — required-звіт за формулюванням завдання
- `report_lab5.md` / `report_lab5.pdf` — той самий звіт у попередньому форматі назви
- `screenshots/` — скріншоти виконання в pgAdmin

---

## 🇬🇧 English

Schema normalization analysis and hands-on denormalization treatment. The main VideoHub schema is verified by queries and described through functional dependencies: 1NF (zero array columns), 2NF (composite-key attributes depend on the full pair), 3NF (author attributes live in User) — clean by design. Deliberate violations are demonstrated separately: `VideoDenormalized` for 1NF/3NF and temporary `VideoTagDenormalized` for a real 2NF violation on a composite key. Treatment: `Tag`/`VideoTag` junction for M:N, ALTER surgery by the golden rule (ADD → split_part → DROP → RENAME), population via CROSS JOIN with ON CONFLICT, verification — the same info content via JOIN. The final 3NF structure is also fixed in `normalized_schema.sql` and an updated ER diagram.

### Files

- `queries.sql` — schema analysis + sick tables + 1NF/2NF/3NF diagnostics + treatment + verification
- `normalized_schema.sql` — canonical DDL of the final 3NF schema (7 tables)
- `er_normalized.mmd` — Mermaid source of the updated ER diagram
- `tasks.md` — lab assignment
- `normalization.md` / `normalization.pdf` — required report artifact per assignment wording
- `report_lab5.md` / `report_lab5.pdf` — same report in the previous naming format
- `screenshots/` — execution screenshots from pgAdmin
