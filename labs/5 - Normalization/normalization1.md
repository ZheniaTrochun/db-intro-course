## Таблиця Tournaments

### Проблеми та аномалії

В таблиці `Tournaments` є поля, які дублюються в залежності від турніру, наприклад покриття турніру є сталим для якогось одного і немає сенсу це зберігати для кожного турніру окремо, змінюючи лише рік проведення цього турніру, бо такі дані залишаються сталими.

### Функціональні залежності

- `tournament_id -> tournament_name, category, surface, country_code, city, start_date, end_date, year` — первинний ключ однозначно визначає всі атрибути запису.
- `(tournament_name, year) -> tournament_id, category, surface, country_code, city, start_date, end_date` — унікальна пара `(tournament_name, year)` однозначно визначає конкретний турнір за рік та решту його полів, `category, surface, country_code, city` не залежать від року проведення турніру

### Перевірка нормальних форм

- **1НФ (виконується):** усі атрибути є атомарними, повторюваних груп або багатозначних полів немає.
- **2НФ (порушується):** в старій версії схеми була єдина таблиця турнірів, де не всі поля залежали від всіх ключів (наприклад місто проведення турніру не залежало від року проведення)
- **3НФ (порушується):**

### Виправлення порушень

- **2НФ** - розбиття таблиці `Tournaments` на `Tournaments` та `TournamentsEditions`, де друга таблиця посилається на основну таблицю з турнірами та враховує рік проведення, так ми позбуваємо часткових - Створюємо таблицю TournamnetsEditions, а також оновлення посилань в інших таблицях, де раніше все посилалось на `tournament_id`

```sql
CREATE TABLE TournamentEditions (
    edition_id UUID PRIMARY KEY,
    tournament_id UUID NOT NULL REFERENCES Tournaments(tournament_id) ON DELETE CASCADE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    year INT NOT NULL,
    CONSTRAINT edition_dates_check CHECK (end_date >= start_date),
    CONSTRAINT tournament_year_check CHECK (year = EXTRACT(YEAR FROM start_date)),
    CONSTRAINT unique_tournament_year UNIQUE (tournament_id, year)
);

INSERT INTO TournamentEditions (edition_id, tournament_id, start_date, end_date, year)
SELECT
    tournament_id,
    tournament_id,
    start_date,
    end_date,
    year
FROM Tournaments;

ALTER TABLE Tournaments
    DROP CONSTRAINT IF EXISTS tournament_dates_check,
    DROP CONSTRAINT IF EXISTS tournament_year_check,
    DROP CONSTRAINT IF EXISTS unique_tournament_name_year,
    DROP COLUMN IF EXISTS start_date,
    DROP COLUMN IF EXISTS end_date,
    DROP COLUMN IF EXISTS year;

ALTER TABLE Tournaments
    ADD CONSTRAINT tournaments_name_unique UNIQUE (tournament_name);

ALTER TABLE PlayerTitles
    ADD COLUMN edition_id UUID;

UPDATE PlayerTitles
SET edition_id = tournament_id;

ALTER TABLE PlayerTitles
    ALTER COLUMN edition_id SET NOT NULL,
    DROP CONSTRAINT IF EXISTS unique_player_title,
    DROP CONSTRAINT IF EXISTS unique_tournament_champion,
    DROP CONSTRAINT IF EXISTS playertitles_tournament_id_fkey;

ALTER TABLE PlayerTitles
    ADD CONSTRAINT playertitles_edition_id_fkey
        FOREIGN KEY (edition_id) REFERENCES TournamentEditions(edition_id) ON DELETE CASCADE,
    ADD CONSTRAINT unique_player_edition_title UNIQUE (player_id, edition_id),
    ADD CONSTRAINT unique_edition_champion UNIQUE (edition_id);

ALTER TABLE PlayerTitles
    DROP COLUMN tournament_id;

ALTER TABLE Matches
    ADD COLUMN edition_id UUID;

UPDATE Matches
SET edition_id = tournament_id;

ALTER TABLE Matches
    ALTER COLUMN edition_id SET NOT NULL,
    DROP CONSTRAINT IF EXISTS matches_tournament_id_fkey;

ALTER TABLE Matches
    ADD CONSTRAINT matches_edition_id_fkey
        FOREIGN KEY (edition_id) REFERENCES TournamentEditions(edition_id) ON DELETE CASCADE;

ALTER TABLE Matches
    DROP COLUMN tournament_id;

ALTER TABLE Courts
    ADD COLUMN edition_id UUID;

UPDATE Courts
SET edition_id = tournament_id
WHERE tournament_id IS NOT NULL;

ALTER TABLE Courts
    DROP CONSTRAINT IF EXISTS courts_tournament_id_fkey;

ALTER TABLE Courts
    ADD CONSTRAINT courts_edition_id_fkey
        FOREIGN KEY (edition_id) REFERENCES TournamentEditions(edition_id) ON DELETE SET NULL;

ALTER TABLE Courts
    DROP COLUMN tournament_id;
```
