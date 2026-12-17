DROP TABLE IF EXISTS battle_equipment_losses CASCADE;
DROP TABLE IF EXISTS battle_template_participation CASCADE;
DROP TABLE IF EXISTS battles CASCADE;
DROP TABLE IF EXISTS equipment_types CASCADE;
DROP TABLE IF EXISTS division_templates CASCADE;
DROP TABLE IF EXISTS provinces CASCADE;
DROP TABLE IF EXISTS strategic_regions CASCADE;
DROP TABLE IF EXISTS armies CASCADE;
DROP TABLE IF EXISTS commander_traits CASCADE;
DROP TABLE IF EXISTS traits CASCADE;
DROP TABLE IF EXISTS commanders CASCADE;
DROP TABLE IF EXISTS theaters CASCADE;
DROP TABLE IF EXISTS countries CASCADE;
DROP TABLE IF EXISTS factions CASCADE;

CREATE TABLE factions (
    faction_id SERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE countries (
    country_id  SERIAL PRIMARY KEY,
    country_tag VARCHAR(3) NOT NULL UNIQUE,
    name        VARCHAR(100) NOT NULL UNIQUE,
    ideology    VARCHAR(30) NOT NULL CHECK (ideology IN ('democratic', 'fascism', 'communism', 'non_aligned')),
    faction_id  INTEGER REFERENCES factions(faction_id) ON DELETE SET NULL,
    CONSTRAINT chk_country_tag_upper CHECK (country_tag = UPPER(country_tag) AND LENGTH(country_tag) = 3)
);

CREATE TABLE theaters (
    theater_id     SERIAL PRIMARY KEY,
    country_id     INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE RESTRICT,
    name           VARCHAR(100) NOT NULL,
    priority_level VARCHAR(20) NOT NULL DEFAULT 'medium' CHECK (priority_level IN ('low', 'medium', 'high')),
    CONSTRAINT uq_theater_country_name UNIQUE (country_id, name)
);

CREATE TABLE commanders (
    commander_id SERIAL PRIMARY KEY,
    country_id   INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE RESTRICT,
    full_name    VARCHAR(100) NOT NULL UNIQUE,
    skill_level  INTEGER NOT NULL CHECK (skill_level BETWEEN 1 AND 9)
);

CREATE TABLE traits (
    trait_id SERIAL PRIMARY KEY,
    name     VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE commander_traits (
    commander_id INTEGER NOT NULL REFERENCES commanders(commander_id) ON DELETE CASCADE,
    trait_id     INTEGER NOT NULL REFERENCES traits(trait_id) ON DELETE RESTRICT,
    PRIMARY KEY (commander_id, trait_id)
);

CREATE TABLE armies (
    army_id      SERIAL PRIMARY KEY,
    theater_id   INTEGER NOT NULL REFERENCES theaters(theater_id) ON DELETE RESTRICT,
    commander_id INTEGER REFERENCES commanders(commander_id) ON DELETE SET NULL,
    name         VARCHAR(100) NOT NULL
);

CREATE TABLE strategic_regions (
    region_id SERIAL PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    climate   VARCHAR(30) NOT NULL CHECK (climate IN ('temperate', 'arctic', 'arid', 'tropical'))
);

CREATE TABLE provinces (
    province_id        SERIAL PRIMARY KEY,
    region_id          INTEGER NOT NULL REFERENCES strategic_regions(region_id) ON DELETE RESTRICT,
    name               VARCHAR(100) NOT NULL,
    terrain_type       VARCHAR(30) NOT NULL CHECK (
        terrain_type IN ('plains', 'forest', 'hills', 'mountains', 'urban', 'marsh', 'desert')
    ),
    supply_hub_present BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE division_templates (
    template_id   SERIAL PRIMARY KEY,
    country_id    INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE RESTRICT,
    name          VARCHAR(100) NOT NULL,
    role_category VARCHAR(30) NOT NULL CHECK (
        role_category IN ('infantry', 'armor', 'motorized', 'mountaineer', 'paratrooper')
    ),
    combat_width  INTEGER NOT NULL CHECK (combat_width > 0 AND combat_width <= 60),
    manpower_size INTEGER NOT NULL CHECK (manpower_size > 0),
    CONSTRAINT uq_template_country_name UNIQUE (country_id, name)
);

CREATE TABLE equipment_types (
    equipment_id       SERIAL PRIMARY KEY,
    name               VARCHAR(100) NOT NULL UNIQUE,
    category           VARCHAR(30) NOT NULL CHECK (
        category IN ('infantry', 'artillery', 'armor', 'motorized', 'support', 'air')
    ),
    production_cost_ic NUMERIC(8, 2) NOT NULL CHECK (production_cost_ic > 0),
    reliability        NUMERIC(3, 2) NOT NULL DEFAULT 0.80 CHECK (reliability >= 0.00 AND reliability <= 1.00)
);

CREATE TABLE battles (
    battle_id                SERIAL PRIMARY KEY,
    army_id                  INTEGER NOT NULL REFERENCES armies(army_id) ON DELETE RESTRICT,
    province_id              INTEGER NOT NULL REFERENCES provinces(province_id) ON DELETE RESTRICT,
    enemy_country_id         INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE RESTRICT,
    started_at               TIMESTAMP NOT NULL,
    ended_at                 TIMESTAMP NOT NULL,
    combat_role              VARCHAR(20) NOT NULL CHECK (combat_role IN ('attacker', 'defender')),
    outcome                  VARCHAR(20) NOT NULL CHECK (outcome IN ('victory', 'defeat', 'retreat')),
    friendly_divisions_count INTEGER NOT NULL CHECK (friendly_divisions_count >= 1),
    enemy_divisions_count    INTEGER NOT NULL CHECK (enemy_divisions_count >= 1),
    friendly_manpower_lost   INTEGER NOT NULL DEFAULT 0 CHECK (friendly_manpower_lost >= 0),
    enemy_manpower_lost      INTEGER NOT NULL DEFAULT 0 CHECK (enemy_manpower_lost >= 0),
    air_support_bonus        NUMERIC(4, 2) NOT NULL DEFAULT 0.00 CHECK (air_support_bonus >= 0.00 AND air_support_bonus <= 0.50),
    CONSTRAINT chk_battle_dates CHECK (ended_at >= started_at)
);

CREATE TABLE battle_template_participation (
    battle_id              INTEGER NOT NULL REFERENCES battles(battle_id) ON DELETE CASCADE,
    template_id            INTEGER NOT NULL REFERENCES division_templates(template_id) ON DELETE RESTRICT,
    divisions_engaged      INTEGER NOT NULL CHECK (divisions_engaged >= 1),
    template_manpower_lost INTEGER NOT NULL DEFAULT 0 CHECK (template_manpower_lost >= 0),
    PRIMARY KEY (battle_id, template_id)
);

CREATE TABLE battle_equipment_losses (
    loss_id       SERIAL PRIMARY KEY,
    battle_id     INTEGER NOT NULL REFERENCES battles(battle_id) ON DELETE CASCADE,
    equipment_id  INTEGER NOT NULL REFERENCES equipment_types(equipment_id) ON DELETE RESTRICT,
    side          VARCHAR(20) NOT NULL CHECK (side IN ('friendly', 'enemy')),
    loss_reason   VARCHAR(20) NOT NULL CHECK (loss_reason IN ('combat', 'attrition', 'captured', 'shot_down')),
    quantity_lost INTEGER NOT NULL CHECK (quantity_lost >= 1),
    CONSTRAINT uq_battle_equipment_row UNIQUE (battle_id, equipment_id, side, loss_reason)
);
