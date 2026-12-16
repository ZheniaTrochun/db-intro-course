SELECT 'countries' AS table_name, COUNT(*) AS row_count FROM countries
UNION ALL SELECT 'theaters', COUNT(*) FROM theaters
UNION ALL SELECT 'armies', COUNT(*) FROM armies
UNION ALL SELECT 'provinces', COUNT(*) FROM provinces
UNION ALL SELECT 'division_templates', COUNT(*) FROM division_templates
UNION ALL SELECT 'equipment_types', COUNT(*) FROM equipment_types
UNION ALL SELECT 'battles', COUNT(*) FROM battles
UNION ALL SELECT 'battle_template_participation', COUNT(*) FROM battle_template_participation
UNION ALL SELECT 'battle_equipment_losses', COUNT(*) FROM battle_equipment_losses;

SELECT * FROM countries ORDER BY country_id;
SELECT * FROM theaters ORDER BY theater_id;
SELECT * FROM armies ORDER BY army_id;
SELECT * FROM provinces ORDER BY province_id;
SELECT * FROM division_templates ORDER BY template_id;
SELECT * FROM equipment_types ORDER BY equipment_id;
SELECT * FROM battles ORDER BY battle_id;
SELECT * FROM battle_template_participation ORDER BY battle_id, template_id;
SELECT * FROM battle_equipment_losses ORDER BY loss_id;
