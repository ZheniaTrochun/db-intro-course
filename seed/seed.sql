-- Run after create_3nf.sql; deferred photo/report target checks run at commit.
BEGIN;

INSERT INTO USERS (
    user_id, email, pass_hash, display_name, avatar_url, role, created_at
)
VALUES
    (1, 'olena@example.com', 'sample-hash-01', 'Олена', NULL, 'user', '2026-01-10 09:00:00+02'),
    (2, 'taras@example.com', 'sample-hash-02', 'Тарас', NULL, 'user', '2026-01-12 11:30:00+02'),
    (3, 'marta.moderator@example.com', 'sample-hash-03', 'Марта', NULL, 'moderator', '2025-12-01 10:00:00+02'),
    (4, 'admin@example.com', 'sample-hash-04', 'Адміністратор', NULL, 'admin', '2025-11-15 08:00:00+02'),
    (5, 'andrii@example.com', 'sample-hash-05', 'Андрій', NULL, 'user', '2026-02-02 14:15:00+02'),
    (6, 'iryna@example.com', 'sample-hash-06', 'Ірина', NULL, 'user', '2026-01-20 16:45:00+02'),
    (7, 'sofia@example.com', 'sample-hash-07', 'Софія', NULL, 'user', '2026-03-05 13:20:00+02'),
    (8, 'bohdan@example.com', 'sample-hash-08', 'Богдан', NULL, 'user', '2026-03-07 10:10:00+02'),
    (9, 'kateryna@example.com', 'sample-hash-09', 'Катерина', NULL, 'user', '2026-03-09 12:00:00+02'),
    (10, 'maksym@example.com', 'sample-hash-10', 'Максим', NULL, 'user', '2026-03-11 08:30:00+02'),
    (11, 'nazar@example.com', 'sample-hash-11', 'Назар', NULL, 'user', '2026-03-13 09:45:00+02'),
    (12, 'yulia@example.com', 'sample-hash-12', 'Юлія', NULL, 'user', '2026-03-15 15:10:00+02'),
    (13, 'roman@example.com', 'sample-hash-13', 'Роман', NULL, 'user', '2026-03-17 11:25:00+02'),
    (14, 'alina@example.com', 'sample-hash-14', 'Аліна', NULL, 'user', '2026-03-19 17:40:00+02'),
    (15, 'deleted@example.com', 'sample-hash-15', 'Видалений користувач', NULL, 'user', '2025-10-01 12:00:00+03'),
    (16, 'ivan.old@example.com', 'sample-hash-16', 'Іван', NULL, 'user', '2025-09-12 10:00:00+03'),
    (17, 'oksana.old@example.com', 'sample-hash-17', 'Оксана', NULL, 'user', '2025-11-03 18:30:00+02');

INSERT INTO USER_DELETION (user_id, deleted_at)
VALUES
    (15, '2026-01-05 12:00:00+02'),
    (16, '2026-02-14 09:00:00+02'),
    (17, '2026-03-01 20:15:00+02');

INSERT INTO CITY (city_id, name, region)
VALUES
    (1, 'Київ', 'Київська область'),
    (2, 'Львів', 'Львівська область'),
    (3, 'Одеса', 'Одеська область'),
    (4, 'Харків', 'Харківська область'),
    (5, 'Дніпро', 'Дніпропетровська область');

INSERT INTO VENUE_TYPE (venue_type_id, name)
VALUES
    (1, 'Шаурмічна'),
    (2, 'Фастфуд'),
    (3, 'Кафе'),
    (4, 'Вулична їжа'),
    (5, 'Донер-кебаб'),
    (6, 'Буріто');

INSERT INTO FEATURE (feature_id, name)
VALUES
    (1, 'Доставка'),
    (2, 'Літній майданчик'),
    (3, 'Вегетаріанські страви'),
    (4, 'Працює допізна'),
    (5, 'Безготівкова оплата'),
    (6, 'Халяль'),
    (7, 'Самовивіз'),
    (8, 'Доступно для людей на кріслах колісних');

INSERT INTO VENUE (
    venue_id, city_id, created_by, status, name, description, address,
    latitude, longitude, phone_number, website, created_at
)
VALUES
    (1, 1, 6, 'approved', 'Шаурма на Подолі', 'Шаурма з куркою та свіжими овочами.', 'вул. Спаська, 5, Київ', 50.4652, 30.5153, '+380441112233', 'https://podil-shawarma.example.com', '2026-01-21 10:00:00+02'),
    (2, 2, 7, 'approved', 'Львівський лаваш', 'Лаваш із локальними соусами та м’ясом на грилі.', 'просп. Свободи, 12, Львів', 49.8419, 24.0315, '+380322223344', 'https://lviv-lavash.example.com', '2026-02-10 12:00:00+02'),
    (3, 3, 5, 'approved', 'Причал', 'Швидкі страви та шаурма неподалік від моря.', 'вул. Дерибасівська, 18, Одеса', 46.4846, 30.7356, '+380482223344', 'https://prychal.example.com', '2026-02-15 09:30:00+02'),
    (4, 1, 1, 'pending', 'Зелений лаваш', 'Меню з овочевими та м’ясними начинками.', 'вул. Велика Васильківська, 20, Київ', 50.4354, 30.5162, '+380443334455', 'https://green-lavash.example.com', '2026-03-10 15:00:00+02'),
    (5, 2, 2, 'rejected', 'Нічний гриль', 'Невеликий заклад із вечірнім меню.', 'вул. Городоцька, 44, Львів', 49.8397, 24.0101, '+380322223355', 'https://night-grill.example.com', '2026-03-12 17:00:00+02'),
    (6, 4, 8, 'approved', 'Харківський донер', 'Донер із м’ясом, овочами та домашніми соусами.', 'вул. Сумська, 30, Харків', 49.9935, 36.2304, '+380577778801', 'https://kharkiv-doner.example.com', '2026-03-14 11:00:00+02'),
    (7, 5, 9, 'approved', 'Дніпровський рулет', 'Ситні роли з м’ясом і сезонними овочами.', 'просп. Дмитра Яворницького, 45, Дніпро', 48.4647, 35.0462, '+380567778802', 'https://dnipro-roll.example.com', '2026-03-15 12:00:00+02'),
    (8, 1, 10, 'approved', 'Буріто біля метро', 'Буріто та шаурма з гострими соусами.', 'вул. Хрещатик, 22, Київ', 50.4474, 30.5225, '+380441112238', 'https://metro-burrito.example.com', '2026-03-16 13:00:00+02'),
    (9, 2, 11, 'approved', 'Лаваш і зелень', 'Свіжі лаваші з овочевими начинками.', 'вул. Коперника, 8, Львів', 49.8440, 24.0260, '+380322223349', 'https://lavash-greens.example.com', '2026-03-17 14:00:00+02'),
    (10, 3, 12, 'approved', 'Одеський донер', 'Донер-кебаб та швидкі обіди.', 'вул. Пушкінська, 31, Одеса', 46.4775, 30.7326, '+380482223350', 'https://odesa-doner.example.com', '2026-03-18 15:00:00+02'),
    (11, 4, 13, 'approved', 'Слобожанська шаурма', 'Класична шаурма з куркою та яловичиною.', 'просп. Науки, 12, Харків', 50.0158, 36.2260, '+380577778811', 'https://slobozhanska.example.com', '2026-03-19 16:00:00+02'),
    (12, 5, 14, 'pending', 'Вогонь і лаваш', 'Гострі страви, приготовані на грилі.', 'вул. Воскресенська, 10, Дніпро', 48.4670, 35.0400, '+380567778812', 'https://fire-lavash.example.com', '2026-03-20 17:00:00+02'),
    (13, 1, 7, 'approved', 'Київський буріто', 'Буріто з вибором м’яса та овочів.', 'вул. Січових Стрільців, 25, Київ', 50.4540, 30.5030, '+380441112243', 'https://kyiv-burrito.example.com', '2026-03-21 10:00:00+02'),
    (14, 3, 8, 'approved', 'Морський гриль', 'Страви на грилі та шаурма біля центру.', 'вул. Грецька, 15, Одеса', 46.4820, 30.7410, '+380482223354', 'https://sea-grill.example.com', '2026-03-22 11:00:00+02'),
    (15, 2, 9, 'approved', 'Львівська хвиля', 'Лаваш із сезонними продуктами.', 'вул. Личаківська, 40, Львів', 49.8390, 24.0470, '+380322223355', 'https://lviv-wave.example.com', '2026-03-23 12:00:00+02');

INSERT INTO VENUE_TYPE_ASSIGNMENT (venue_id, venue_type_id)
SELECT series.venue_id, ((series.venue_id - 1) % 6) + 1
FROM generate_series(1, 15) AS series(venue_id);
INSERT INTO VENUE_TYPE_ASSIGNMENT (venue_id, venue_type_id)
VALUES (1, 4), (3, 4), (6, 1), (8, 6), (10, 2), (13, 2), (15, 4);

INSERT INTO VENUE_FEATURE (venue_id, feature_id)
SELECT series.venue_id, ((series.venue_id - 1) % 8) + 1
FROM generate_series(1, 15) AS series(venue_id);
INSERT INTO VENUE_FEATURE (venue_id, feature_id)
VALUES (1, 4), (2, 5), (3, 6), (4, 3), (6, 5), (8, 1), (10, 7), (12, 8), (14, 8);

INSERT INTO USER_FAVORITE (user_id, venue_id, created_at)
SELECT users.user_id, venues.venue_id,
       TIMESTAMPTZ '2026-03-01 12:00:00+02' + (users.user_id * INTERVAL '1 hour')
FROM generate_series(1, 15) AS users(user_id)
JOIN generate_series(1, 15) AS venues(venue_id)
    ON venues.venue_id = ((users.user_id + 4) % 15) + 1;
INSERT INTO USER_FAVORITE (user_id, venue_id, created_at)
VALUES (1, 1, '2026-03-02 12:00:00+02'), (2, 1, '2026-03-03 14:30:00+02'), (5, 3, '2026-03-04 18:15:00+02');

INSERT INTO WORKING_HOURS (working_hours_id, venue_id, weekday, opens_at, closes_at)
SELECT series.venue_id, series.venue_id, ((series.venue_id - 1) % 7) + 1, '10:00', '22:00'
FROM generate_series(1, 15) AS series(venue_id);
INSERT INTO WORKING_HOURS (working_hours_id, venue_id, weekday, opens_at, closes_at)
VALUES (16, 1, 2, '10:00', '22:00'), (17, 2, 5, '11:00', '23:00'), (18, 3, 6, '10:00', '00:00');

INSERT INTO MENU_ITEM (menu_item_id, venue_id, name, description, price, is_available)
SELECT series.venue_id, series.venue_id,
       CASE WHEN series.venue_id % 3 = 0 THEN 'Донер дня ' ELSE 'Шаурма дня ' END || series.venue_id,
       'Фірмова страва закладу зі свіжими інгредієнтами.',
       120 + series.venue_id * 5,
       series.venue_id % 5 <> 0
FROM generate_series(1, 15) AS series(venue_id);

INSERT INTO MODERATION_ACTION (
    moderation_action_id, venue_id, moderator_id, action, note, created_at
)
VALUES
    (1, 1, 3, 'approve', 'Інформацію про заклад перевірено.', '2026-01-22 10:00:00+02'),
    (2, 2, 3, 'approve', 'Адресу та контакти підтверджено.', '2026-02-11 11:00:00+02'),
    (3, 5, 3, 'reject', 'Потрібно підтвердити адресу закладу.', '2026-03-13 09:00:00+02'),
    (4, 4, 3, 'request_changes', 'Додайте точніші контактні дані.', '2026-03-11 10:00:00+02'),
    (5, 6, 3, 'approve', 'Заклад відповідає вимогам.', '2026-03-15 10:00:00+02');

INSERT INTO REVIEW (
    review_id, venue_id, user_id, rating, text, visited_on, status, created_at, updated_at
)
SELECT series.review_id,
       ((series.review_id - 1) / 2) + 1,
       ((series.review_id - 1) % 15) + 1,
       ((series.review_id * 3) % 10) + 1,
       'Відгук відвідувача про заклад #' || (((series.review_id - 1) / 2) + 1) || ', запис #' || series.review_id || '.',
       DATE '2026-03-01' + series.review_id,
       CASE WHEN series.review_id = 10 THEN 'hidden'::review_status ELSE 'visible'::review_status END,
       TIMESTAMPTZ '2026-03-02 12:00:00+02' + (series.review_id * INTERVAL '1 day'),
       TIMESTAMPTZ '2026-03-02 12:00:00+02' + (series.review_id * INTERVAL '1 day')
FROM generate_series(1, 30) AS series(review_id);

-- ще кілька відгуків за квітень і травень, щоб по місяцях було видно як змінюється оцінка
INSERT INTO REVIEW (
    review_id, venue_id, user_id, rating, text, visited_on, status, created_at, updated_at
)
VALUES
    (31, 1, 7, 7, 'Стало помітно краще, соус вже не такий гострий.', '2026-04-08', 'visible', '2026-04-09 13:00:00+02', '2026-04-09 13:00:00+02'),
    (32, 1, 8, 8, 'Свіжий лаваш і багато м''яса.', '2026-04-20', 'visible', '2026-04-21 19:30:00+02', '2026-04-21 19:30:00+02'),
    (33, 1, 9, 9, 'Найкраща шаурма на Подолі за останній час.', '2026-05-11', 'visible', '2026-05-12 12:15:00+02', '2026-05-12 12:15:00+02'),
    (34, 2, 10, 5, 'Довго чекав, шаурма була трохи холодна.', '2026-04-14', 'visible', '2026-04-15 14:40:00+02', '2026-04-15 14:40:00+02'),
    (35, 2, 11, 4, 'Мало начинки, забагато капусти.', '2026-05-03', 'visible', '2026-05-04 18:05:00+02', '2026-05-04 18:05:00+02'),
    (36, 2, 12, 3, 'Лаваш розвалився, більше не прийду.', '2026-05-22', 'visible', '2026-05-23 20:20:00+02', '2026-05-23 20:20:00+02'),
    (37, 3, 13, 8, 'Смачний донер і швидке обслуговування.', '2026-04-26', 'visible', '2026-04-27 11:50:00+02', '2026-04-27 11:50:00+02');

INSERT INTO VENUE_CLAIM (
    venue_claim_id, venue_id, claimant_id, contact_info, evidence,
    status, reviewed_by, reviewed_at, review_note, created_at
)
VALUES
    (1, 1, 6, 'iryna@example.com', 'Посилання на офіційну сторінку закладу.', 'approved', 4, '2026-02-01 10:00:00+02', 'Контакт підтверджено.', '2026-01-25 09:00:00+02'),
    (2, 2, 7, 'sofia@example.com', 'Документ із даними про заклад.', 'pending', NULL, NULL, NULL, '2026-03-08 14:00:00+02'),
    (3, 3, 5, 'andrii@example.com', 'Звернення від представника закладу.', 'rejected', 4, '2026-03-10 16:00:00+02', 'Наданих підтверджень недостатньо.', '2026-03-09 11:00:00+02'),
    (4, 6, 8, 'bohdan@example.com', 'Договір оренди приміщення.', 'approved', 4, '2026-03-16 10:00:00+02', 'Дані перевірено.', '2026-03-14 11:00:00+02'),
    (5, 8, 10, 'maksym@example.com', 'Підтвердження від власника.', 'pending', NULL, NULL, NULL, '2026-03-18 12:00:00+02');

INSERT INTO VENUE_STAFF (venue_id, user_id, role, added_by, added_at)
SELECT series.venue_id, series.venue_id,
       CASE WHEN series.venue_id % 3 = 0 THEN 'manager'::venue_staff_role ELSE 'owner'::venue_staff_role END,
       4,
       TIMESTAMPTZ '2026-02-02 10:00:00+02' + (series.venue_id * INTERVAL '1 day')
FROM generate_series(1, 15) AS series(venue_id);
INSERT INTO VENUE_STAFF (venue_id, user_id, role, added_by, added_at)
VALUES (1, 2, 'manager', 6, '2026-02-03 10:00:00+02'), (2, 8, 'manager', 7, '2026-02-12 12:00:00+02');

INSERT INTO PROMOTION (
    promotion_id, venue_id, created_by, type, title, description, image_url,
    starts_at, ends_at, status, reviewed_by, reviewed_at, review_note
)
VALUES
    (1, 1, 6, 'offer', 'Комбо зі знижкою', 'Знижка на шаурму та напій у будні.', 'https://images.example.com/promo-1.jpg', '2026-03-01 00:00:00+02', '2026-12-31 23:59:59+02', 'active', 3, '2026-02-25 10:00:00+02', 'Акцію погоджено.'),
    (2, 2, 7, 'featured', 'Заклад тижня', 'Спробуйте фірмовий лаваш.', 'https://images.example.com/promo-2.jpg', '2026-04-01 00:00:00+03', '2026-12-31 23:59:59+02', 'pending', NULL, NULL, NULL),
    (3, 3, 3, 'offer', 'Обідня пропозиція', 'Спеціальна ціна на обіднє меню.', 'https://images.example.com/promo-3.jpg', '2026-03-15 00:00:00+02', '2026-11-30 23:59:59+02', 'rejected', 3, '2026-03-12 10:00:00+02', 'Виправте умови та зображення акції.'),
    (4, 6, 6, 'offer', 'Донер тижня', 'Знижка на донер із куркою.', 'https://images.example.com/promo-4.jpg', '2026-04-01 00:00:00+03', '2026-06-30 23:59:59+03', 'active', 3, '2026-03-25 10:00:00+02', 'Погоджено.'),
    (5, 8, 8, 'featured', 'Буріто дня', 'Спробуйте нову гостру начинку.', 'https://images.example.com/promo-5.jpg', '2026-04-05 00:00:00+03', '2026-07-01 23:59:59+03', 'draft', NULL, NULL, NULL),
    (6, 10, 10, 'offer', 'Обід в Одесі', 'Спеціальна пропозиція на обід.', 'https://images.example.com/promo-6.jpg', '2026-04-10 00:00:00+03', '2026-06-10 23:59:59+03', 'active', 3, '2026-04-01 10:00:00+03', 'Погоджено.');

INSERT INTO REVIEW_COMMENT (
    review_comment_id, review_id, user_id, parent_comment_id, text, is_official, created_at
)
SELECT series.review_id, series.review_id, ((series.review_id - 1) / 2) + 1, NULL,
       'Дякуємо за відгук! Раді бачити вас знову.',
       TRUE,
       TIMESTAMPTZ '2026-03-05 12:00:00+02' + (series.review_id * INTERVAL '1 day')
FROM generate_series(1, 15) AS series(review_id);
INSERT INTO REVIEW_COMMENT (
    review_comment_id, review_id, user_id, parent_comment_id, text, is_official, created_at
)
VALUES
    (16, 1, 2, 1, 'Підтверджую, соус справді вдалий.', FALSE, '2026-03-10 10:00:00+02'),
    (17, 3, 5, 3, 'Дякую за відповідь!', FALSE, '2026-03-11 11:00:00+02'),
    (18, 5, 8, 5, 'Підкажіть, чи є вегетаріанський варіант?', FALSE, '2026-03-12 12:00:00+02'),
    (19, 7, 12, 7, 'Так, є кілька варіантів.', FALSE, '2026-03-13 13:00:00+02'),
    (20, 9, NULL, NULL, 'Коментар перевірено модератором.', FALSE, '2026-03-14 14:00:00+02');

INSERT INTO PHOTO (photo_id, uploaded_by, url, created_at)
SELECT series.photo_id, ((series.photo_id - 1) % 14) + 1,
       'https://images.example.com/sample-photo-' || series.photo_id || '.jpg',
       TIMESTAMPTZ '2026-03-01 10:00:00+02' + (series.photo_id * INTERVAL '1 day')
FROM generate_series(1, 15) AS series(photo_id);
INSERT INTO PHOTO_VENUE (photo_id, venue_id)
SELECT series.photo_id, series.photo_id
FROM generate_series(1, 8) AS series(photo_id);
INSERT INTO PHOTO_REVIEW (photo_id, review_id)
SELECT series.photo_id, series.photo_id - 8
FROM generate_series(9, 15) AS series(photo_id);

INSERT INTO REPORT (report_id, reporter_id, reason, status, handled_by, created_at)
VALUES
    (1, 2, 'Можливо, відгук не відповідає правилам спільноти.', 'resolved', 3, '2026-03-07 10:00:00+02'),
    (2, 1, 'Потрібно перевірити зміст коментаря.', 'open', NULL, '2026-03-08 12:00:00+02'),
    (3, 8, 'Адреса закладу може бути некоректною.', 'dismissed', 3, '2026-03-09 14:00:00+02'),
    (4, 9, 'Відгук містить образливий текст.', 'open', NULL, '2026-03-10 14:00:00+02'),
    (5, 10, 'Коментар може містити спам.', 'resolved', 3, '2026-03-11 14:00:00+02'),
    (6, 11, 'Потрібно перевірити адресу закладу.', 'open', NULL, '2026-03-12 14:00:00+02'),
    (7, 12, 'Відгук може бути неактуальним.', 'dismissed', 3, '2026-03-13 14:00:00+02'),
    (8, 13, 'Коментар порушує правила спільноти.', 'resolved', 3, '2026-03-14 14:00:00+02'),
    (9, 14, 'Інформація про заклад здається некоректною.', 'open', NULL, '2026-03-15 14:00:00+02');
INSERT INTO REPORT_REVIEW (report_id, review_id) VALUES (1, 5), (4, 10), (7, 15);
INSERT INTO REPORT_COMMENT (report_id, comment_id) VALUES (2, 20), (5, 16), (8, 17);
INSERT INTO REPORT_VENUE (report_id, venue_id) VALUES (3, 5), (6, 8), (9, 12);

INSERT INTO PROMOTION_STAT (
    promotion_stat_id, promotion_id, stat_date, impressions, clicks
)
VALUES
    (1, 1, '2026-03-01', 1250, 84),
    (2, 1, '2026-03-02', 1430, 97),
    (3, 1, '2026-03-03', 1510, 103),
    (4, 2, '2026-04-01', 980, 51),
    (5, 2, '2026-04-02', 1100, 63),
    (6, 3, '2026-03-15', 650, 32),
    (7, 4, '2026-04-01', 870, 45),
    (8, 4, '2026-04-02', 920, 52),
    (9, 5, '2026-04-05', 540, 27),
    (10, 6, '2026-04-10', 760, 40);

SELECT setval(pg_get_serial_sequence('users', 'user_id'), (SELECT MAX(user_id) FROM USERS));
SELECT setval(pg_get_serial_sequence('city', 'city_id'), (SELECT MAX(city_id) FROM CITY));
SELECT setval(pg_get_serial_sequence('venue_type', 'venue_type_id'), (SELECT MAX(venue_type_id) FROM VENUE_TYPE));
SELECT setval(pg_get_serial_sequence('feature', 'feature_id'), (SELECT MAX(feature_id) FROM FEATURE));
SELECT setval(pg_get_serial_sequence('venue', 'venue_id'), (SELECT MAX(venue_id) FROM VENUE));
SELECT setval(pg_get_serial_sequence('working_hours', 'working_hours_id'), (SELECT MAX(working_hours_id) FROM WORKING_HOURS));
SELECT setval(pg_get_serial_sequence('menu_item', 'menu_item_id'), (SELECT MAX(menu_item_id) FROM MENU_ITEM));
SELECT setval(pg_get_serial_sequence('moderation_action', 'moderation_action_id'), (SELECT MAX(moderation_action_id) FROM MODERATION_ACTION));
SELECT setval(pg_get_serial_sequence('review', 'review_id'), (SELECT MAX(review_id) FROM REVIEW));
SELECT setval(pg_get_serial_sequence('venue_claim', 'venue_claim_id'), (SELECT MAX(venue_claim_id) FROM VENUE_CLAIM));
SELECT setval(pg_get_serial_sequence('promotion', 'promotion_id'), (SELECT MAX(promotion_id) FROM PROMOTION));
SELECT setval(pg_get_serial_sequence('review_comment', 'review_comment_id'), (SELECT MAX(review_comment_id) FROM REVIEW_COMMENT));
SELECT setval(pg_get_serial_sequence('photo', 'photo_id'), (SELECT MAX(photo_id) FROM PHOTO));
SELECT setval(pg_get_serial_sequence('report', 'report_id'), (SELECT MAX(report_id) FROM REPORT));
SELECT setval(pg_get_serial_sequence('promotion_stat', 'promotion_stat_id'), (SELECT MAX(promotion_stat_id) FROM PROMOTION_STAT));

COMMIT;
