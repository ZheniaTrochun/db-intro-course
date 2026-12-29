CREATE TYPE copy_format    AS ENUM ('DVD', 'Blu-ray');
CREATE TYPE copy_status    AS ENUM ('у роботі', 'пошкоджена', 'списана');
CREATE TYPE payment_type   AS ENUM ('прокат', 'штраф');
CREATE TYPE payment_method AS ENUM ('готівка', 'картка');

CREATE TABLE customer (
    customer_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    phone         CHAR(13) NOT NULL UNIQUE CHECK (phone ~ '^\+380[0-9]{9}$'),
    email         VARCHAR(100) UNIQUE,
    registered_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE studio (
    studio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    country   VARCHAR(50) NOT NULL
);

CREATE TABLE film (
    film_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year BETWEEN 1888 AND 2100),
    duration_min SMALLINT NOT NULL CHECK (duration_min > 0),
    age_rating   SMALLINT NOT NULL DEFAULT 0 CHECK (age_rating BETWEEN 0 AND 18),
    daily_rate   NUMERIC(8,2) NOT NULL CHECK (daily_rate > 0),
    studio_id    INTEGER NOT NULL REFERENCES studio(studio_id)
);

CREATE TABLE director (
    director_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL UNIQUE,
    birth_year  SMALLINT NOT NULL CHECK (birth_year BETWEEN 1800 AND 2100)
);

CREATE TABLE film_director (
    film_id     INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    director_id INTEGER NOT NULL REFERENCES director(director_id),
    PRIMARY KEY (film_id, director_id)
);

CREATE TABLE genre (
    genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE film_genre (
    film_id  INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genre(genre_id),
    PRIMARY KEY (film_id, genre_id)
);

CREATE TABLE copy (
    copy_id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    film_id          INTEGER NOT NULL REFERENCES film(film_id),
    inventory_number VARCHAR(20) NOT NULL UNIQUE,
    format           copy_format NOT NULL,
    status           copy_status NOT NULL DEFAULT 'у роботі'
);

CREATE TABLE rental (
    rental_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    copy_id     INTEGER NOT NULL REFERENCES copy(copy_id),
    rented_at   TIMESTAMP NOT NULL DEFAULT now(),
    due_at      TIMESTAMP NOT NULL,
    returned_at TIMESTAMP,
    daily_rate  NUMERIC(8,2) NOT NULL CHECK (daily_rate > 0),
    CONSTRAINT rental_due_after_rented CHECK (due_at > rented_at),
    CONSTRAINT rental_returned_after_rented CHECK (returned_at >= rented_at)
);

CREATE UNIQUE INDEX rental_one_open_per_copy ON rental (copy_id) WHERE returned_at IS NULL;

CREATE TABLE payment (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rental_id  INTEGER NOT NULL REFERENCES rental(rental_id),
    amount     NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    type       payment_type NOT NULL DEFAULT 'прокат',
    method     payment_method NOT NULL,
    paid_at    TIMESTAMP NOT NULL DEFAULT now()
);
