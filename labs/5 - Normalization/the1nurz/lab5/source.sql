-- Знімок схеми й даних лабораторної №2 та чотирьох додаткових позик №4.
BEGIN;
CREATE SCHEMA lab5_source;
SET LOCAL search_path = lab5_source, pg_catalog;

CREATE TABLE member (
    member_id INTEGER PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(100) NOT NULL CHECK (btrim(last_name) <> ''),
    email VARCHAR(254) CHECK (email ~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'),
    phone VARCHAR(20) CHECK (phone ~ '^[+]?[0-9]{7,15}$')
);

CREATE TABLE author (
    author_id INTEGER PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL CHECK (btrim(first_name) <> ''),
    last_name VARCHAR(100) NOT NULL CHECK (btrim(last_name) <> '')
);

CREATE TABLE book (
    book_id INTEGER PRIMARY KEY,
    title VARCHAR(255) NOT NULL CHECK (btrim(title) <> ''),
    isbn VARCHAR(13) CHECK (isbn ~ '^([0-9]{9}[0-9X]|[0-9]{13})$'),
    publication_year INTEGER CHECK (publication_year > 0)
);

CREATE TABLE book_author (
    book_id INTEGER NOT NULL REFERENCES book(book_id) ON DELETE RESTRICT,
    author_id INTEGER NOT NULL REFERENCES author(author_id) ON DELETE RESTRICT,
    PRIMARY KEY (book_id, author_id)
);

CREATE TABLE loan (
    loan_id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES member(member_id) ON DELETE RESTRICT,
    book_id INTEGER NOT NULL REFERENCES book(book_id) ON DELETE RESTRICT,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CONSTRAINT loan_due_date_check CHECK (due_date >= loan_date),
    CONSTRAINT loan_return_date_check CHECK (return_date >= loan_date)
);

-- Історичні позики дозволені; незавершена позика книги лише одна.
CREATE UNIQUE INDEX loan_one_open_per_book
    ON loan (book_id) WHERE return_date IS NULL;

INSERT INTO member (member_id, first_name, last_name, email, phone) VALUES
    (1, 'Олена', 'Коваль', 'olena@example.com', '+380501234567'),
    (2, 'Андрій', 'Мельник', 'andrii@example.com', '+380671234568'),
    (3, 'Марія', 'Бондар', NULL, '+380931234569'),
    (4, 'Іван', 'Шевченко', 'ivan@example.com', NULL),
    (5, 'Софія', 'Ткаченко', NULL, NULL);

INSERT INTO author (author_id, first_name, last_name) VALUES
    (1, 'Леся', 'Українка'),
    (2, 'Іван', 'Франко'),
    (3, 'Тарас', 'Шевченко'),
    (4, 'Панас', 'Мирний'),
    (5, 'Іван', 'Білик');

-- ISBN невідомі: не підставляємо вигадані номери видань.
INSERT INTO book (book_id, title, isbn, publication_year) VALUES
    (1, 'Лісова пісня', NULL, 1912),
    (2, 'Захар Беркут', NULL, 1883),
    (3, 'Кобзар', NULL, 1840),
    (4, 'Хіба ревуть воли, як ясла повні?', NULL, 1880),
    (5, 'Борислав сміється', NULL, 1882);

INSERT INTO book_author (book_id, author_id) VALUES
    (1, 1), (2, 2), (3, 3), (4, 4), (4, 5), (5, 2);

INSERT INTO loan (loan_id, member_id, book_id, loan_date, due_date, return_date) VALUES
    (1, 1, 1, '2026-09-01', '2026-09-15', '2026-09-12'),
    (2, 2, 1, '2026-10-01', '2026-10-15', NULL),
    (3, 1, 2, '2026-09-02', '2026-09-16', '2026-09-20'),
    (4, 3, 3, '2026-10-20', '2026-11-03', NULL),
    (5, 4, 4, '2026-10-21', '2026-11-04', NULL);

-- Чотири завершені позики для демонстрації місячної статистики та тривалості.
INSERT INTO loan (loan_id, member_id, book_id, loan_date, due_date, return_date) VALUES
    (401, 2, 4, '2026-08-25', '2026-09-08', '2026-09-03'),
    (402, 2, 4, '2026-09-21', '2026-10-05', '2026-10-07'),
    (403, 3, 3, '2026-09-10', '2026-09-24', '2026-09-17'),
    (404, 1, 2, '2026-11-12', '2026-11-26', '2026-12-01');

COMMIT;
