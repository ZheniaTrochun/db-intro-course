CREATE TABLE reminders (
    id SERIAL PRIMARY KEY,
    homework_id INTEGER NOT NULL REFERENCES homeworks(id),
    remind_at TIMESTAMP(3) NOT NULL,
    sent BOOLEAN NOT NULL DEFAULT false
);
