-- Test data for defaults testing 

-- AI GENERATED

-- 1. Користувачі: перевірка DEFAULT gen_random_uuid() для id та 'user' для role
INSERT INTO users (nickname, email, pass_hash) VALUES
    ('def_author_1', 'def1@library.ua', '$2b$12$defHash01'),
    ('def_author_2', 'def2@library.ua', '$2b$12$defHash02'),
    ('def_reader_1', 'def3@library.ua', '$2b$12$defHash03');

-- 2. Профілі користувачів (прив'язка до згенерованих UUID користувачів)
INSERT INTO user_profile (user_id, name, surname, phone) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), 'Олександр', 'Довженко', '+380991110001'),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), 'Ліна',      'Костенко', '+380991110002'),
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), 'Василь',    'Стус',     '+380991110003');

-- 3. Підписки користувачів
INSERT INTO user_subscription (user_id, subscription_date, next_pay, plan) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), '2026-12-01 10:00:00', '2027-01-01 10:00:00', 'premium'),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), '2026-12-02 12:00:00', '2027-01-02 12:00:00', 'basic'),
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), '2026-12-03 15:00:00', NULL,                  'basic');

-- 4. Книги: перевірка DEFAULT 'draft' для status та 'guest' для subscription_level
INSERT INTO book (isbn, title) VALUES
    ('978-966-99-0001-1', 'Тестова книга за замовчуванням 1'),
    ('978-966-99-0002-8', 'Тестова книга за замовчуванням 2'),
    ('978-966-99-0003-5', 'Тестова книга за замовчуванням 3');

-- 5. Метадані книг: перевірка DEFAULT 'uk' для language
INSERT INTO book_metadata (book_isbn, description, pages) VALUES
    ('978-966-99-0001-1', 'Опис першої тестової книги.',  150),
    ('978-966-99-0002-8', 'Опис другої тестової книги.',  280),
    ('978-966-99-0003-5', 'Опис третьої тестової книги.', 320);

-- 6. Жанри: перевірка DEFAULT gen_random_uuid() для id (кореневий + піджанри)
INSERT INTO genre (parent_genre_id, title, description) VALUES
    (NULL, 'Базовий жанр (Дефолт)', 'Кореневий жанр для перевірки UUID');

INSERT INTO genre (parent_genre_id, title, description) VALUES
    ((SELECT id FROM genre WHERE title = 'Базовий жанр (Дефолт)' LIMIT 1), 'Піджанр А (Дефолт)', 'Дочірній жанр 1'),
    ((SELECT id FROM genre WHERE title = 'Базовий жанр (Дефолт)' LIMIT 1), 'Піджанр Б (Дефолт)', 'Дочірній жанр 2');

-- 7. Полиці: перевірка DEFAULT gen_random_uuid() для id
INSERT INTO shelf (user_id, title, description) VALUES
    (NULL,                                                   'Системна полиця (Дефолт)',    'Автоматична полиця з дефолтним UUID'),
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), 'Читацька полиця 1 (Дефолт)',  'Користувацька полиця з дефолтним UUID'),
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), 'Авторська полиця 1 (Дефолт)', 'Полиця автора з дефолтним UUID');

-- 8. Відгуки: перевірка DEFAULT gen_random_uuid() для id та 'pending' для status
INSERT INTO rate (user_id, book_isbn, text, rating, type) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), '978-966-99-0001-1', 'Відгук зі статусом pending за замовчуванням.', 5,    'review'),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), '978-966-99-0002-8', 'Коментар без оцінки, статус pending.',        NULL, 'comment'),
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), '978-966-99-0003-5', NULL,                                          4,    'review');

-- 9. Автори книг: перевірка DEFAULT gen_random_uuid() для id
INSERT INTO book_author (user_id, book_isbn) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), '978-966-99-0001-1'),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), '978-966-99-0002-8'),
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), '978-966-99-0003-5');

-- 10. Книги на полицях: перевірка DEFAULT gen_random_uuid() для id
INSERT INTO book_on_shelf (book_isbn, shelf_id) VALUES
    ('978-966-99-0001-1', (SELECT id FROM shelf WHERE title = 'Системна полиця (Дефолт)' LIMIT 1)),
    ('978-966-99-0002-8', (SELECT id FROM shelf WHERE title = 'Читацька полиця 1 (Дефолт)' LIMIT 1)),
    ('978-966-99-0003-5', (SELECT id FROM shelf WHERE title = 'Авторська полиця 1 (Дефолт)' LIMIT 1));

-- 11. Жанри книг: перевірка DEFAULT gen_random_uuid() для id
INSERT INTO book_genre (book_isbn, genre_id) VALUES
    ('978-966-99-0001-1', (SELECT id FROM genre WHERE title = 'Базовий жанр (Дефолт)' LIMIT 1)),
    ('978-966-99-0002-8', (SELECT id FROM genre WHERE title = 'Піджанр А (Дефолт)' LIMIT 1)),
    ('978-966-99-0003-5', (SELECT id FROM genre WHERE title = 'Піджанр Б (Дефолт)' LIMIT 1));

-- 12. Підписки на користувачів: перевірка DEFAULT для subscription_id, subscription_date та notification_settings ('all')
INSERT INTO on_user_subscription (subscriber_id, subscribed_on_id) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), (SELECT id FROM users WHERE nickname = 'def_author_1')),
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), (SELECT id FROM users WHERE nickname = 'def_author_2')),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), (SELECT id FROM users WHERE nickname = 'def_author_1'));

-- 13. Підписки на жанри: перевірка DEFAULT для subscription_id, subscription_date та notification_settings ('all')
INSERT INTO on_genre_subscription (subscriber_id, genre_id) VALUES
    ((SELECT id FROM users WHERE nickname = 'def_reader_1'), (SELECT id FROM genre WHERE title = 'Базовий жанр (Дефолт)' LIMIT 1)),
    ((SELECT id FROM users WHERE nickname = 'def_author_1'), (SELECT id FROM genre WHERE title = 'Піджанр А (Дефолт)' LIMIT 1)),
    ((SELECT id FROM users WHERE nickname = 'def_author_2'), (SELECT id FROM genre WHERE title = 'Піджанр Б (Дефолт)' LIMIT 1));

-- ============================================================================
-- ПЕРЕВІРКА ЗГЕНЕРОВАНИХ ЗНАЧЕНЬ ЗА ЗАМОВЧУВАННЯМ
-- ============================================================================
SELECT id, nickname, role FROM users WHERE nickname LIKE 'def_%';
SELECT isbn, title, status, subscription_level FROM book WHERE isbn LIKE '978-966-99-%';
SELECT book_isbn, pages, language FROM book_metadata WHERE book_isbn LIKE '978-966-99-%';
SELECT id, user_id, book_isbn, status FROM rate WHERE book_isbn LIKE '978-966-99-%';
SELECT * FROM on_user_subscription;
SELECT * FROM on_genre_subscription;