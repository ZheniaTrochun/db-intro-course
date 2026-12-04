CREATE TYPE user_role AS ENUM ('user', 'mod', 'admin');
CREATE TYPE subscription_plan AS ENUM ('basic', 'premium');
CREATE TYPE book_status AS ENUM ('draft', 'published', 'archived');
CREATE TYPE subscription_level AS ENUM ('guest', 'basic', 'premium');
CREATE TYPE book_language AS ENUM ('uk', 'en', 'zh');
CREATE TYPE notification_setting AS ENUM ('all', 'recomend', 'nothing');
CREATE TYPE rate_type AS ENUM ('comment', 'review');
CREATE TYPE rate_status AS ENUM ('draft', 'pending', 'approved', 'rejected');

CREATE TABLE users (
    id        UUID PRIMARY KEY,
    nickname  VARCHAR(50)  NOT NULL UNIQUE,
    email     VARCHAR(255) NOT NULL UNIQUE,
    pass_hash VARCHAR(255) NOT NULL,
    role      user_role    NOT NULL
);

CREATE TABLE user_profile (
    user_id             UUID PRIMARY KEY REFERENCES users(id),
    avatar_image_url    TEXT,
    profile_description TEXT,
    name                VARCHAR(100),
    surname             VARCHAR(100),
    phone               VARCHAR(20) UNIQUE
);

CREATE TABLE user_subscription (
    user_id           UUID PRIMARY KEY REFERENCES users(id),
    subscription_date TIMESTAMP,
    next_pay          TIMESTAMP,
    plan              subscription_plan NOT NULL
);

CREATE TABLE book (
    isbn               VARCHAR(20)        PRIMARY KEY,
    title              VARCHAR(255)       NOT NULL UNIQUE,
    status             book_status        NOT NULL,
    subscription_level subscription_level NOT NULL
);

CREATE TABLE book_metadata (
    book_isbn        VARCHAR(20)   PRIMARY KEY REFERENCES book(isbn),
    description      TEXT,
    publication_date TIMESTAMP,
    pages            INTEGER,
    language         book_language NOT NULL
);

CREATE TABLE genre (
    id              UUID PRIMARY KEY,
    parent_genre_id UUID REFERENCES genre(id),
    title           VARCHAR(100) NOT NULL,
    description     TEXT
);

CREATE TABLE shelf (
    id          UUID PRIMARY KEY,
    user_id     UUID REFERENCES users(id),
    title       VARCHAR(150) NOT NULL,
    description TEXT
);

CREATE TABLE rate (
    id        UUID PRIMARY KEY,
    user_id   UUID        NOT NULL REFERENCES users(id),
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn),
    text      TEXT,
    rating    INTEGER,
    type      rate_type   NOT NULL,
    status    rate_status NOT NULL
);

CREATE TABLE book_author (
    id        UUID PRIMARY KEY,
    user_id   UUID        NOT NULL REFERENCES users(id),
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn),
    UNIQUE (user_id, book_isbn)
);

CREATE TABLE book_on_shelf (
    id        UUID PRIMARY KEY,
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn),
    shelf_id  UUID        NOT NULL REFERENCES shelf(id),
    UNIQUE (book_isbn, shelf_id)
);

CREATE TABLE book_genre (
    id        UUID PRIMARY KEY,
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn),
    genre_id  UUID        NOT NULL REFERENCES genre(id),
    UNIQUE (book_isbn, genre_id)
);

CREATE TABLE on_user_subscription (
    subscription_id       UUID PRIMARY KEY,
    subscriber_id         UUID                 NOT NULL REFERENCES users(id),
    subscribed_on_id      UUID                 NOT NULL REFERENCES users(id),
    subscription_date     TIMESTAMP            NOT NULL,
    notification_settings notification_setting NOT NULL
);

CREATE TABLE on_genre_subscription (
    subscription_id       UUID PRIMARY KEY,
    subscriber_id         UUID                 NOT NULL REFERENCES users(id),
    genre_id              UUID                 NOT NULL REFERENCES genre(id),
    subscription_date     TIMESTAMP            NOT NULL,
    notification_settings notification_setting NOT NULL
);