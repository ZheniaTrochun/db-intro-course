# Додаткові матеріали до лабораторної №5

## ER-діаграма

```mermaid
erDiagram
    CUSTOMERS ||--o{ MEMBERSHIPS : owns
    MEMBERSHIPS ||--o{ PAYMENTS : has
    TRAINERS ||--o{ TRAININGS : leads
    CUSTOMERS ||--o{ ENROLLMENTS : registers
    TRAININGS ||--o{ ENROLLMENTS : includes

    CUSTOMERS {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar phone
        varchar email
        date registration_date
        boolean is_active
    }
    TRAINERS {
        int trainer_id PK
        varchar first_name
        varchar last_name
        varchar phone
        varchar specialization
    }
    MEMBERSHIPS {
        int membership_id PK
        int customer_id FK
        varchar type
        date start_date
        date end_date
        numeric price
        varchar status
    }
    PAYMENTS {
        int payment_id PK
        int membership_id FK
        date payment_date
        numeric amount
        varchar payment_method
    }
    TRAININGS {
        int training_id PK
        int trainer_id FK
        varchar training_name
        date training_date
        time start_time
        int duration_minutes
        int capacity
    }
    ENROLLMENTS {
        int enrollment_id PK
        int customer_id FK
        int training_id FK
        date enrollment_date
        varchar attendance_status
    }
```

## SQL для перевірки структури

У ході аналізу не було знайдено порушень 1НФ, 2НФ або 3НФ. Тому команди ALTER TABLE для зміни структури не додаються: вони не потрібні, а штучне перенесення полів не покращило б нормалізацію.

Нижче наведені запити PostgreSQL, якими можна перевірити наявність ключів у схемі:

```sql
-- Перелік первинних та зовнішніх ключів.
SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'public'
  AND constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY')
ORDER BY table_name, constraint_type;

-- Перевірка унікального обмеження запису на тренування.
SELECT conname, pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'enrollments'::regclass AND contype = 'u';

-- Перелік зовнішніх зв'язків між таблицями.
SELECT tc.table_name, kcu.column_name,
       ccu.table_name AS referenced_table,
       ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.constraint_schema = kcu.constraint_schema
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
 AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
ORDER BY tc.table_name;
```

Запити не змінюють дані. Вони дають змогу перевірити обмеження, на яких побудована структура бази.
