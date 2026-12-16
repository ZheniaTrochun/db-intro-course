INSERT INTO countries (country_tag, name, ideology, faction_name) VALUES
    ('GER', 'German Reich',   'fascism',     'Axis'),
    ('SOV', 'Soviet Union',   'communism',   'Comintern'),
    ('POL', 'Poland',         'non_aligned', 'Allies'),
    ('FRA', 'France',         'democratic',  'Allies'),
    ('ENG', 'United Kingdom', 'democratic',  'Allies'),
    ('ITA', 'Italy',          'fascism',     'Axis');

INSERT INTO theaters (country_id, name, priority_level) VALUES
    (1, 'Ostfront Theater',     'high'),
    (1, 'Afrika Korps Theater', 'medium'),
    (1, 'Western Theater',      'low'),
    (2, 'Southwestern Front',   'high'),
    (5, 'Eighth Army Theater',  'medium');

INSERT INTO armies (theater_id, name, commander_name, commander_skill, commander_traits) VALUES
    (1, '1. Panzerarmee',       'Erich von Manstein',    5, 'Panzer Leader, Trickster, Brilliant Strategist'),
    (1, '2. Panzerarmee',       'Heinz Guderian',        5, 'Panzer Leader, Armor Officer'),
    (1, '6. Armee',             'Friedrich Paulus',      3, 'Infantry Officer'),
    (2, 'Deutsches Afrikakorps','Erwin Rommel',          5, 'Desert Fox, Panzer Leader, Trickster'),
    (4, '1st Ukrainian Front',  'Georgy Zhukov',         5, 'Winter Specialist, Armor Officer, Media Personality'),
    (5, 'British Eighth Army',  'Bernard Montgomery',    4, 'Desert Fox, Inflexible Strategist');

INSERT INTO provinces (name, terrain_type, strategic_region, region_climate, supply_hub_present) VALUES
    ('Kyiv',        'urban',  'Ukraine',       'temperate', TRUE),
    ('Kharkiv',     'urban',  'Ukraine',       'temperate', TRUE),
    ('Kursk',       'plains', 'Western Russia','temperate', TRUE),
    ('Smolensk',    'forest', 'Western Russia','temperate', TRUE),
    ('Pripyat',     'marsh',  'Belarus',       'temperate', FALSE),
    ('El Alamein',  'desert', 'Egypt',         'arid',      FALSE),
    ('Tobruk',      'desert', 'Libya',         'arid',      TRUE);

INSERT INTO division_templates (country_id, name, role_category, combat_width, manpower_size) VALUES
    (1, 'Infanterie-Division 9/1',  'infantry',  21, 10200),
    (1, 'Panzer-Division Medium',   'armor',     30, 11400),
    (1, 'Motorisierte Division',    'motorized', 20,  9600),
    (2, 'Strelkovaya Diviziya',     'infantry',  18,  9500),
    (2, 'Tankoviy Korpus',          'armor',     30, 10800),
    (5, 'Desert Infantry Division', 'infantry',  20,  9800);

INSERT INTO equipment_types (name, category, production_cost_ic, reliability) VALUES
    ('Infantry Equipment II', 'infantry',  0.58, 0.90),
    ('Artillery II',          'artillery', 4.00, 0.80),
    ('Support Equipment',     'support',   4.00, 0.85),
    ('Medium Tank II',        'armor',    13.50, 0.78),
    ('Motorized Truck',       'motorized', 2.50, 0.82),
    ('Anti-Tank Gun I',       'artillery', 4.00, 0.80),
    ('Fighter II',            'air',      26.00, 0.80),
    ('Close Air Support I',   'air',      22.00, 0.80);

INSERT INTO battles (
    army_id, province_id, enemy_country_id, started_at, ended_at,
    combat_role, outcome, friendly_divisions_count, enemy_divisions_count,
    friendly_manpower_lost, enemy_manpower_lost, air_support_bonus
) VALUES
    (1, 1, 2, '1941-09-12 06:00:00', '1941-09-18 19:00:00', 'attacker', 'victory', 6, 5, 4200, 11800, 0.25),
    (2, 4, 2, '1941-07-16 04:00:00', '1941-07-24 22:00:00', 'attacker', 'victory', 5, 6, 5100,  9400, 0.20),
    (3, 5, 2, '1941-08-03 08:00:00', '1941-08-09 15:00:00', 'attacker', 'defeat',  4, 4, 3850,  2100, 0.05),
    (1, 3, 2, '1943-07-05 05:00:00', '1943-07-15 21:00:00', 'attacker', 'defeat',  8, 9, 9600, 12400, 0.15),
    (4, 7, 5, '1942-06-18 07:00:00', '1942-06-21 18:00:00', 'attacker', 'victory', 4, 3, 1450,  4900, 0.10),
    (4, 6, 5, '1942-10-23 21:00:00', '1942-11-04 14:00:00', 'defender', 'retreat', 5, 8, 6300,  4100, 0.00),
    (5, 2, 1, '1943-08-14 06:00:00', '1943-08-23 16:00:00', 'attacker', 'victory', 9, 6, 7800,  8900, 0.18),
    -- швидкий бек ворога без втрат техніки (для перевірки опціональності battle_equipment_losses)
    (6, 6, 6, '1942-11-05 08:00:00', '1942-11-05 13:00:00', 'attacker', 'victory', 3, 1,  120,   340, 0.12);

INSERT INTO battle_template_participation (battle_id, template_id, divisions_engaged, template_manpower_lost) VALUES
    (1, 1, 4, 2900),
    (1, 2, 2, 1300),
    (2, 2, 3, 3100),
    (2, 3, 2, 2000),
    (3, 1, 4, 3850),
    (4, 1, 3, 3400),
    (4, 2, 5, 6200),
    (5, 2, 2,  800),
    (5, 3, 2,  650),
    (6, 1, 3, 3900),
    (6, 2, 2, 2400),
    (7, 4, 6, 5100),
    (7, 5, 3, 2700),
    (8, 6, 3,  120);

INSERT INTO battle_equipment_losses (battle_id, equipment_id, side, loss_reason, quantity_lost) VALUES
    (1, 1, 'friendly', 'combat',    420),
    (1, 4, 'friendly', 'combat',     28),
    (1, 4, 'friendly', 'attrition',   9),
    (1, 1, 'enemy',    'combat',   1150),
    (1, 2, 'enemy',    'captured',   34),
    (1, 8, 'friendly', 'shot_down',  14),
    (2, 4, 'friendly', 'combat',     41),
    (2, 5, 'friendly', 'attrition',  22),
    (2, 7, 'enemy',    'shot_down',  19),
    (3, 1, 'friendly', 'combat',    390),
    (3, 5, 'friendly', 'attrition',  35),
    (4, 4, 'friendly', 'combat',    112),
    (4, 4, 'enemy',    'combat',    148),
    (4, 8, 'friendly', 'shot_down',  27),
    (4, 7, 'enemy',    'shot_down',  31),
    (5, 5, 'friendly', 'attrition',  18),
    (5, 1, 'enemy',    'captured',  520),
    (6, 4, 'friendly', 'combat',     54),
    (6, 4, 'friendly', 'attrition',  29),
    (6, 2, 'friendly', 'combat',     38),
    (7, 1, 'friendly', 'combat',    780),
    (7, 4, 'friendly', 'combat',     63),
    (7, 4, 'enemy',    'combat',     71),
    (7, 3, 'enemy',    'captured',   45);
