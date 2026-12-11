# Скріншоти для Lab 5

Після виконання SQL-запитів у PostgreSQL потрібно зберегти такі скріншоти:

1. `01_raw_table.png` - результат `SELECT * FROM video_catalog_raw ORDER BY title;`. Має бути видно `author_username` і `category_list`.
2. `02_1nf.png` - результат вибірки з `video_catalog_1nf`, де кожна категорія знаходиться в окремому рядку.
3. `03_2nf_video.png` - результат вибірки з `video_2nf`.
4. `04_2nf_categories.png` - результат вибірки з `video_category_2nf`.
5. `05_alter_table.png` - виконання фінальної частини нормалізації зі створенням `categories`, `video_categories` та видаленням `category_list`.
6. `06_normalized.png` - фінальний JOIN `videos`, `users`, `video_categories` і `categories` після переходу до 3NF.

