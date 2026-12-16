-- видаляємо всі таблиці (старі й нові)
DROP TABLE IF EXISTS session_product CASCADE;
DROP TABLE IF EXISTS computer_game CASCADE;
DROP TABLE IF EXISTS gaming_session CASCADE;
DROP TABLE IF EXISTS tariff CASCADE;
DROP TABLE IF EXISTS computer CASCADE;
DROP TABLE IF EXISTS product CASCADE;
DROP TABLE IF EXISTS game CASCADE;
DROP TABLE IF EXISTS client CASCADE;
DROP TABLE IF EXISTS zone CASCADE;

-- zone (тепер тут конфігурація комп'ютерів зони)
CREATE TABLE zone (
    zone_id     SERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    cpu         VARCHAR(50) NOT NULL,
    gpu         VARCHAR(50) NOT NULL,
    ram_gb      INTEGER     NOT NULL,
    CONSTRAINT chk_zone_ram CHECK (ram_gb > 0)
);

-- client (ПІБ розділено на три атрибути)
CREATE TABLE client (
    client_id     SERIAL PRIMARY KEY,
    last_name     VARCHAR(50)  NOT NULL,
    first_name    VARCHAR(50)  NOT NULL,
    middle_name   VARCHAR(50),
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    email         VARCHAR(100) UNIQUE,
    birth_date    DATE         NOT NULL,
    registered_at DATE         NOT NULL DEFAULT CURRENT_DATE,
    -- формат телефону
    CONSTRAINT chk_client_phone CHECK (phone ~ '^\+380[0-9]{9}$'),
    -- вік від 14 років
    CONSTRAINT chk_client_age CHECK (birth_date <= (registered_at - INTERVAL '14 years')::date)
);

-- game
CREATE TABLE game (
    game_id    SERIAL PRIMARY KEY,
    title      VARCHAR(100) NOT NULL UNIQUE,
    genre      VARCHAR(50)  NOT NULL,
    age_rating INTEGER      NOT NULL,
    CONSTRAINT chk_game_age_rating CHECK (age_rating IN (0, 12, 16, 18))
);

-- product
CREATE TABLE product (
    product_id     SERIAL PRIMARY KEY,
    name           VARCHAR(100)  NOT NULL UNIQUE,
    category       VARCHAR(50)   NOT NULL,
    price          NUMERIC(8,2)  NOT NULL,
    stock_quantity INTEGER       NOT NULL DEFAULT 0,
    CONSTRAINT chk_product_price CHECK (price >= 0),
    CONSTRAINT chk_product_stock CHECK (stock_quantity >= 0)
);

-- computer (cpu, gpu, ram_gb переїхали в zone)
CREATE TABLE computer (
    computer_id      SERIAL PRIMARY KEY,
    zone_id          INTEGER     NOT NULL REFERENCES zone (zone_id),
    inventory_number VARCHAR(20) NOT NULL UNIQUE,
    status           VARCHAR(20) NOT NULL DEFAULT 'working',
    CONSTRAINT chk_computer_status CHECK (status IN ('working', 'maintenance'))
);

-- tariff
CREATE TABLE tariff (
    tariff_id      SERIAL PRIMARY KEY,
    zone_id        INTEGER      NOT NULL REFERENCES zone (zone_id),
    name           VARCHAR(50)  NOT NULL,
    price_per_hour NUMERIC(8,2) NOT NULL,
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_tariff_price CHECK (price_per_hour > 0),
    -- назва тарифу унікальна в зоні
    CONSTRAINT uq_tariff_zone_name UNIQUE (zone_id, name)
);

-- gaming_session
CREATE TABLE gaming_session (
    session_id            SERIAL PRIMARY KEY,
    client_id             INTEGER      NOT NULL REFERENCES client (client_id),
    computer_id           INTEGER      NOT NULL REFERENCES computer (computer_id),
    tariff_id             INTEGER      NOT NULL REFERENCES tariff (tariff_id),
    started_at            TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at              TIMESTAMP,
    hourly_price_at_start NUMERIC(8,2) NOT NULL,
    CONSTRAINT chk_session_price CHECK (hourly_price_at_start > 0),
    CONSTRAINT chk_session_time CHECK (ended_at IS NULL OR ended_at > started_at)
);

-- один активний сеанс на комп'ютері
CREATE UNIQUE INDEX uq_session_active_computer
    ON gaming_session (computer_id) WHERE ended_at IS NULL;

-- один активний сеанс у клієнта
CREATE UNIQUE INDEX uq_session_active_client
    ON gaming_session (client_id) WHERE ended_at IS NULL;

-- computer_game
CREATE TABLE computer_game (
    computer_id  INTEGER     NOT NULL REFERENCES computer (computer_id) ON DELETE CASCADE,
    game_id      INTEGER     NOT NULL REFERENCES game (game_id) ON DELETE CASCADE,
    installed_at DATE        NOT NULL DEFAULT CURRENT_DATE,
    version      VARCHAR(20),
    PRIMARY KEY (computer_id, game_id)
);

-- session_product
CREATE TABLE session_product (
    session_id    INTEGER      NOT NULL REFERENCES gaming_session (session_id) ON DELETE CASCADE,
    product_id    INTEGER      NOT NULL REFERENCES product (product_id),
    quantity      INTEGER      NOT NULL,
    price_at_sale NUMERIC(8,2) NOT NULL,
    PRIMARY KEY (session_id, product_id),
    CONSTRAINT chk_sp_quantity CHECK (quantity > 0),
    CONSTRAINT chk_sp_price CHECK (price_at_sale >= 0)
);
