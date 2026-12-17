-- 1. SELECT: вибірка боїв конкретного театру (Ostfront Theater) з фільтром за датою
SELECT
    b.battle_id,
    a.name AS army_name,
    p.name AS province_name,
    p.terrain_type,
    b.started_at,
    b.ended_at,
    b.combat_role,
    b.outcome,
    b.friendly_manpower_lost,
    b.enemy_manpower_lost
FROM battles b
JOIN armies a ON a.army_id = b.army_id
JOIN theaters t ON t.theater_id = a.theater_id
JOIN provinces p ON p.province_id = b.province_id
WHERE t.name = 'Ostfront Theater'
  AND b.started_at >= '1941-07-01'
ORDER BY b.started_at;

-- 2. SELECT: втрати авіації та наземної техніки для бою під Києвом (battle_id = 1)
SELECT
    et.name AS equipment_name,
    et.category,
    bel.side,
    bel.loss_reason,
    bel.quantity_lost
FROM battle_equipment_losses bel
JOIN equipment_types et ON et.equipment_id = bel.equipment_id
WHERE bel.battle_id = 1
ORDER BY bel.side, bel.loss_reason, et.name;

-- 3. SELECT: шаблони дивізій з шириною фронту >= 20
SELECT template_id, country_id, name, role_category, combat_width, manpower_size
FROM division_templates
WHERE combat_width >= 20
ORDER BY combat_width DESC, name;

-- 4. INSERT у транзакції: реєстрація нової битви (Оборона Харкова) разом з участю шаблонів і втратами техніки
BEGIN;

INSERT INTO battles (
    army_id, province_id, enemy_country_id, started_at, ended_at,
    combat_role, outcome, friendly_divisions_count, enemy_divisions_count,
    friendly_manpower_lost, enemy_manpower_lost, air_support_bonus
) VALUES (
    1, 2, 2, '1943-03-04 05:00:00', '1943-03-15 20:00:00',
    'attacker', 'victory', 6, 7, 3400, 9100, 0.22
);

INSERT INTO battle_template_participation (battle_id, template_id, divisions_engaged, template_manpower_lost) VALUES
    (9, 2, 4, 2100),
    (9, 3, 2, 1300);

INSERT INTO battle_equipment_losses (battle_id, equipment_id, side, loss_reason, quantity_lost) VALUES
    (9, 4, 'friendly', 'combat',   31),
    (9, 4, 'enemy',    'combat',   64),
    (9, 1, 'enemy',    'captured', 380);

COMMIT;

SELECT battle_id, army_id, province_id, outcome, friendly_manpower_lost, enemy_manpower_lost
FROM battles
WHERE battle_id = 9;

-- 5. INSERT: додавання нового типу техніки (Heavy Tank I)
INSERT INTO equipment_types (name, category, production_cost_ic, reliability)
VALUES ('Heavy Tank I', 'armor', 25.00, 0.72);

SELECT equipment_id, name, category, production_cost_ic, reliability
FROM equipment_types
WHERE name = 'Heavy Tank I';

-- 6. UPDATE з попередньою перевіркою SELECT: підвищення навички генерала і додавання риси після бою
SELECT army_id, name, commander_name, commander_skill, commander_traits
FROM armies
WHERE army_id = 3;

UPDATE armies
SET commander_skill = 4,
    commander_traits = 'Infantry Officer, Urban Assault Specialist'
WHERE army_id = 3;

SELECT army_id, name, commander_name, commander_skill, commander_traits
FROM armies
WHERE army_id = 3;

-- 7. UPDATE: уточнення втрат техніки після перерахунку журналу (battle_id = 9, Medium Tank II)
SELECT loss_id, battle_id, equipment_id, side, loss_reason, quantity_lost
FROM battle_equipment_losses
WHERE battle_id = 9 AND equipment_id = 4 AND side = 'friendly';

UPDATE battle_equipment_losses
SET quantity_lost = 35
WHERE battle_id = 9 AND equipment_id = 4 AND side = 'friendly' AND loss_reason = 'combat';

SELECT loss_id, battle_id, equipment_id, side, loss_reason, quantity_lost
FROM battle_equipment_losses
WHERE battle_id = 9 AND equipment_id = 4 AND side = 'friendly';

-- 8. DELETE з перевіркою: видалення помилково внесеного рядка трофеїв у battle_id = 9
SELECT loss_id, battle_id, equipment_id, side, loss_reason, quantity_lost
FROM battle_equipment_losses
WHERE battle_id = 9 AND loss_reason = 'captured';

DELETE FROM battle_equipment_losses
WHERE battle_id = 9 AND equipment_id = 1 AND side = 'enemy' AND loss_reason = 'captured';

SELECT loss_id, battle_id, equipment_id, side, loss_reason, quantity_lost
FROM battle_equipment_losses
WHERE battle_id = 9;

-- 9. ROLLBACK демонстрація: перевірка, що помилкове видалення в транзакції можна безпечно відкотити
BEGIN;

DELETE FROM battles
WHERE battle_id = 9;

SELECT COUNT(*) AS battles_during_tx FROM battles;

ROLLBACK;

SELECT COUNT(*) AS battles_after_rollback FROM battles;
