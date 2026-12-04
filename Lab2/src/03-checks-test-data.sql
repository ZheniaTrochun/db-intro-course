-- AI GENERATED

-- ============================================================================
-- 1. НАПОВНЕННЯ ТАБЛИЦЬ ВАЛІДНИМИ ДАНИМИ (З ПЕРЕВІРКОЮ DEFAULT ТА ГРАНИЦЬ CHECK)
-- ============================================================================

-- 1.1. Користувачі (перші 3 записи перевіряють DEFAULT для id та role = 'user')
INSERT INTO users (nickname, email, pass_hash) VALUES
    ('taras_writer', 'taras@library.ua', '$2b$12$hashUser01'),
    ('lesya_poet',   'lesya@library.ua', '$2b$12$hashUser02'),
    ('ivan_reader',  'ivan@library.ua',  '$2b$12$hashUser03');

INSERT INTO users (nickname, email, pass_hash, role) VALUES
    ('olena_mod',    'olena@library.ua', '$2b$12$hashUser04', 'mod'),
    ('max_admin',    'max@library.ua',   '$2b$12$hashUser05', 'admin');

-- 1.2. Профілі користувачів (зв'язок 1..1 з users)
INSERT INTO user_profile (user_id, avatar_image_url, profile_description, name, surname, phone) VALUES
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), 'https://cdn.library.ua/avatars/taras.png', 'Пишу історичну прозу.',       'Тарас',  'Шевченко', '+380671111101'),
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   'https://cdn.library.ua/avatars/lesya.png', 'Авторка драм та лірики.',      'Леся',   'Українка', '+380671111102'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  'https://cdn.library.ua/avatars/ivan.png',  'Читаю наукову фантастику.',    'Іван',   'Франко',   '+380671111103'),
    ((SELECT id FROM users WHERE nickname = 'olena_mod'),    NULL,                                       'Модераторка платформи.',       'Олена',  'Пчілка',   '+380671111104'),
    ((SELECT id FROM users WHERE nickname = 'max_admin'),    'https://cdn.library.ua/avatars/max.png',   'Адміністратор бібліотеки.',    'Максим', 'Гавязь',   '+380671111105');

-- 1.3. Підписки користувачів (перевірка CHECK: next_pay > subscription_date, next_pay = subscription_date, next_pay IS NULL)
INSERT INTO user_subscription (user_id, subscription_date, next_pay, plan) VALUES
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), '2026-11-01 10:00:00', '2026-12-01 10:00:00', 'premium'),
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   '2026-11-10 14:30:00', '2026-11-10 14:30:00', 'basic'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  '2026-11-15 09:15:00', NULL,                  'premium'),
    ((SELECT id FROM users WHERE nickname = 'olena_mod'),    '2026-10-20 18:00:00', '2026-12-20 18:00:00', 'basic');

-- 1.4. Книги (4-та книга перевіряє DEFAULT status = 'draft' та subscription_level = 'guest')
INSERT INTO book (isbn, title, status, subscription_level) VALUES
    ('978-966-01-0001-1', 'Тіні забутих предків', 'published', 'guest'),
    ('978-966-01-0002-8', 'Лісова пісня',         'published', 'basic'),
    ('978-966-01-0003-5', 'Хроніки Кібер-Києва',   'published', 'premium'),
    ('978-966-01-0005-9', 'Мистецтво баз даних',   'archived',  'basic');

INSERT INTO book (isbn, title) VALUES
    ('978-966-01-0004-2', 'Echoes of Eternity');

-- 1.5. Метадані книг (перші дві перевіряють DEFAULT language = 'uk'; pages = 1 перевіряє нижню межу pages > 0)
INSERT INTO book_metadata (book_isbn, description, publication_date, pages) VALUES
    ('978-966-01-0001-1', 'Повість про кохання та містику Карпат.',      '2024-05-12 00:00:00', 224),
    ('978-966-01-0002-8', 'Короткий уривок драми-феєрії.',                '2024-08-24 00:00:00', 1);

INSERT INTO book_metadata (book_isbn, description, publication_date, pages, language) VALUES
    ('978-966-01-0003-5', 'Науково-фантастичний роман про Київ 2099.',    '2026-03-10 12:00:00', 416, 'uk'),
    ('978-966-01-0004-2', 'Чернетка англомовного фентезі-роману.',        NULL,                  512, 'en'),
    ('978-966-01-0005-9', 'Посібник із реляційного моделювання.',         '2023-09-01 00:00:00', 340, 'zh');

-- 1.6. Жанри (спочатку кореневі з parent_genre_id = NULL, потім піджанри з parent_genre_id <> id)
INSERT INTO genre (parent_genre_id, title, description) VALUES
    (NULL, 'Художня література', 'Класичні та сучасні художні твори'),
    (NULL, 'Наукова література', 'Технічні та навчальні видання');

INSERT INTO genre (parent_genre_id, title, description) VALUES
    ((SELECT id FROM genre WHERE title = 'Художня література' LIMIT 1), 'Фантастика',         'Наукова фантастика та фентезі'),
    ((SELECT id FROM genre WHERE title = 'Художня література' LIMIT 1), 'Драматургія',        'П''єси та сценічні твори'),
    ((SELECT id FROM genre WHERE title = 'Наукова література' LIMIT 1), 'Комп''ютерні науки', 'Бази даних та програмування');

-- 1.7. Полиці (перші дві системні з user_id = NULL, решта — користувацькі)
INSERT INTO shelf (user_id, title, description) VALUES
    (NULL,                                                  'Вибір редакції',      'Автоматична добірка місяця'),
    (NULL,                                                  'Популярне зараз',     'Найбільш читані книги'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  'Хочу прочитати',      'Список на вихідні'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  'Улюблений кіберпанк', 'Добірка наукової фантастики'),
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), 'Для натхнення',       'Книги, які перечитую');

-- 1.8. Відгуки та оцінки (перевірка rating BETWEEN 1 AND 5, наявності text або rating, та DEFAULT status = 'pending')
INSERT INTO rate (user_id, book_isbn, text, rating, type, status) VALUES
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  '978-966-01-0001-1', 'Неймовірна атмосфера Карпат!', 5, 'review',  'approved'),
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), '978-966-01-0002-8', 'Стислий уривок, оцінка 1.',    1, 'review',  'approved'),
    ((SELECT id FROM users WHERE nickname = 'olena_mod'),    '978-966-01-0005-9', 'Чудові приклади нормалізації.', 5, 'comment', 'draft');

INSERT INTO rate (user_id, book_isbn, text, rating, type) VALUES
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   '978-966-01-0003-5', NULL,                         4,    'review'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  '978-966-01-0003-5', 'Коли вийде друга частина?',  NULL, 'comment');

-- 1.9. Автори книг (асоціативна таблиця N..M)
INSERT INTO book_author (user_id, book_isbn) VALUES
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), '978-966-01-0001-1'),
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   '978-966-01-0002-8'),
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), '978-966-01-0003-5'),
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  '978-966-01-0003-5'),
    ((SELECT id FROM users WHERE nickname = 'max_admin'),    '978-966-01-0005-9');

-- 1.10. Книги на полицях (асоціативна таблиця N..M)
INSERT INTO book_on_shelf (book_isbn, shelf_id) VALUES
    ('978-966-01-0001-1', (SELECT id FROM shelf WHERE title = 'Вибір редакції' LIMIT 1)),
    ('978-966-01-0002-8', (SELECT id FROM shelf WHERE title = 'Вибір редакції' LIMIT 1)),
    ('978-966-01-0003-5', (SELECT id FROM shelf WHERE title = 'Популярне зараз' LIMIT 1)),
    ('978-966-01-0003-5', (SELECT id FROM shelf WHERE title = 'Улюблений кіберпанк' LIMIT 1)),
    ('978-966-01-0001-1', (SELECT id FROM shelf WHERE title = 'Для натхнення' LIMIT 1));

-- 1.11. Жанри книг (асоціативна таблиця N..M)
INSERT INTO book_genre (book_isbn, genre_id) VALUES
    ('978-966-01-0001-1', (SELECT id FROM genre WHERE title = 'Художня література' LIMIT 1)),
    ('978-966-01-0002-8', (SELECT id FROM genre WHERE title = 'Драматургія' LIMIT 1)),
    ('978-966-01-0003-5', (SELECT id FROM genre WHERE title = 'Фантастика' LIMIT 1)),
    ('978-966-01-0004-2', (SELECT id FROM genre WHERE title = 'Фантастика' LIMIT 1)),
    ('978-966-01-0005-9', (SELECT id FROM genre WHERE title = 'Комп''ютерні науки' LIMIT 1));

-- 1.12. Підписки користувачів на користувачів (перші 2 перевіряють DEFAULT для subscription_date та notification_settings = 'all')
INSERT INTO on_user_subscription (subscriber_id, subscribed_on_id) VALUES
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  (SELECT id FROM users WHERE nickname = 'taras_writer')),
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), (SELECT id FROM users WHERE nickname = 'lesya_poet'));

INSERT INTO on_user_subscription (subscriber_id, subscribed_on_id, notification_settings) VALUES
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  (SELECT id FROM users WHERE nickname = 'lesya_poet'), 'recomend'),
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   (SELECT id FROM users WHERE nickname = 'max_admin'),  'nothing');

-- 1.13. Підписки користувачів на жанри (перші 2 перевіряють DEFAULT для subscription_date та notification_settings = 'all')
INSERT INTO on_genre_subscription (subscriber_id, genre_id) VALUES
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  (SELECT id FROM genre WHERE title = 'Фантастика' LIMIT 1)),
    ((SELECT id FROM users WHERE nickname = 'taras_writer'), (SELECT id FROM genre WHERE title = 'Художня література' LIMIT 1));

INSERT INTO on_genre_subscription (subscriber_id, genre_id, notification_settings) VALUES
    ((SELECT id FROM users WHERE nickname = 'ivan_reader'),  (SELECT id FROM genre WHERE title = 'Комп''ютерні науки' LIMIT 1), 'recomend'),
    ((SELECT id FROM users WHERE nickname = 'lesya_poet'),   (SELECT id FROM genre WHERE title = 'Драматургія' LIMIT 1),        'nothing');

-- ============================================================================
-- 2. ПЕРЕВІРКА ВСТАВЛЕНИХ ДАНИХ
-- ============================================================================
SELECT * FROM users;
SELECT * FROM book;
SELECT * FROM rate;

-- ============================================================================
-- 3. НЕГАТИВНІ ТЕСТИ ДЛЯ ПЕРЕВІРКИ CHECK (РОЗКОМЕНТОВУВАТИ ТА ЗАПУСКАТИ ПО ОДНОМУ)
-- ============================================================================

-- Помилка: violates check constraint "user_subscription_check" (next_pay < subscription_date)
-- INSERT INTO user_subscription (user_id, subscription_date, next_pay, plan)
-- VALUES ((SELECT id FROM users WHERE nickname = 'max_admin'), '2026-12-10 10:00:00', '2026-12-01 10:00:00', 'basic');

-- Помилка: violates check constraint "book_metadata_pages_check" (pages <= 0)
-- UPDATE book_metadata SET pages = 0 WHERE book_isbn = '978-966-01-0001-1';

-- Помилка: violates check constraint "genre_check" (parent_genre_id = id)
-- INSERT INTO genre (id, parent_genre_id, title)
-- VALUES ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Циклічний жанр');

-- Помилка: violates check constraint "rate_rating_check" (rating поза межами 1..5)
-- INSERT INTO rate (user_id, book_isbn, text, rating, type)
-- VALUES ((SELECT id FROM users WHERE nickname = 'max_admin'), '978-966-01-0001-1', 'Невалідна оцінка', 6, 'review');

-- Помилка: violates check constraint "rate_check" (обидва поля rating і text є NULL)
-- INSERT INTO rate (user_id, book_isbn, text, rating, type)
-- VALUES ((SELECT id FROM users WHERE nickname = 'max_admin'), '978-966-01-0001-1', NULL, NULL, 'comment');

-- Помилка: violates check constraint "on_user_subscription_check" (підписка на самого себе)
-- INSERT INTO on_user_subscription (subscriber_id, subscribed_on_id)
-- VALUES ((SELECT id FROM users WHERE nickname = 'max_admin'), (SELECT id FROM users WHERE nickname = 'max_admin'));