DROP TABLE IF EXISTS CharacterVoiceCast CASCADE;
DROP TABLE IF EXISTS MediaCharacters CASCADE;
DROP TABLE IF EXISTS MediaStaff CASCADE;
DROP TABLE IF EXISTS MediaStudio CASCADE;
DROP TABLE IF EXISTS MediaGenre CASCADE;
DROP TABLE IF EXISTS UserMediaStats CASCADE;
DROP TABLE IF EXISTS StaffRole CASCADE;
DROP TABLE IF EXISTS WatchStatus CASCADE;
DROP TABLE IF EXISTS MediaStatus CASCADE;
DROP TABLE IF EXISTS MediaType CASCADE;
DROP TABLE IF EXISTS Characters CASCADE;
DROP TABLE IF EXISTS Person CASCADE;
DROP TABLE IF EXISTS Studio CASCADE;
DROP TABLE IF EXISTS Genre CASCADE;
DROP TABLE IF EXISTS UserData CASCADE;
DROP TABLE IF EXISTS MediaItem CASCADE;

-- 1. ДОВІДНИКИ (виділені під час нормалізації до 3NF)

CREATE TABLE MediaType (
    type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE MediaStatus (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE WatchStatus (
    status_id SERIAL PRIMARY KEY,
    status_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE StaffRole (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Genre (
    genre_id SERIAL PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Studio (
    studio_id SERIAL PRIMARY KEY,
    studio_name VARCHAR(50) NOT NULL UNIQUE,
    establishment_date DATE
);

-- ОСНОВНІ СУТНОСТІ (3NF)

CREATE TABLE Person (
    person_id SERIAL PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    biography TEXT
);

CREATE TABLE Characters (
    character_id SERIAL PRIMARY KEY,
    character_name VARCHAR(50) NOT NULL,
    character_description TEXT
);

CREATE TABLE UserData (
    user_id SERIAL PRIMARY KEY,
    user_name VARCHAR(50) NOT NULL UNIQUE,
    user_description TEXT DEFAULT 'No bio provided'
);

CREATE TABLE MediaItem (
    title_id SERIAL PRIMARY KEY,
    title_name VARCHAR(200) NOT NULL,
    type_id INTEGER NOT NULL REFERENCES MediaType(type_id) ON DELETE RESTRICT,
    release_date DATE,
    status_id INTEGER NOT NULL REFERENCES MediaStatus(status_id) ON DELETE RESTRICT,
    score NUMERIC(4, 2) CHECK (score >= 0 AND score <= 10),
    synopsis TEXT
);

-- 3. ЗВ'ЯЗУЮЧІ ТАБЛИЦІ (2NF / 3NF)

CREATE TABLE MediaGenre (
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES Genre(genre_id) ON DELETE CASCADE,
    PRIMARY KEY (title_id, genre_id)
);

CREATE TABLE MediaStudio (
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    studio_id INTEGER NOT NULL REFERENCES Studio(studio_id) ON DELETE CASCADE,
    PRIMARY KEY (title_id, studio_id)
);

CREATE TABLE MediaStaff (
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    person_id INTEGER NOT NULL REFERENCES Person(person_id) ON DELETE CASCADE,
    role_id INTEGER NOT NULL REFERENCES StaffRole(role_id) ON DELETE RESTRICT,
    PRIMARY KEY (title_id, person_id, role_id)
);

-- Декомпозиція персонажів у тайтлі (2NF): спочатку факт появи персонажа, потім озвучування
CREATE TABLE MediaCharacters (
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    character_id INTEGER NOT NULL REFERENCES Characters(character_id) ON DELETE CASCADE,
    character_role VARCHAR(20) NOT NULL DEFAULT 'Main' CHECK (character_role IN ('Main', 'Supporting')),
    PRIMARY KEY (title_id, character_id)
);

CREATE TABLE CharacterVoiceCast (
    title_id INTEGER NOT NULL,
    character_id INTEGER NOT NULL,
    person_id INTEGER NOT NULL REFERENCES Person(person_id) ON DELETE CASCADE,
    language VARCHAR(30) NOT NULL DEFAULT 'Japanese',
    PRIMARY KEY (title_id, character_id, person_id),
    CONSTRAINT fk_media_characters
        FOREIGN KEY (title_id, character_id)
        REFERENCES MediaCharacters(title_id, character_id) ON DELETE CASCADE
);

CREATE TABLE UserMediaStats (
    user_id INTEGER NOT NULL REFERENCES UserData(user_id) ON DELETE CASCADE,
    title_id INTEGER NOT NULL REFERENCES MediaItem(title_id) ON DELETE CASCADE,
    user_score INTEGER CHECK (user_score >= 1 AND user_score <= 10),
    status_id INTEGER NOT NULL REFERENCES WatchStatus(status_id) ON DELETE RESTRICT,
    PRIMARY KEY (user_id, title_id)
);

-- НАПОВНЕННЯ ДАНИМИ

INSERT INTO MediaType (type_id, type_name) VALUES
    (1, 'TV'), (2, 'Movie'), (3, 'OVA'), (4, 'ONA'), (5, 'Manga'), (6, 'Light Novel');

INSERT INTO MediaStatus (status_id, status_name) VALUES
    (1, 'Finished'), (2, 'Ongoing'), (3, 'Announced');

INSERT INTO WatchStatus (status_id, status_name) VALUES
    (1, 'Watching'), (2, 'Completed'), (3, 'On-Hold'), (4, 'Dropped'), (5, 'Plan to Watch');

INSERT INTO StaffRole (role_id, role_name) VALUES
    (1, 'Director'),
    (2, 'Storyboard Artist'),
    (3, 'Theme Song Composition'),
    (4, 'Original Music Composer');

INSERT INTO Genre (genre_id, genre_name) VALUES
    (1, 'Action'), (2, 'Psychological'), (3, 'Mystery'), (4, 'Sci-Fi'), (5, 'Supernatural');

INSERT INTO Studio (studio_id, studio_name, establishment_date) VALUES
    (1, 'AIC ASTA', '2003-01-01'),
    (2, 'White Fox', '2007-04-01'),
    (3, 'WIT Studio', '2012-06-01'),
    (4, 'MAPPA', '2011-06-14'),
    (5, 'Bones', '1998-10-01');

INSERT INTO Person (person_id, full_name, birth_date, biography) VALUES
    (1, 'Seiji Kishi', '1969-09-03', 'Japanese anime director known for Persona 4 The Animation and Angel Beats.'),
    (2, 'Shoji Meguro', '1971-06-04', 'Japanese composer and sound director famous for the Persona series soundtrack.'),
    (3, 'Daisuke Namikawa', '1976-04-02', 'Prolific Japanese voice actor who voiced Yu Narukami.'),
    (4, 'Mamoru Miyano', '1983-06-08', 'Japanese voice actor and singer known for voicing Rintaro Okabe and Light Yagami.'),
    (5, 'Tetsuro Araki', '1976-11-05', 'Japanese anime director best known for Attack on Titan and Death Note.');

INSERT INTO Characters (character_id, character_name, character_description) VALUES
    (1, 'Yu Narukami', 'Calm and collected transfer student who moves to Inaba for a year.'),
    (2, 'Rintaro Okabe', 'Self-proclaimed mad scientist Kyoma Hououin and founder of the Future Gadget Lab.'),
    (3, 'Eren Yeager', 'Protagonist who vows to cleanse the earth of giant humanoid Titans.'),
    (4, 'Shigeo Kageyama', 'Middle school boy nicknamed Mob with immense psychic powers.'),
    (5, 'Denji', 'Young man merged with the Chainsaw Devil Pochita.');

INSERT INTO UserData (user_id, user_name, user_description) VALUES
    (1, 'narukami_enjoyer', 'Persona 4 Golden and rhythm games fan.'),
    (2, 'mania_masher', '7K mania player and sci-fi anime enthusiast.'),
    (3, 'kyiv_dev', 'Software engineering student watching seasonal titles.'),
    (4, 'retro_cam', '2000s aesthetic lover and psychological thriller critic.'),
    (5, 'manga_reader', 'Mostly reading manga, rarely watching TV adaptations.');

INSERT INTO MediaItem (title_id, title_name, type_id, release_date, status_id, score, synopsis) VALUES
    (1, 'Persona 4 the Animation', 1, '2011-10-07', 1, 7.64, 'Yu Narukami moves to the rural town of Inaba, where a mysterious serial murder case begins alongside rumors of the Midnight Channel.'),
    (2, 'Steins;Gate', 1, '2011-04-06', 1, 9.07, 'Eccentric scientist Rintaro Okabe and his friends accidentally invent a microwave that can send text messages into the past.'),
    (3, 'Shingeki no Kyojin', 1, '2013-04-07', 1, 8.55, 'Centuries ago, mankind was slaughtered to near extinction by monstrous humanoid creatures called Titans.'),
    (4, 'Mob Psycho 100', 1, '2016-07-11', 1, 8.49, 'Eighth-grader Shigeo "Mob" Kageyama has tapped into his inner wellspring of psychic prowess at a young age.'),
    (5, 'Chainsaw Man', 1, '2022-10-12', 1, 8.47, 'Denji is robbed of a normal teenage life, left with nothing but his deadbeat father''s overwhelming debt.');

INSERT INTO MediaGenre (title_id, genre_id) VALUES
    (1, 3), (1, 5), (2, 4), (2, 2), (3, 1);

INSERT INTO MediaStudio (title_id, studio_id) VALUES
    (1, 1), (2, 2), (3, 3), (4, 5), (5, 4);

INSERT INTO MediaStaff (title_id, person_id, role_id) VALUES
    (1, 1, 1), (1, 1, 2), (1, 2, 3), (1, 2, 4), (3, 5, 1);

INSERT INTO MediaCharacters (title_id, character_id, character_role) VALUES
    (1, 1, 'Main'),
    (2, 2, 'Main'),
    (3, 3, 'Main'),
    (4, 4, 'Main'),
    (5, 5, 'Main');

INSERT INTO CharacterVoiceCast (title_id, character_id, person_id, language) VALUES
    (1, 1, 3, 'Japanese'),
    (2, 2, 4, 'Japanese'),
    (3, 3, 3, 'Japanese'),
    (4, 4, 3, 'Japanese'),
    (5, 5, 4, 'Japanese');

INSERT INTO UserMediaStats (user_id, title_id, user_score, status_id) VALUES
    (1, 1, 10, 2),
    (1, 2, 9, 2),
    (2, 2, 10, 2),
    (3, 5, 8, 1),
    (4, 3, NULL, 5);

-- ЗАПИТИ ДЛЯ ПЕРЕВІРКИ НОРМАЛІЗОВАНОЇ СХЕМИ

SELECT 
    m.title_name,
    mt.type_name,
    ms.status_name,
    m.score
FROM MediaItem m
JOIN MediaType mt ON m.type_id = mt.type_id
JOIN MediaStatus ms ON m.status_id = ms.status_id;

SELECT 
    u.user_name,
    m.title_name,
    ws.status_name AS watch_status,
    ums.user_score
FROM UserMediaStats ums
JOIN UserData u ON ums.user_id = u.user_id
JOIN MediaItem m ON ums.title_id = m.title_id
JOIN WatchStatus ws ON ums.status_id = ws.status_id;

SELECT 
    m.title_name,
    c.character_name,
    mc.character_role,
    p.full_name AS voice_actor,
    cvc.language
FROM MediaCharacters mc
JOIN MediaItem m ON mc.title_id = m.title_id
JOIN Characters c ON mc.character_id = c.character_id
LEFT JOIN CharacterVoiceCast cvc ON mc.title_id = cvc.title_id AND mc.character_id = cvc.character_id
LEFT JOIN Person p ON cvc.person_id = p.person_id;