-- 1. Car_make
insert into Car_make (make_name) values
('Toyota'),
('Skoda'),
('Hyundai'),
('Volkswagen'),
('Renault');

-- 2. Car_model
insert into Car_model (make_id, model_name) values
(1, 'Corolla'),
(1, 'Camry'),
(2, 'Octavia'),
(3, 'Sonata'),
(4, 'Passat');

-- 3. Car_class
insert into Car_class (car_class_name, base_fare, price_per_km, price_per_minute) values
('Economy', 55.00, 11.50, 2.50),
('Standard', 70.00, 14.00, 3.00),
('Comfort', 90.00, 17.50, 3.80),
('Business', 140.00, 25.00, 5.50),
('Minivan', 120.00, 21.00, 4.50);

-- 4. Location
insert into Location (address) values
('вул. Васильківська, 100, Київ'),
('просп. Миколи Бажана, 14, Київ'),
('пл. Вокзальна, 1, Київ'),
('вул. Хрещатик, 22, Київ'),
('просп. Степана Бандери, 36, Київ');

-- 5. Passenge
insert into Passenger (first_name, last_name, phone_number, email, rating, created_at) values
('Олена', 'Коваленко', '+380671112233', 'olena.kovalenko@example.com', 4.95, '2026-09-01 10:15:00'),
('Андрій', 'Мельник', '+380502223344', 'andrii.melnyk@example.com', 4.88, '2026-09-05 14:20:00'),
('Ірина', 'Шевченко', '+380933334455', 'iryna.shevchenko@example.com', 5.00, '2026-09-10 09:05:00'),
('Максим', 'Бондаренко', '+380664445566', 'maksym.bondarenko@example.com', 4.76, '2026-09-12 18:40:00'),
('Софія', 'Ткаченко', '+380975556677', 'sofiia.tkachenko@example.com', 4.92, '2026-09-15 12:00:00');

-- 6. Driver
insert into Driver (first_name, last_name, phone_number, email, license_number, rating, status, created_at) values
('Віталій', 'Савченко', '+380671234501', 'vitalii.savchenko@example.com', 'BXT123456', 4.94, 'AVAILABLE', '2026-08-15 08:00:00'),
('Дмитро', 'Кравчук', '+380501234502', 'dmytro.kravchuk@example.com', 'BXT234567', 4.89, 'AVAILABLE', '2026-08-18 09:30:00'),
('Сергій', 'Олійник', '+380931234503', 'serhii.oliinyk@example.com', 'BXT345678', 4.97, 'BUSY', '2026-08-20 11:15:00'),
('Тарас', 'Лисенко', '+380661234504', 'taras.lysenko@example.com', 'BXT456789', 4.85, 'AVAILABLE', '2026-08-25 13:45:00'),
('Роман', 'Поліщук', '+380971234505', 'roman.polishchuk@example.com', 'BXT567890', 4.91, 'OFFLINE', '2026-08-28 16:10:00');

-- 7. Car
insert into Car (car_class_id, model_id, license_plate, color) values
(2, 1, 'AA1021KA', 'Білий'),
(3, 2, 'AA2045KB', 'Чорний'),
(2, 3, 'KA3088BC', 'Сірий'),
(3, 4, 'AA4512CE', 'Синій'),
(4, 5, 'KA7790EI', 'Сріблястий');

-- 8. Ride
insert into Ride (
    passenger_id, requested_car_class_id, driver_id, car_id,
    pickup_location_id, dropoff_location_id, status, distance_km, price,
    created_at, accepted_at, started_at, finished_at, cancelled_at
) values
(1, 2, 1, 1, 1, 4, 'COMPLETED', 8.40, 215.00, '2026-11-20 08:30:00', '2026-11-20 08:31:10', '2026-11-20 08:37:00', '2026-11-20 08:58:00', null),
(2, 3, 2, 2, 2, 3, 'COMPLETED', 12.10, 340.00, '2026-11-21 13:10:00', '2026-11-21 13:11:00', '2026-11-21 13:18:00', '2026-11-21 13:45:00', null),
(3, 2, 3, 3, 4, 5, 'COMPLETED', 9.50, 240.00, '2026-11-22 17:45:00', '2026-11-22 17:46:30', '2026-11-22 17:52:00', '2026-11-22 18:19:00', null),
(4, 4, 5, 5, 3, 1, 'COMPLETED', 11.20, 465.00, '2026-11-23 20:00:00', '2026-11-23 20:01:20', '2026-11-23 20:07:00', '2026-11-23 20:32:00', null),
(5, 3, 4, 4, 5, 2, 'CANCELLED', 16.00, 410.00, '2026-11-24 09:15:00', '2026-11-24 09:16:00', null, null, '2026-11-24 09:20:00');

-- 9. Payment
insert into Payment (ride_id, amount, payment_method, status, transaction_reference, transaction_time) values
(1, 215.00, 'CARD', 'COMPLETED', 'TXN-20261120-001', '2026-11-20 08:58:15'),
(2, 340.00, 'CARD', 'COMPLETED', 'TXN-20261121-002', '2026-11-21 13:45:20'),
(3, 240.00, 'CASH', 'COMPLETED', 'TXN-20261122-003', '2026-11-22 18:19:05'),
(4, 465.00, 'CARD', 'COMPLETED', 'TXN-20261123-004', '2026-11-23 20:32:12'),
(5, 0.00, 'CARD', 'FAILED', null, '2026-11-24 09:20:30');

-- 10. Review
insert into Review (ride_id, author_type, rating, review_comment, created_at) values
(1, 'PASSENGER', 5, 'Швидка подача та охайне авто.', '2026-11-20 09:05:00'),
(1, 'DRIVER', 5, 'Ввічливий пасажир, усе супер.', '2026-11-20 09:06:00'),
(2, 'PASSENGER', 5, 'Комфортна поїздка без затримок.', '2026-11-21 13:50:00'),
(3, 'PASSENGER', 4, 'Все добре, трохи стояли в заторі на Подолі.', '2026-11-22 18:25:00'),
(4, 'PASSENGER', 5, 'Чудовий сервіс і приємний водій.', '2026-11-23 20:40:00');