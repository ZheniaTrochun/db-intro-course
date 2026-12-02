-- ЛР2, частина 2: Trainer, GroupClass, Booking. Запускати другим.

DROP TABLE IF EXISTS Booking CASCADE;
DROP TABLE IF EXISTS GroupClass CASCADE;
DROP TABLE IF EXISTS Trainer CASCADE;

CREATE TABLE Trainer (
    trainer_id     SERIAL PRIMARY KEY,
    club_id        INTEGER NOT NULL REFERENCES Club(club_id),
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    specialization VARCHAR(50) NOT NULL,
    phone          VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE GroupClass (
    class_id         SERIAL PRIMARY KEY,
    club_id          INTEGER NOT NULL REFERENCES Club(club_id),
    trainer_id       INTEGER NOT NULL REFERENCES Trainer(trainer_id),
    name             VARCHAR(50) NOT NULL,
    start_time       TIMESTAMP NOT NULL,
    duration_minutes SMALLINT NOT NULL CHECK (duration_minutes > 0),
    max_participants SMALLINT NOT NULL CHECK (max_participants > 0)
);