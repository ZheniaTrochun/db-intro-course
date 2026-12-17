INSERT INTO rental (customer_id, copy_id, due_at, daily_rate) VALUES (999, 1, now() + interval '2 days', 40);
INSERT INTO customer (first_name, last_name, phone) VALUES ('Тест', 'Тест', '+380000000001');
INSERT INTO film (title, release_year, duration_min, daily_rate) VALUES ('Тест', 2020, 100, -5);
INSERT INTO customer (first_name, phone) VALUES ('Тест', '+380000000099');
INSERT INTO rental (customer_id, copy_id, due_at, daily_rate) VALUES (1, 8, now() + interval '2 days', 35);
INSERT INTO rental (customer_id, copy_id, rented_at, due_at, daily_rate) VALUES (1, 1, '2026-12-17', '2026-12-16', 40);
DELETE FROM film WHERE film_id = 1;
