CREATE TABLE IF NOT EXISTS orders (
    order_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    total_price INT NOT NULL CHECK (total_price > 0),
    payment_transaction_id TEXT UNIQUE DEFAULT NULL, -- NULLs allowed; real values must be unique (idempotency)
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    hold_expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '10 minutes'),
    paid_at TIMESTAMPTZ NULL DEFAULT NULL,

    PRIMARY KEY (order_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE RESTRICT
);

ALTER TABLE ticket_segment
    DROP CONSTRAINT IF EXISTS chk_ticket_stop_order,
    DROP CONSTRAINT IF EXISTS chk_ticket_times,
    DROP CONSTRAINT IF EXISTS chk_ticket_stations,
    DROP COLUMN IF EXISTS user_id,
    DROP COLUMN IF EXISTS from_station_id,
    DROP COLUMN IF EXISTS to_station_id,
    DROP COLUMN IF EXISTS from_stop_order,
    DROP COLUMN IF EXISTS to_stop_order,
    DROP COLUMN IF EXISTS created_at,
    DROP COLUMN IF EXISTS hold_expires_at,
    DROP COLUMN IF EXISTS paid_at,
    DROP COLUMN IF EXISTS payment_transaction_id,
    DROP COLUMN IF EXISTS passenger_lastname,
    DROP COLUMN IF EXISTS passenger_name,
    DROP COLUMN IF EXISTS from_station_name,
    DROP COLUMN IF EXISTS to_station_name,
    DROP COLUMN IF EXISTS departure_time,
    DROP COLUMN IF EXISTS arrival_time,
    ADD COLUMN order_id UUID NOT NULL,
    ADD COLUMN from_stop_id UUID NOT NULL,
    ADD COLUMN to_stop_id UUID NOT NULL,
    ADD CONSTRAINT chk_ticket_stops CHECK (from_stop_id <> to_stop_id),
    ADD CONSTRAINT fk_ticket_segment_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_ticket_segment_from_stop
        FOREIGN KEY (from_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT,
    ADD CONSTRAINT fk_ticket_segment_to_stop
        FOREIGN KEY (to_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT;

CREATE TABLE IF NOT EXISTS ticket_snapshot (
    ticket_id UUID NOT NULL,
    passenger_lastname VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,
    from_station_name VARCHAR(100) NOT NULL,
    to_station_name VARCHAR(100) NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    arrival_time TIMESTAMPTZ NOT NULL,

    CONSTRAINT chk_snapshot_times CHECK (arrival_time > departure_time),

    PRIMARY KEY (ticket_id),
    FOREIGN KEY (ticket_id) REFERENCES ticket_segment (ticket_id) ON DELETE CASCADE
);