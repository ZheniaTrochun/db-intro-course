# ER-діаграма: система керування комп'ютерним клубом

```mermaid
erDiagram
    direction LR
    zone ||--o{ computer : "містить"
    zone ||--o{ tariff : "має тарифи"
    client ||--o{ gaming_session : "відкриває"
    computer ||--o{ gaming_session : "використовується в"
    tariff ||--o{ gaming_session : "застосовується до"
    computer ||--o{ computer_game : "має встановлені"
    game ||--o{ computer_game : "встановлена на"
    gaming_session ||--o{ session_product : "включає"
    product ||--o{ session_product : "продається в"

    client {
        int client_id PK
        varchar(100) full_name
        varchar(20) phone UK
        varchar(100) email UK
        date birth_date
        date registered_at
    }

    zone {
        int zone_id PK
        varchar(50) name UK
        text description
    }

    computer {
        int computer_id PK
        int zone_id FK
        varchar(20) inventory_number UK
        varchar(50) cpu
        varchar(50) gpu
        int ram_gb
        varchar(20) status
    }

    tariff {
        int tariff_id PK
        int zone_id FK
        varchar(50) name
        decimal price_per_hour
        boolean is_active
    }

    gaming_session {
        int session_id PK
        int client_id FK
        int computer_id FK
        int tariff_id FK
        timestamp started_at
        timestamp ended_at
        decimal hourly_price_at_start
    }

    game {
        int game_id PK
        varchar(100) title UK
        varchar(50) genre
        int age_rating
    }

    computer_game {
        int computer_id PK, FK
        int game_id PK, FK
        date installed_at
        varchar(20) version
    }

    product {
        int product_id PK
        varchar(100) name UK
        varchar(50) category
        decimal price
        int stock_quantity
    }

    session_product {
        int session_id PK, FK
        int product_id PK, FK
        int quantity
        decimal price_at_sale
    }
```
