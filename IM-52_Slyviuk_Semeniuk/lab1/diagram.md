# ER-діаграма: мережа фітнес-клубів

```mermaid
erDiagram
    CLUB {
        int club_id PK
        varchar name "NOT NULL"
        varchar address "NOT NULL"
        varchar phone "NOT NULL"
    }
    CLIENT {
        int client_id PK
        varchar first_name "NOT NULL"
        varchar last_name "NOT NULL"
        varchar phone UK "NOT NULL"
        varchar email UK "NOT NULL"
        date birth_date
        date registration_date "NOT NULL"
    }
    MEMBERSHIP {
        int membership_id PK
        int client_id FK
        int club_id FK
        varchar type "monthly / quarterly / yearly"
        numeric price "> 0"
        date start_date "NOT NULL"
        date end_date "> start_date"
    }
    PAYMENT {
        int payment_id PK
        int membership_id FK
        numeric amount "> 0"
        date payment_date "NOT NULL"
        varchar method "cash / card"
    }
    TRAINER {
        int trainer_id PK
        int club_id FK
        varchar first_name "NOT NULL"
        varchar last_name "NOT NULL"
        varchar specialization "NOT NULL"
        varchar phone UK "NOT NULL"
    }
    GROUPCLASS {
        int class_id PK
        int club_id FK
        int trainer_id FK
        varchar name "NOT NULL"
        timestamp start_time "NOT NULL"
        smallint duration_minutes "> 0"
        smallint max_participants "> 0"
    }
    BOOKING {
        int booking_id PK
        int client_id FK
        int class_id FK
        timestamp booked_at "NOT NULL"
        varchar status "booked / attended / cancelled"
    }

    CLIENT ||--o{ MEMBERSHIP : "buys"
    CLUB ||--o{ MEMBERSHIP : "sells"
    MEMBERSHIP ||--|{ PAYMENT : "is paid by"
    CLUB ||--o{ TRAINER : "employs"
    CLUB ||--o{ GROUPCLASS : "hosts"
    TRAINER ||--o{ GROUPCLASS : "leads"
    CLIENT ||--o{ BOOKING : "makes"
    GROUPCLASS ||--o{ BOOKING : "has"
```