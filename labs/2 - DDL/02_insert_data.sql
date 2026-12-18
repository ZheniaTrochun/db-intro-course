-- 1. Users
INSERT INTO users (user_id, nickname, name, email, avatar, login, password_hash)
VALUES
(1, 'player_one', 'Alex Morgan', 'alex@example.com', 'alex.png', 'alex01', 'demo_hash_001'),
(2, 'nightwolf', 'Daniel Smith', 'daniel@example.com', 'daniel.png', 'daniel02', 'demo_hash_002'),
(3, 'star_girl', 'Emma Wilson', 'emma@example.com', 'emma.png', 'emma03', 'demo_hash_003'),
(4, 'pixelmaster', 'James Brown', 'james@example.com', 'james.png', 'james04', 'demo_hash_004'),
(5, 'gamer_pro', 'Olivia Davis', 'olivia@example.com', 'olivia.png', 'olivia05', 'demo_hash_005');

-- 2. Games
INSERT INTO games (game_id, title, description, release_date, price, developer, publisher, cover_url)
VALUES
(1, 'The Witcher 3', 'Open-world role-playing game', '2015-05-19', 29.99, 'CD Projekt Red', 'CD Projekt', 'witcher.jpg'),
(2, 'Minecraft', 'Sandbox building game', '2011-11-18', 26.95, 'Mojang', 'Mojang Studios', 'minecraft.jpg'),
(3, 'Cyberpunk 2077', 'Futuristic role-playing game', '2020-12-10', 49.99, 'CD Projekt Red', 'CD Projekt', 'cyberpunk.jpg'),
(4, 'Stardew Valley', 'Farming simulation game', '2016-02-26', 14.99, 'ConcernedApe', 'ConcernedApe', 'stardew.jpg'),
(5, 'Terraria', 'Adventure sandbox game', '2011-05-16', 9.99, 'Re-Logic', 'Re-Logic', 'terraria.jpg');

-- 3. Genres
INSERT INTO genres (genre_id, name, description)
VALUES
(1, 'RPG', 'Role-playing games'),
(2, 'Sandbox', 'Games with open-ended gameplay'),
(3, 'Adventure', 'Games focused on exploration'),
(4, 'Simulation', 'Games that simulate real activities'),
(5, 'Action', 'Games focused on active gameplay');

-- 4. Libraries
INSERT INTO libraries (library_id, user_id)
VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5);

-- 5. Purchases
INSERT INTO purchases (purchase_id, user_id, game_id, purchase_date, price, payment_method)
VALUES
(1, 1, 1, '2026-01-10', 29.99, 'Card'),
(2, 2, 2, '2026-01-12', 26.95, 'PayPal'),
(3, 3, 3, '2026-01-15', 49.99, 'Card'),
(4, 4, 4, '2026-01-18', 14.99, 'Card'),
(5, 5, 5, '2026-01-20', 9.99, 'PayPal');

-- 6. Library_Game
INSERT INTO library_game (id, library_id, game_id, added_at)
VALUES
(1, 1, 1, '2026-01-10'),
(2, 2, 2, '2026-01-12'),
(3, 3, 3, '2026-01-15'),
(4, 4, 4, '2026-01-18'),
(5, 5, 5, '2026-01-20');

-- 7. Game_Genre
INSERT INTO game_genre (id, game_id, genre_id)
VALUES
(1, 1, 1),
(2, 2, 2),
(3, 3, 1),
(4, 4, 4),
(5, 5, 3);

-- 8. Reviews
INSERT INTO reviews (review_id, user_id, game_id, rating, comment)
VALUES
(1, 1, 1, 10, 'Amazing game with a great story'),
(2, 2, 2, 9, 'Very creative and entertaining'),
(3, 3, 3, 8, 'Interesting world and characters'),
(4, 4, 4, 10, 'Relaxing and enjoyable game'),
(5, 5, 5, 9, 'Fun game with many possibilities');

-- 9. Achievements
INSERT INTO achievements (achievement_id, game_id, name, description)
VALUES
(1, 1, 'Monster Hunter', 'Defeat your first monster'),
(2, 2, 'Getting Wood', 'Collect wood for the first time'),
(3, 3, 'The Fool', 'Complete the first main mission'),
(4, 4, 'Greenhorn', 'Earn your first amount of money'),
(5, 5, 'Timber!', 'Chop down your first tree');

-- 10. User_Achievement
INSERT INTO user_achievement (id, achievement_id, user_id, unlocked_at)
VALUES
(1, 1, 1, '2026-01-11'),
(2, 2, 2, '2026-01-13'),
(3, 3, 3, '2026-01-16'),
(4, 4, 4, '2026-01-19'),
(5, 5, 5, '2026-01-21');