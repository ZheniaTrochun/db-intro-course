CREATE TYPE user_role AS ENUM ('user', 'mod', 'admin');
CREATE TYPE subscription_plan AS ENUM ('basic', 'premium');
CREATE TYPE book_status AS ENUM ('draft', 'published', 'archived');
CREATE TYPE subscription_level AS ENUM ('guest', 'basic', 'premium');
CREATE TYPE book_language AS ENUM ('uk', 'en', 'zh');
CREATE TYPE notification_setting AS ENUM ('all', 'recomend', 'nothing');
CREATE TYPE rate_type AS ENUM ('comment', 'review');
CREATE TYPE rate_status AS ENUM ('draft', 'pending', 'approved', 'rejected');

CREATE TABLE users (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nickname  VARCHAR(50)  NOT NULL UNIQUE,
    email     VARCHAR(255) NOT NULL UNIQUE,
    pass_hash VARCHAR(255) NOT NULL,
    role      user_role    NOT NULL DEFAULT 'user'
);

CREATE TABLE user_profile (
    user_id             UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    avatar_image_url    TEXT,
    profile_description TEXT,
    name                VARCHAR(100),
    surname             VARCHAR(100),
    phone               VARCHAR(20) UNIQUE
);

CREATE TABLE user_subscription (
    user_id           UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    subscription_date TIMESTAMP,
    next_pay          TIMESTAMP,
    plan              subscription_plan NOT NULL,
    
    CONSTRAINT chk_user_subscription_dates
        CHECK (next_pay >= subscription_date OR next_pay IS NULL)
);

CREATE TABLE book (
    isbn               VARCHAR(20)        PRIMARY KEY,
    title              VARCHAR(255)       NOT NULL UNIQUE,
    status             book_status        NOT NULL DEFAULT 'draft',
    subscription_level subscription_level NOT NULL DEFAULT 'guest'
);

CREATE TABLE book_metadata (
    book_isbn        VARCHAR(20)   PRIMARY KEY REFERENCES book(isbn) ON DELETE CASCADE,
    description      TEXT,
    publication_date TIMESTAMP,
    pages            INTEGER       CHECK (pages > 0),
    language         book_language NOT NULL DEFAULT 'uk'
);

CREATE TABLE genre (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_genre_id UUID REFERENCES genre(id) ON DELETE SET NULL,
    title           VARCHAR(100) NOT NULL,
    description     TEXT,

    CONSTRAINT chk_genre_not_self_parent
        CHECK (parent_genre_id IS NULL OR parent_genre_id <> id)
);

CREATE TABLE shelf (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    title       VARCHAR(150) NOT NULL,
    description TEXT
);

CREATE TABLE rate (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id   UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn) ON DELETE CASCADE,
    text      TEXT,
    rating    INTEGER     CHECK (rating BETWEEN 1 AND 5),
    type      rate_type   NOT NULL,
    status    rate_status NOT NULL DEFAULT 'pending',

    CONSTRAINT chk_rate_has_content
        CHECK (text IS NOT NULL OR rating IS NOT NULL)
);

CREATE TABLE book_author (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id   UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn) ON DELETE CASCADE,
    CONSTRAINT uq_book_author UNIQUE (user_id, book_isbn)
);

CREATE TABLE book_on_shelf (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn) ON DELETE CASCADE,
    shelf_id  UUID        NOT NULL REFERENCES shelf(id) ON DELETE CASCADE,
    CONSTRAINT uq_book_on_shelf UNIQUE (book_isbn, shelf_id)
);

CREATE TABLE book_genre (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    book_isbn VARCHAR(20) NOT NULL REFERENCES book(isbn) ON DELETE CASCADE,
    genre_id  UUID        NOT NULL REFERENCES genre(id) ON DELETE CASCADE,
    CONSTRAINT uq_book_genre UNIQUE (book_isbn, genre_id)
);

CREATE TABLE on_user_subscription (
    subscription_id       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscriber_id         UUID                 NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    subscribed_on_id      UUID                 NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    subscription_date     TIMESTAMP            NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notification_settings notification_setting NOT NULL DEFAULT 'all',
    
    CONSTRAINT uq_user_subscription UNIQUE (subscriber_id, subscribed_on_id),
    CONSTRAINT chk_no_self_subscription 
        CHECK (subscriber_id <> subscribed_on_id)
);

CREATE TABLE on_genre_subscription (
    subscription_id       UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscriber_id         UUID                 NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    genre_id              UUID                 NOT NULL REFERENCES genre(id) ON DELETE CASCADE,
    subscription_date     TIMESTAMP            NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notification_settings notification_setting NOT NULL DEFAULT 'all',

    CONSTRAINT uq_genre_subscription UNIQUE (subscriber_id, genre_id)
);