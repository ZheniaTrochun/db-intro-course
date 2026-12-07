DROP TABLE IF EXISTS
"article_category", "article_source", "categories", "languages", "users", "sources",
"revisions", "articles" 
CASCADE;

DROP TABLE IF EXISTS "article_sources";
DROP TABLE IF EXISTS "sources"; 

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
CREATE TABLE languages (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
CREATE TABLE sources (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    url VARCHAR(1000) UNIQUE NOT NULL
);
CREATE TABLE articles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    language VARCHAR(100) REFERENCES languages(name)
);
-- Відображає історію ревізій
CREATE TABLE revisions (
    article_id INT REFERENCES articles(id),
    relative_id INT NOT NULL CHECK (relative_id >= 1),
    "user" VARCHAR(100) REFERENCES users(name),
    date DATE,
    content TEXT,
    PRIMARY KEY(article_id, relative_id)
);
-- junction tables(таблиці сполучення)
-- категорії
CREATE TABLE article_category (
    article_id INT,
    category INT REFERENCES categories(id),

    PRIMARY KEY(article_id, category)
);
-- джерела
CREATE TABLE article_source (
    article_id INT REFERENCES articles(id),
    source INT REFERENCES sources(id),

    PRIMARY KEY(article_id, source)
);
-- INSERTS
INSERT INTO categories(id, name) 
VALUES
(DEFAULT, 'Science'),
(DEFAULT, 'History'),
(DEFAULT, 'Technology');

INSERT INTO languages(id, name)
VALUES
(DEFAULT, 'Ukrainian'),
(DEFAULT, 'Polish'),
(DEFAULT, 'German');

INSERT INTO users(id, name)
VALUES
(DEFAULT, 'user_a'),
(DEFAULT, 'user_b'),
(DEFAULT, 'user_c');

INSERT INTO sources(id, name, url)
VALUES
(DEFAULT, 'trustworthy source', 'ddd://trustworthy.com'),
(DEFAULT, 'source', 'ddd://source.com'),
(DEFAULT, 'third source', 'ddd://third_source.com');

INSERT INTO articles(id, name, language)
VALUES
(DEFAULT, 'scientific technology 34', 'Ukrainian'),
(DEFAULT, 'history of science', 'Polish'),
(DEFAULT, 'oven', 'German');

INSERT INTO 
revisions(article_id, relative_id, "user", date, content)
VALUES
(1, 1, 'user_a', '23.11.2022', 'some content'),
(1, 2, 'user_b', '24.11.2022', 'some updated content'),
(2, 1, 'user_c', '12.12.2011', 'some content');

INSERT INTO article_category(article_id, category)
VALUES
(1, 1),
(1, 3),
(2, 2),
(2, 1);
INSERT INTO article_source(article_id, source)
VALUES
(1, 1),
(1, 2),
(2, 3);