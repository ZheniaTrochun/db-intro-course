# Lab 5 — Нормалізація БД (1NF–3NF)

## 🇺🇦 Українською

Аналіз схеми на нормальні форми та практичне лікування денормалізації. Головна схема VideoHub перевірена запитами й формально описана через функціональні залежності: 1NF (нуль колонок-масивів), 2NF (атрибути композитних ключів залежать від повної пари), 3NF (атрибути автора живуть у User) — чисто за дизайном. Ненормалізований стан відтворено на копії реальних даних (`VideoDenormalized`: теги списком, складена категорія, транзитивні атрибути автора), і ця сама таблиця проходить неперервний конвейєр UNF → 1NF → 2NF → 3NF з матеріалізацією кожного етапу: `VideoFlat` (повторювана група розгорнута в рядки — складений ключ народжується сам), `VideoMain`/`VideoTagLink` (декомпозиція часткових залежностей з доведенням без втрат через EXCEPT = 0/0), `Author`/`VideoFinal` (усунення транзитивної з FK). Результати перенесені у робочу схему: `Video` набуває атомарних `category`/`subcategory` через ALTER (ADD → backfill), а `Tag`/`VideoTag` наповнюються напряму з доведеного конвейєра — INSERT 0 19. Фінальна 3NF-структура додатально зафіксована у `normalized_schema.sql` та на оновленій ER-діаграмі.

### Файли

- `queries.sql` — аналіз схеми + ненормалізована таблиця + діагностика + конвейєр UNF→1NF→2NF→3NF + перенесення у робочу схему + верифікація
- `normalized_schema.sql` — канонічний DDL фінальної 3NF-схеми (7 таблиць)
- `er_normalized.mmd` — Mermaid-вихідник оновленої ER-діаграми
- `tasks.md` — завдання лабораторної
- `normalization.md` / `normalization.pdf` — required-звіт за формулюванням завдання
- `report_lab5.md` / `report_lab5.pdf` — той самий звіт у попередньому форматі назви
- `screenshots/` — скріншоти виконання в pgAdmin

---

## 🇬🇧 English

Schema normalization analysis and hands-on denormalization treatment. The main VideoHub schema is verified by queries and described through functional dependencies: 1NF (zero array columns), 2NF (composite-key attributes depend on the full pair), 3NF (author attributes live in User) — clean by design. The unnormalized state is reproduced on a copy of real data (`VideoDenormalized`: comma-list tags, composite category, transitive author attributes), and that very table passes a continuous UNF → 1NF → 2NF → 3NF pipeline with every stage materialized: `VideoFlat` (repeating group flattened into rows — the composite key emerges naturally), `VideoMain`/`VideoTagLink` (partial-dependency decomposition with a lossless proof via EXCEPT = 0/0), `Author`/`VideoFinal` (transitive removal with a real FK). Results are transferred into the working schema: `Video` gains atomic `category`/`subcategory` via ALTER (ADD → backfill), and `Tag`/`VideoTag` are populated directly from the proven pipeline — INSERT 0 19. The final 3NF structure is also fixed in `normalized_schema.sql` and an updated ER diagram.

### Files

- `queries.sql` — schema analysis + unnormalized table + diagnostics + UNF→1NF→2NF→3NF pipeline + transfer into the working schema + verification
- `normalized_schema.sql` — canonical DDL of the final 3NF schema (7 tables)
- `er_normalized.mmd` — Mermaid source of the updated ER diagram
- `tasks.md` — lab assignment
- `normalization.md` / `normalization.pdf` — required report artifact per assignment wording
- `report_lab5.md` / `report_lab5.pdf` — same report in the previous naming format
- `screenshots/` — execution screenshots from pgAdmin
