INSERT INTO hall_type (type_name, description) VALUES
    ('2D',  'Стандартний цифровий формат показу'),
    ('3D',  'Формат об''ємного зображення'),
    ('VIP', 'Збільшена відстань між рядами та підвищений комфорт');

INSERT INTO hall (hall_type_id, hallnumber, totalseats) VALUES
    (1, 'Зал 1 (2D)',  100),
    (2, 'Зал 2 (3D)',   60),
    (3, 'Зал 3 (VIP)',  30);

INSERT INTO seat (hallid, rownumber, seatnumber, seattype) VALUES
    (1, 1, 5,  'Standard'),
    (1, 1, 6,  'Standard'),
    (2, 3, 10, 'Comfort'),
    (3, 2, 2,  'VIP');

INSERT INTO client (last_name, first_name, middle_name, email, phone) VALUES
    ('Бігуді',     'Йосип',  NULL, 'yosip@example.com', '+380691122333'),
    ('Потужна',    'Марія',  NULL, 'maria@example.com', '+380672223344'),
    ('Переможний', 'Іван',   NULL, 'ivan@example.com',  '+380523334455');

INSERT INTO movie (title, genre, releaseyear, baseprice) VALUES
    ('Залаштунки',           'психологічний хоррор',  2026, 250.00),
    ('Бійцівський клуб',     'психологічний трилер',  1999, 200.00),
    ('Потяг "Червона рута"', 'комедія',               2026, 180.00);

INSERT INTO "ORDER" (clientid) VALUES
    (1),
    (2),
    (3);

INSERT INTO ticket (orderid, movieid, seatid, showtime) VALUES
    (1, 1, 1, '2026-06-10 18:00:00'),
    (1, 1, 2, '2026-06-10 18:00:00'),
    (2, 2, 3, '2026-06-11 20:30:00'),
    (3, 3, 4, '2026-06-12 15:00:00');

INSERT INTO payment (orderid, amount, paymentmethod) VALUES
    (1, 500.00, 'Credit Card'),
    (2, 180.00, 'Apple Pay'),
    (3, 200.00, 'Cash');