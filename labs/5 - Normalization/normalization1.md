## Таблиця Tournaments

### Проблеми та аномалії

В таблиці `Tournaments` є поля, які дублюються в залежності від турніру, наприклад покриття турніру є сталим для якогось одного і немає сенсу це зберігати для кожного турніру окремо, змінюючи лише рік проведення цього турніру, бо такі дані залишаються сталими.

### Функціональні залежності

- `tournament_id -> tournament_name, category, surface, country_code, city, start_date, end_date, year` — первинний ключ однозначно визначає всі атрибути запису.
- `(tournament_name, year) -> tournament_id, category, surface, country_code, city, start_date, end_date` — унікальна пара `(tournament_name, year)` однозначно визначає конкретний турнір за рік та решту його полів, `category, surface, country_code, city` не залежать від року проведення турніру

### Перевірка нормальних форм

- **1НФ (виконується):** усі атрибути є атомарними, повторюваних груп або багатозначних полів немає.
- **2НФ (порушується):** в старій версії схеми була єдина таблиця турнірів, де не всі поля залежали від всіх ключів (наприклад місто проведення турніру не залежало від року проведення)
- **3НФ (виконується (після виправлення 2НФ)):** неключові атрибути залежать лише від первинного ключа кожної таблиці, а залежностей між неключовими полями немає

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

## Таблиці Courts та Matches

### Проблеми та аномалії

У поточній схемі таблиця `Courts` містить посилання на конкретний розіграш турніру (`edition_id`), а таблиця `Matches` має одночасно `edition_id` та `court_id`. Через це виникає транзитивна залежність `match_id -> court_id -> edition_id`:

- **Надлишковість:** інформація про розіграш турніру дублюється і в матчі, і в корті
- **Аномалія оновлення:** можна помилково поставити матч одного турніру на корт іншого турніру
- **Аномалія вставки:** щороку для кожного нового розіграшу (`edition_id`) довелося б створювати ті самі фізичні корти заново

### Функціональні залежності

- **Таблиця `Courts` (до виправлення):**
  - `court_id -> court_name, edition_id`
- **Таблиця `Matches` (до виправлення):**
  - `match_id -> edition_id, player1_id, player2_id, winner_id, round, status, match_date, duration_minutes, court_id`
  - транзитивна залежність: `match_id -> court_id -> edition_id`

### Перевірка нормальних форм

- **1НФ (виконується):** усі атрибути таблиць `Courts` та `Matches` атомарні, повторюваних груп немає
- **2НФ (виконується):** обидві таблиці мають прості первинні ключі (`court_id` та `match_id`), часткових залежностей від частини ключа немає
- **3НФ (порушується):** у `Matches` неключовий атрибут `edition_id` транзитивно визначається через інший неключовий атрибут `court_id` (`match_id -> court_id -> edition_id`)

### Виправлення порушень (3НФ)

Припускаємо, що турнір не змінює місце проведення, тому фізичний корт належить турніру (`Tournaments`), а не конкретному розіграшу (`TournamentEditions`):

1. Замінюємо у `Courts` стовпець `edition_id` на `tournament_id` (`REFERENCES Tournaments(tournament_id)`), щоб `court_id` більше не визначав `edition_id`
2. Додаємо тригер `match_court_check` (функцію `check_match_court()`) на `Matches`, який при `INSERT` або `UPDATE` перевіряє, що `court_id` належить тому самому турніру, що й `edition_id` матчу

#### SQL

```sql

ALTER TABLE Courts ADD COLUMN tournament_id UUID;

UPDATE Courts c
SET tournament_id = e.tournament_id
FROM TournamentEditions e
WHERE e.edition_id = c.edition_id;


ALTER TABLE Courts
    ALTER COLUMN tournament_id SET NOT NULL,
    ADD CONSTRAINT courts_tournament_id_fkey
        FOREIGN KEY (tournament_id) REFERENCES Tournaments(tournament_id) ON DELETE CASCADE,
    DROP COLUMN edition_id;


CREATE FUNCTION check_match_court() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.court_id IS NOT NULL AND NOT EXISTS (
        SELECT 1
        FROM Courts c
        JOIN TournamentEditions e ON e.tournament_id = c.tournament_id
        WHERE c.court_id = NEW.court_id AND e.edition_id = NEW.edition_id
    ) THEN
        RAISE EXCEPTION 'Court % does not belong to the tournament of edition %',
            NEW.court_id, NEW.edition_id;
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER match_court_check
    BEFORE INSERT OR UPDATE OF court_id, edition_id ON Matches
    FOR EACH ROW EXECUTE FUNCTION check_match_court();
```

## Функціональні залежності в інших таблицях

### Частина 1

### Users

**PK**: user_id (кандидатські ключі: username, email (бо вони унікальні))

- **user_id** -> username, email, password_hash, created_at
- **username** -> user_id, email, password_hash, created_at
- **email** -> user_id, username, password_hash, created_at

### Players

**PK**: player_id

- **player_id** -> first_name, last_name, country_code, date_of_birth, birth_place, height_cm, plays_hand, back_hand, photo_url, turning_pro_year, career_status

### Coaches

**PK**: coach_id

- **coach_id** -> player_id, first_name, last_name, country_code

### PlayerRankingHistory

**PK**: ranking_id (також є унікальна пара (player_id, ranking_date))

- **ranking_id** -> player_id, rank, points, ranking_date
- **(player_id, ranking_date)** -> ranking_id, rank, points



## Частина 2

### PlayerTitles
**PK**: `title_id` (також унікальні обмеження: `(player_id, edition_id)` та `edition_id`)

- **title_id** -> player_id, edition_id
- **(player_id, edition_id)** -> title_id
- **edition_id** -> title_id, player_id

### MatchSets
**PK**: `set_id` (також унікальна пара `(match_id, set_number)`)

- **set_id** -> match_id, set_number, player1_games, player2_games, player1_tiebreak, player2_tiebreak
- **(match_id, set_number)** -> set_id, player1_games, player2_games, player1_tiebreak, player2_tiebreak

### PlayerMatchStatistics
**PK**: `stat_id` (також унікальна пара `(match_id, player_id)`)

- **stat_id** -> match_id, player_id, aces, double_faults, first_serves_in, first_serve_points_won, first_serves_total, second_serve_points_won, second_serve_points_total, break_points_converted, break_points_saved, break_points_opportunities, break_points_faced, total_points_won
- **(match_id, player_id)** -> stat_id, aces, double_faults, first_serves_in, first_serve_points_won, first_serves_total, second_serve_points_won, second_serve_points_total, break_points_converted, break_points_saved, break_points_opportunities, break_points_faced, total_points_won