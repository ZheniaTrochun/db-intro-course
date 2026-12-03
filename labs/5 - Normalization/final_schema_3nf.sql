
CREATE TYPE carriage_type AS ENUM ('COUPE', 'PLATZKART', 'LUX', 'SEAT');
CREATE TYPE route_status AS ENUM ('ACTIVE', 'INACTIVE');
CREATE TYPE day_of_week AS ENUM (
    'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'
);
CREATE TYPE train_type AS ENUM ('INTERCITY', 'REGIONAL', 'PASSENGER', 'FAST', 'FIRM');
CREATE TYPE tier_type AS ENUM ('TOP', 'DOWN', 'SEAT');
CREATE TYPE trip_status AS ENUM ('SCHEDULED', 'DEPARTED', 'CANCELLED', 'COMPLETED');
CREATE TYPE ticket_status AS ENUM ('HELD', 'PAID', 'RETURNED', 'EXPIRED');
CREATE TYPE user_role AS ENUM ('PASSENGER', 'ADMIN', 'CONDUCTOR');
CREATE TYPE refund_status AS ENUM ('PENDING', 'COMPLETED', 'REJECTED');

CREATE TABLE IF NOT EXISTS stations (
    station_id UUID DEFAULT uuidv7(),
    station_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,

    CONSTRAINT uq_stations_name_city UNIQUE (station_name, city),
    PRIMARY KEY (station_id)
);

CREATE TABLE IF NOT EXISTS users (
    user_id UUID DEFAULT uuidv7(),
    user_name VARCHAR(50) NOT NULL,
    hashed_password VARCHAR(400) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    user_role user_role NOT NULL DEFAULT 'PASSENGER',

    PRIMARY KEY (user_id)
);

CREATE TABLE IF NOT EXISTS passengers (
    passenger_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    passenger_lastname VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,

    PRIMARY KEY (passenger_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS carriage_type_list (
    carriage_type_id UUID DEFAULT uuidv7(),
    carriage_type carriage_type NOT NULL UNIQUE,
    carriage_type_price_multiplier INT NOT NULL DEFAULT 100
        CHECK (carriage_type_price_multiplier > 0),

    PRIMARY KEY (carriage_type_id)
);

CREATE TABLE IF NOT EXISTS routes (
    route_id UUID DEFAULT uuidv7(),
    route_name VARCHAR(100) NOT NULL,
    base_segment_price INT NOT NULL DEFAULT 50 CHECK (base_segment_price > 0),
    route_number VARCHAR(10) NOT NULL UNIQUE,
    route_status route_status NOT NULL DEFAULT 'INACTIVE',
    train_type train_type NOT NULL DEFAULT 'INTERCITY',

    PRIMARY KEY (route_id)
);

CREATE TABLE IF NOT EXISTS route_days (
    route_id UUID NOT NULL,
    day_of_week day_of_week NOT NULL,

    PRIMARY KEY (route_id, day_of_week),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS carriages (
    carriage_id UUID DEFAULT uuidv7(),
    carriage_type_id UUID NOT NULL,
    route_id UUID NOT NULL,
    carriage_number INT NOT NULL CHECK (carriage_number > 0),

    CONSTRAINT uq_carriages_route_number UNIQUE (route_id, carriage_number),
    PRIMARY KEY (carriage_id),
    FOREIGN KEY (carriage_type_id) REFERENCES carriage_type_list (carriage_type_id) ON DELETE RESTRICT,
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS seat_templates_list (
    seat_id UUID DEFAULT uuidv7(),
    carriage_type_id UUID NOT NULL,
    seat_number INT NOT NULL CHECK (seat_number > 0),
    is_side BOOLEAN NOT NULL,
    tier_type tier_type NOT NULL DEFAULT 'DOWN',

    CONSTRAINT uq_seat_templates_type_number UNIQUE (carriage_type_id, seat_number),
    PRIMARY KEY (seat_id),
    FOREIGN KEY (carriage_type_id) REFERENCES carriage_type_list (carriage_type_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS trips (
    trip_id UUID DEFAULT uuidv7(),
    route_id UUID NOT NULL,
    departure_time TIMESTAMPTZ NOT NULL,
    trip_status trip_status NOT NULL DEFAULT 'SCHEDULED',
    delay_minutes INT NOT NULL DEFAULT 0 CHECK (delay_minutes >= 0),

    CONSTRAINT uq_trips_route_departure UNIQUE (route_id, departure_time),
    PRIMARY KEY (trip_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS stops (
    stop_id UUID DEFAULT uuidv7(),
    route_id UUID NOT NULL,
    station_id UUID NOT NULL,
    arrival_offset_minutes INT NOT NULL CHECK (arrival_offset_minutes >= 0),
    departure_offset_minutes INT NOT NULL,
    stop_order INT NOT NULL CHECK (stop_order > 0),

    CONSTRAINT chk_stops_offsets CHECK (departure_offset_minutes >= arrival_offset_minutes),
    CONSTRAINT uq_stops_route_order UNIQUE (route_id, stop_order),
    CONSTRAINT uq_stops_route_station UNIQUE (route_id, station_id),
    PRIMARY KEY (stop_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE,
    FOREIGN KEY (station_id) REFERENCES stations (station_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS orders (
    order_id UUID DEFAULT uuidv7(),
    user_id UUID NOT NULL,
    total_price INT NOT NULL CHECK (total_price > 0),
    payment_transaction_id TEXT UNIQUE DEFAULT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    hold_expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '10 minutes'),
    paid_at TIMESTAMPTZ NULL DEFAULT NULL,

    PRIMARY KEY (order_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS ticket_segment (
    ticket_id UUID DEFAULT uuidv7(),
    order_id UUID NOT NULL,
    passenger_id UUID NOT NULL,
    trip_id UUID NOT NULL,
    carriage_id UUID NOT NULL,
    seat_id UUID NOT NULL,
    from_stop_id UUID NOT NULL,
    to_stop_id UUID NOT NULL,
    ticket_status ticket_status NOT NULL DEFAULT 'HELD',
    price INT NOT NULL CHECK (price > 0),
    cancelled_at TIMESTAMPTZ NULL DEFAULT NULL,
    boarded_at TIMESTAMPTZ NULL DEFAULT NULL,
    pdf_url TEXT NULL,

    CONSTRAINT chk_ticket_stops CHECK (from_stop_id <> to_stop_id),
    PRIMARY KEY (ticket_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id) ON DELETE RESTRICT,
    FOREIGN KEY (passenger_id) REFERENCES passengers (passenger_id) ON DELETE RESTRICT,
    FOREIGN KEY (trip_id) REFERENCES trips (trip_id) ON DELETE RESTRICT,
    FOREIGN KEY (carriage_id) REFERENCES carriages (carriage_id) ON DELETE RESTRICT,
    FOREIGN KEY (seat_id) REFERENCES seat_templates_list (seat_id) ON DELETE RESTRICT,
    FOREIGN KEY (from_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT,
    FOREIGN KEY (to_stop_id) REFERENCES stops (stop_id) ON DELETE RESTRICT
);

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

CREATE TABLE IF NOT EXISTS refunds (
    refund_id UUID DEFAULT uuidv7(),
    ticket_id UUID NOT NULL UNIQUE,
    amount INT NOT NULL CHECK (amount >= 0),
    reason VARCHAR(255) NULL,
    refund_status refund_status NOT NULL DEFAULT 'COMPLETED',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (refund_id),
    FOREIGN KEY (ticket_id) REFERENCES ticket_segment (ticket_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS system_logs (
    log_id UUID DEFAULT uuidv7(),
    user_id UUID NULL,
    action VARCHAR(100) NOT NULL CHECK (LENGTH(TRIM(action)) > 0),
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (log_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE SET NULL
);
