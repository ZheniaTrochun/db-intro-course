CREATE SCHEMA IF NOT EXISTS lab5_normalized;

-- 1. Користувачі
CREATE TABLE IF NOT EXISTS lab5_normalized.users (
    user_id INTEGER PRIMARY KEY,
    nickname VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    avatar TEXT,
    login VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Ігри
CREATE TABLE IF NOT EXISTS lab5_normalized.games (
    game_id INTEGER PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    release_date DATE,
    price NUMERIC(10,2) NOT NULL
        CHECK (price >= 0),
    developer VARCHAR(100),
    publisher VARCHAR(100),
    cover_url TEXT
);

-- 3. Жанри
CREATE TABLE IF NOT EXISTS lab5_normalized.genres (
    genre_id INTEGER PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- 4. Бібліотеки користувачів
CREATE TABLE IF NOT EXISTS lab5_normalized.libraries (
    library_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE,
    CONSTRAINT fk_libraries_user
        FOREIGN KEY (user_id)
        REFERENCES lab5_normalized.users(user_id)
);

-- 5. Покупки
CREATE TABLE IF NOT EXISTS lab5_normalized.purchases (
    purchase_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    game_id INTEGER NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    price NUMERIC(10,2) NOT NULL
        CHECK (price >= 0),
    payment_method VARCHAR(50) NOT NULL,
    CONSTRAINT fk_purchases_user
        FOREIGN KEY (user_id)
        REFERENCES lab5_normalized.users(user_id),
    CONSTRAINT fk_purchases_game
        FOREIGN KEY (game_id)
        REFERENCES lab5_normalized.games(game_id)
);

-- 6. Ігри в бібліотеках
CREATE TABLE IF NOT EXISTS lab5_normalized.library_game (
    id INTEGER PRIMARY KEY,
    library_id INTEGER NOT NULL,
    game_id INTEGER NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_library_game_library
        FOREIGN KEY (library_id)
        REFERENCES lab5_normalized.libraries(library_id),
    CONSTRAINT fk_library_game_game
        FOREIGN KEY (game_id)
        REFERENCES lab5_normalized.games(game_id),
    CONSTRAINT uq_library_game
        UNIQUE (library_id, game_id)
);

-- 7. Жанри ігор
CREATE TABLE IF NOT EXISTS lab5_normalized.game_genre (
    id INTEGER PRIMARY KEY,
    game_id INTEGER NOT NULL,
    genre_id INTEGER NOT NULL,
    CONSTRAINT fk_game_genre_game
        FOREIGN KEY (game_id)
        REFERENCES lab5_normalized.games(game_id),
    CONSTRAINT fk_game_genre_genre
        FOREIGN KEY (genre_id)
        REFERENCES lab5_normalized.genres(genre_id),
    CONSTRAINT uq_game_genre
        UNIQUE (game_id, genre_id)
);

-- 8. Відгуки
CREATE TABLE IF NOT EXISTS lab5_normalized.reviews (
    review_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    game_id INTEGER NOT NULL,
    rating INTEGER NOT NULL
        CHECK (rating BETWEEN 1 AND 10),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reviews_user
        FOREIGN KEY (user_id)
        REFERENCES lab5_normalized.users(user_id),
    CONSTRAINT fk_reviews_game
        FOREIGN KEY (game_id)
        REFERENCES lab5_normalized.games(game_id)
);

-- 9. Досягнення
CREATE TABLE IF NOT EXISTS lab5_normalized.achievements (
    achievement_id INTEGER PRIMARY KEY,
    game_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    CONSTRAINT fk_achievements_game
        FOREIGN KEY (game_id)
        REFERENCES lab5_normalized.games(game_id)
);

-- 10. Досягнення користувачів
CREATE TABLE IF NOT EXISTS lab5_normalized.user_achievement (
    id INTEGER PRIMARY KEY,
    achievement_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_achievement_achievement
        FOREIGN KEY (achievement_id)
        REFERENCES lab5_normalized.achievements(achievement_id),
    CONSTRAINT fk_user_achievement_user
        FOREIGN KEY (user_id)
        REFERENCES lab5_normalized.users(user_id),
    CONSTRAINT uq_user_achievement
        UNIQUE (achievement_id, user_id)
);