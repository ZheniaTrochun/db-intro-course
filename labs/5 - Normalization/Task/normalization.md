# звіт

## Результати нормалізації

Завданням лабораторної роботи була перевірка схеми лабораторної роботи 2 на дотримання правил нормалізації та виправлення порушень нормалізації, де присутні. Усі таблиці лабораторної роботи 2 дотримувалися правил нормалізації. Єдиною зміною було додавання до таблиць поля "id SERIAL PRIMARY KEY", де до цього його не існувало.

Таблиці бік-о-бік:

<table>
<tr>
<td width="50%" valign="top">

**Оригінальний вміст**

<pre><code class="language-sql">

DROP TABLE IF EXISTS
"article_category", "article_source", "categories", "languages", "users", "sources",
"revisions", "articles";

DROP TABLE IF EXISTS "article_sources";
DROP TABLE IF EXISTS "sources"; 

CREATE TABLE categories (
    name VARCHAR(100) PRIMARY KEY
);
CREATE TABLE languages (
    name VARCHAR(100) PRIMARY KEY
);
CREATE TABLE users (
    name VARCHAR(100) PRIMARY KEY
);
CREATE TABLE sources (
    name VARCHAR(100) NOT NULL,
    url VARCHAR(1000) PRIMARY KEY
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
    category VARCHAR(100) REFERENCES categories(name),

    PRIMARY KEY(article_id, category)
);
-- джерела
CREATE TABLE article_source (
    article_id INT REFERENCES articles(id),
    source_url VARCHAR(1000) REFERENCES sources(url),

    PRIMARY KEY(article_id, source_url)
);
-- INSERTS
INSERT INTO categories(name) 
VALUES
('Science'),
('History'),
('Technology');

INSERT INTO languages(name)
VALUES
('Ukrainian'),
('Polish'),
('German');

INSERT INTO users(name)
VALUES
('user_a'),
('user_b'),
('user_c');

INSERT INTO sources(name, url)
VALUES
('trustworthy source', 'ddd://trustworthy.com'),
('source', 'ddd://source.com'),
('third source', 'ddd://third_source.com');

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
(1, 'Science'),
(1, 'Technology'),
(2, 'History'),
(2, 'Science');
INSERT INTO article_source(article_id, source_url)
VALUES
(1, 'ddd://trustworthy.com'),
(1, 'ddd://source.com'),
(2, 'ddd://third_source.com');

</code></pre>

</td>
<td width="50%" valign="top">

**Перероблений вміст**

<pre><code class="language-sql">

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

</code></pre>

</td>
</tr>
</table>

## Функціональні залежності та пояснення нормалізації

Таблиця "categories":
``` sql
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
```
- id -> name
- name -> id
Кроки нормалізації:
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

Таблиця "languages":
``` sql
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
```
- id -> name
- name -> id

Таблиця "users":
``` sql
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
```
- id -> name
- name -> id

Таблиця "sources":
``` sql
id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
url VARCHAR(1000) UNIQUE NOT NULL
```
    
- id -> name, url
- url -> id, name

Таблиця "articles":
``` sql
id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
language VARCHAR(100) REFERENCES languages(name)
```
- id -> name, language

Таблиця "revisions":
``` sql
article_id INT REFERENCES articles(id),
relative_id INT NOT NULL CHECK (relative_id >= 1),
"user" VARCHAR(100) REFERENCES users(name),
date DATE,
content TEXT,
PRIMARY KEY(article_id, relative_id)
```
- (article_id, relative_id) -> user, date, content

Таблиця "article_category":
``` sql
article_id INT,
category INT REFERENCES categories(id),
PRIMARY KEY(article_id, category)
```
Немає функціональних залежностей.

Таблиця "article_source":
```
article_id INT REFERENCES articles(id),
source INT REFERENCES sources(id),
PRIMARY KEY(article_id, source)
```
Немає функціональних залежностей.

## Пояснення нормалізації

1. Таблиця "categories":
``` sql
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

2. Таблиця "languages":
``` sql
CREATE TABLE languages (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

3. Таблиця "users":
``` sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

4. Таблиця "sources":
``` sql
CREATE TABLE sources (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    url VARCHAR(1000) UNIQUE NOT NULL
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

5. Таблиця "articles":
``` sql
CREATE TABLE articles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    language VARCHAR(100) REFERENCES languages(name)
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа(ключ не є композитним, тому ця умова виконується автоматично).
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.

6. Таблиця "revisions":
``` sql
CREATE TABLE revisions (
    article_id INT REFERENCES articles(id),
    relative_id INT NOT NULL CHECK (relative_id >= 1),
    "user" VARCHAR(100) REFERENCES users(name),
    date DATE,
    content TEXT,
    PRIMARY KEY(article_id, relative_id)
);
```
1NF - Умова виконується. Кожен атрибут є атомарним(кожен стовпець може містити лише одне значення)
2NF - Умова виконується. Таблиця знаходиться в 1NF та жоден неключовий атрибут не залежить лише від частини ключа.
3NF - Умова виконується. Таблиця знаходиться в 2NF та жоден неключовий атрибут не залежить від іншого неключового атрибута.
