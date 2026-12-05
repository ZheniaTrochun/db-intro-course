-- ЛР5: фінальна схема в 3НФ, частина 2 (Trainer, GroupClass, Booking).
-- Запускати після 03_schema_3nf_part1.sql.

CREATE TABLE Trainer (
    trainer_id     SERIAL PRIMARY KEY,
    club_id        INTEGER NOT NULL REFERENCES Club(club_id),
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    specialization VARCHAR(50) NOT NULL,
    phone          VARCHAR(20) NOT NULL UNIQUE
);

-- club_id прибрано: клуб заняття визначається через тренера
CREATE TABLE GroupClass (
    class_id         SERIAL PRIMARY KEY,
    trainer_id       INTEGER NOT NULL REFERENCES Trainer(trainer_id),
    name             VARCHAR(50) NOT NULL,
    start_time       TIMESTAMP NOT NULL,
    duration_minutes SMALLINT NOT NULL CHECK (duration_minutes > 0),
    max_participants SMALLINT NOT NULL CHECK (max_participants > 0)
);

CREATE TABLE Booking (
    booking_id SERIAL PRIMARY KEY,
    client_id  INTEGER NOT NULL REFERENCES Client(client_id),
    class_id   INTEGER NOT NULL REFERENCES GroupClass(class_id),
    booked_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status     VARCHAR(10) NOT NULL CHECK (status IN ('booked', 'attended', 'cancelled')),
    UNIQUE (client_id, class_id)
);

INSERT INTO Trainer (club_id, first_name, last_name, specialization, phone) VALUES
    (1, 'Анна',  'Мельник',   'yoga',     '+380501234567'),
    (1, 'Олег',  'Кравченко', 'crossfit', '+380671234567'),
    (2, 'Софія', 'Литвин',    'pilates',  '+380931234567');

INSERT INTO GroupClass (trainer_id, name, start_time, duration_minutes, max_participants) VALUES
    (1, 'Йога для початківців', '2026-12-08 09:00', 60, 15),
    (2, 'Кросфіт',              '2026-12-08 18:00', 45, 10),
    (3, 'Пілатес',              '2026-12-09 10:00', 50, 12),
    (1, 'Вечірня йога',         '2026-12-09 19:00', 60, 15);

INSERT INTO Booking (client_id, class_id, status) VALUES
    (1, 1, 'attended'),
    (2, 2, 'booked'),
    (3, 1, 'booked'),
    (3, 3, 'cancelled'),
    (4, 2, 'booked');

-- Перевірка: запити з ЛР4 працюють на новій схемі
SELECT c.name AS club, SUM(p.amount) AS revenue
FROM Club c
JOIN Tariff t     ON t.club_id = c.club_id
JOIN Membership m ON m.tariff_id = t.tariff_id
JOIN Payment p    ON p.membership_id = m.membership_id
GROUP BY c.name
ORDER BY revenue DESC;

SELECT g.name, cl.name AS club, COUNT(b.booking_id) AS bookings
FROM GroupClass g
JOIN Trainer t   ON t.trainer_id = g.trainer_id
JOIN Club cl     ON cl.club_id = t.club_id
LEFT JOIN Booking b ON b.class_id = g.class_id
GROUP BY g.class_id, g.name, cl.name
ORDER BY g.class_id;