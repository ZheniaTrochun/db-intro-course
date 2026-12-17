-- 1. Дані користувачів
INSERT INTO users (nickname, name, email, avatar, login, password)
VALUES
('Alice', 'Alice Brown', 'alice@example.com', 'alice.png', 'alice01', 'hash_alice'),
('Bob', 'Bob Smith', 'bob@example.com', 'bob.png', 'bob01', 'hash_bob'),
('Charlie', 'Charlie Green', 'charlie@example.com', 'charlie.png', 'charlie01', 'hash_charlie'),
('Diana', 'Diana White', 'diana@example.com', 'diana.png', 'diana01', 'hash_diana'),
('Ethan', 'Ethan Black', 'ethan@example.com', 'ethan.png', 'ethan01', 'hash_ethan');

-- 2. Дані ігор
INSERT INTO games (title, description, release_date, price, developer, publisher, cover_url)
VALUES
('The Witcher 3', 'Role-playing game', '2015-05-19', 39.99, 'CD Projekt Red', 'CD Projekt', 'witcher.jpg'),
('Minecraft', 'Sandbox game', '2011-11-18', 29.99, 'Mojang', 'Mojang', 'minecraft.jpg'),
('Stardew Valley', 'Farming simulation game', '2016-02-26', 14.99, 'ConcernedApe', 'ConcernedApe', 'stardew.jpg'),
('Portal 2', 'Puzzle platform game', '2011-04-19', 9.99, 'Valve', 'Valve', 'portal2.jpg'),
('Hades', 'Roguelike action game', '2020-09-17', 24.99, 'Supergiant Games', 'Supergiant Games', 'hades.jpg');

-- 3. Дані жанрів
INSERT INTO genres (name, description)
VALUES
('RPG', 'Role-playing games'),
('Sandbox', 'Open-ended sandbox games'),
('Simulation', 'Simulation games'),
('Puzzle', 'Puzzle games'),
('Action', 'Action games');

-- 4. Бібліотеки користувачів
INSERT INTO libraries (user_id)
VALUES (1), (2), (3), (4), (5);

-- 5. Ігри в бібліотеках
INSERT INTO library_games (library_id, game_id)
VALUES
(1, 1),
(1, 2),
(2, 2),
(3, 3),
(4, 4);

-- 6. Жанри ігор
INSERT INTO game_genres (game_id, genre_id)
VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

-- 7. Покупки
INSERT INTO purchases (user_id, game_id, purchase_date, price, payment_method)
VALUES
(1, 1, '2026-01-10', 39.99, 'Card'),
(2, 2, '2026-01-12', 29.99, 'PayPal'),
(3, 3, '2026-01-15', 14.99, 'Card'),
(4, 4, '2026-01-18', 9.99, 'Card'),
(5, 5, '2026-01-20', 24.99, 'PayPal');

-- 8. Відгуки
INSERT INTO reviews (user_id, game_id, rating, comment)
VALUES
(1, 1, 10, 'Amazing game!'),
(2, 2, 9, 'Very creative and fun.'),
(3, 3, 10, 'Relaxing and enjoyable.'),
(4, 4, 9, 'Great puzzles.'),
(5, 5, 10, 'Excellent combat system.');

-- 9. Досягнення
INSERT INTO achievements (game_id, name, description)
VALUES
(1, 'Monster Slayer', 'Defeat your first monster.'),
(2, 'Getting Wood', 'Collect wood for the first time.'),
(3, 'Greenhorn', 'Earn your first amount of gold.'),
(4, 'Wake Up Call', 'Complete the first test chamber.'),
(5, 'Escaped Tartarus', 'Escape from Tartarus.');

-- 10. Досягнення користувачів
INSERT INTO user_achievements (achievement_id, user_id, unlocked_at)
VALUES
(1, 1, '2026-01-11'),
(2, 2, '2026-01-13'),
(3, 3, '2026-01-16'),
(4, 4, '2026-01-19'),
(5, 5, '2026-01-21');