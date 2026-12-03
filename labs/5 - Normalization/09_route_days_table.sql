CREATE TYPE day_of_week AS ENUM (
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY', 
    'SUNDAY'
);

CREATE TABLE IF NOT EXISTS route_days (
    route_id UUID NOT NULL,
    day_of_week day_of_week NOT NULL,

    PRIMARY KEY (route_id, day_of_week),
    FOREIGN KEY (route_id) REFERENCES routes (route_id) ON DELETE CASCADE
);

ALTER TABLE routes DROP COLUMN IF EXISTS schedule_rule;
DROP TYPE IF EXISTS schedule_rule;
