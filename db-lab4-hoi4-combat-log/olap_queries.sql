-- ============================================================================
-- БЛОК 1. АГРЕГАТНІ ФУНКЦІЇ (COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING)
-- ============================================================================

-- Q1. Загальна статистика боїв та людських втрат у журналі (базова агрегація)
SELECT
    COUNT(*) AS total_battles,
    SUM(friendly_manpower_lost) AS total_friendly_mp_lost,
    SUM(enemy_manpower_lost) AS total_enemy_mp_lost,
    ROUND(AVG(friendly_manpower_lost), 1) AS avg_friendly_mp_lost,
    MIN(friendly_manpower_lost) AS min_friendly_mp_lost,
    MAX(friendly_manpower_lost) AS max_friendly_mp_lost
FROM battles;

-- Q2. Розподіл боїв і втрат за результатом бою (GROUP BY)
SELECT
    outcome,
    COUNT(*) AS battles_count,
    SUM(friendly_manpower_lost) AS friendly_mp_lost,
    SUM(enemy_manpower_lost) AS enemy_mp_lost,
    ROUND(AVG(air_support_bonus), 2) AS avg_cas_bonus
FROM battles
GROUP BY outcome
ORDER BY battles_count DESC;

-- Q3. Вкладка Equipment: зведені втрати техніки за категорією та причиною (GROUP BY + HAVING)
SELECT
    et.category,
    bel.side,
    bel.loss_reason,
    SUM(bel.quantity_lost) AS total_units,
    ROUND(SUM(bel.quantity_lost * et.production_cost_ic), 2) AS total_ic_cost
FROM battle_equipment_losses bel
INNER JOIN equipment_types et ON et.equipment_id = bel.equipment_id
GROUP BY et.category, bel.side, bel.loss_reason
HAVING SUM(bel.quantity_lost * et.production_cost_ic) >= 100
ORDER BY total_ic_cost DESC;

-- Q4. Бої за типами місцевості з фільтром груп із високими втратами (GROUP BY + HAVING)
SELECT
    p.terrain_type,
    COUNT(b.battle_id) AS battles_count,
    SUM(b.friendly_manpower_lost + b.enemy_manpower_lost) AS total_casualties,
    ROUND(AVG(EXTRACT(EPOCH FROM (b.ended_at - b.started_at)) / 3600.0), 1) AS avg_duration_hours
FROM battles b
INNER JOIN provinces p ON p.province_id = b.province_id
GROUP BY p.terrain_type
HAVING SUM(b.friendly_manpower_lost + b.enemy_manpower_lost) > 5000
ORDER BY total_casualties DESC;

-- Q5. Вкладка Templates: багатотаблична агрегація ефективності шаблонів дивізій
SELECT
    c.country_tag,
    dt.name AS template_name,
    dt.role_category,
    COUNT(btp.battle_id) AS battles_fought,
    SUM(CASE WHEN b.outcome = 'victory' THEN 1 ELSE 0 END) AS victories,
    SUM(btp.divisions_engaged) AS total_divisions_committed,
    SUM(btp.template_manpower_lost) AS total_template_mp_lost,
    ROUND(SUM(btp.template_manpower_lost)::NUMERIC / SUM(btp.divisions_engaged), 1) AS mp_lost_per_division
FROM division_templates dt
INNER JOIN countries c ON c.country_id = dt.country_id
INNER JOIN battle_template_participation btp ON btp.template_id = dt.template_id
INNER JOIN battles b ON b.battle_id = btp.battle_id
GROUP BY c.country_tag, dt.template_id, dt.name, dt.role_category
ORDER BY total_template_mp_lost DESC;

-- ============================================================================
-- БЛОК 2. РІЗНІ ТИПИ JOIN (INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL OUTER JOIN)
-- ============================================================================

-- Q6. INNER JOIN (4 таблиці): хронологія боїв по театрах, арміях і країнах-супротивниках
SELECT
    t.name AS theater_name,
    a.name AS army_name,
    a.commander_name,
    ec.country_tag AS enemy_tag,
    p.name AS province_name,
    b.outcome,
    b.friendly_manpower_lost
FROM battles b
INNER JOIN armies a ON a.army_id = b.army_id
INNER JOIN theaters t ON t.theater_id = a.theater_id
INNER JOIN provinces p ON p.province_id = b.province_id
INNER JOIN countries ec ON ec.country_id = b.enemy_country_id
ORDER BY b.started_at;

-- Q7. LEFT JOIN: усі битви, включно з тими, де не було втрат техніки (напр. battle_id = 8)
SELECT
    b.battle_id,
    p.name AS province_name,
    b.outcome,
    COUNT(bel.loss_id) AS loss_rows,
    COALESCE(SUM(bel.quantity_lost), 0) AS total_equipment_units
FROM battles b
INNER JOIN provinces p ON p.province_id = b.province_id
LEFT JOIN battle_equipment_losses bel ON bel.battle_id = b.battle_id
GROUP BY b.battle_id, p.name, b.outcome
ORDER BY total_equipment_units ASC, b.battle_id;

-- Q8. RIGHT JOIN: пошук типів техніки з каталогу, які ще жодного разу не втрачалися в боях
SELECT
    et.equipment_id,
    et.name AS equipment_name,
    et.category,
    et.production_cost_ic,
    COALESCE(SUM(bel.quantity_lost), 0) AS total_lost
FROM battle_equipment_losses bel
RIGHT JOIN equipment_types et ON et.equipment_id = bel.equipment_id
GROUP BY et.equipment_id, et.name, et.category, et.production_cost_ic
ORDER BY total_lost ASC, et.equipment_id;

-- Q9. FULL OUTER JOIN: зіставлення всіх країн і військових театрів (виявляє країни без власних театрів)
SELECT
    c.country_tag,
    c.name AS country_name,
    t.name AS theater_name,
    t.priority_level
FROM countries c
FULL OUTER JOIN theaters t ON t.country_id = c.country_id
ORDER BY c.country_id, t.theater_id;

-- ============================================================================
-- БЛОК 3. ПІДЗАПИТИ (У SELECT, WHERE ТА HAVING)
-- ============================================================================

-- Q10. Підзапит у WHERE: битви, де наші людські втрати перевищили середній показник по журналу
SELECT
    b.battle_id,
    p.name AS province_name,
    b.outcome,
    b.friendly_manpower_lost
FROM battles b
INNER JOIN provinces p ON p.province_id = b.province_id
WHERE b.friendly_manpower_lost > (
    SELECT AVG(friendly_manpower_lost) FROM battles
)
ORDER BY b.friendly_manpower_lost DESC;

-- Q11. Підзапит у SELECT: частка людських втрат кожної армії від загальних втрат у журналі (%)
SELECT
    a.name AS army_name,
    a.commander_name,
    SUM(b.friendly_manpower_lost) AS army_mp_lost,
    ROUND(
        100.0 * SUM(b.friendly_manpower_lost) / (SELECT SUM(friendly_manpower_lost) FROM battles),
        2
    ) AS pct_of_all_losses
FROM armies a
INNER JOIN battles b ON b.army_id = a.army_id
GROUP BY a.army_id, a.name, a.commander_name
ORDER BY pct_of_all_losses DESC;

-- Q12. Підзапит у HAVING: провінції, де сумарні втрати техніки в IC перевищують середню вартість втрат за одну битву
SELECT
    p.name AS province_name,
    p.terrain_type,
    ROUND(SUM(bel.quantity_lost * et.production_cost_ic), 2) AS province_ic_lost
FROM provinces p
INNER JOIN battles b ON b.province_id = p.province_id
INNER JOIN battle_equipment_losses bel ON bel.battle_id = b.battle_id
INNER JOIN equipment_types et ON et.equipment_id = bel.equipment_id
GROUP BY p.province_id, p.name, p.terrain_type
HAVING SUM(bel.quantity_lost * et.production_cost_ic) > (
    SELECT AVG(battle_ic)
    FROM (
        SELECT bel2.battle_id, SUM(bel2.quantity_lost * et2.production_cost_ic) AS battle_ic
        FROM battle_equipment_losses bel2
        INNER JOIN equipment_types et2 ON et2.equipment_id = bel2.equipment_id
        GROUP BY bel2.battle_id
    ) sub
)
ORDER BY province_ic_lost DESC;
