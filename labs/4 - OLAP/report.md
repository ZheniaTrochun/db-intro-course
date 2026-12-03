# Лабораторна робота №4
# EasyRail (OLAP)

## Мета роботи
Написання та аналіз аналітичних SQL-запитів (OLAP) у PostgreSQL для підсумовування показників, багатотабличної агрегації та формування звітів на основі бази даних `EasyRail` із використанням агрегатних функцій (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), `GROUP BY`, `HAVING`, різних типів `JOIN`, підзапитів, CTE та віконних функцій.

SQL-скрипт: [queries.sql](queries.sql)

---

## Влад

### Запит 1. Пошук доступних рейсів та підрахунок зайнятих місць за класами вагонів
Пошук активних запланованих рейсів між станціями «Ковель» та «Київ-Пасажирський» на `2026-11-01` з агрегацією загальної кількості місць за типом вагона та підрахунком фактично зайнятих місць (оплачених `PAID` або з активним утриманням `HELD` при `hold_expires_at > NOW()`) на перетині відповідних сегментів маршруту.  
Використано CTE (`matched_trips`, `route_carriages`, `count_occupied_seats`), підзапит у `FROM`, `INNER JOIN` та `LEFT JOIN` (щоб не втрачати класи вагонів без жодного бронювання), `GROUP BY`, `COUNT(DISTINCT ...)` і `COALESCE`.

```sql
WITH matched_trips AS MATERIALIZED (
    SELECT
        t.trip_id,
        r.route_id,
        r.route_number,
        r.route_name,
        r.train_type,
        r.base_segment_price,
        from_s.station_name AS from_station,
        to_s.station_name AS to_station,
        from_st.stop_order AS from_stop_order,
        to_st.stop_order AS to_stop_order,
        t.departure_time + make_interval(mins => from_st.departure_offset_minutes) AS segment_departure,
        t.departure_time + make_interval(mins => to_st.arrival_offset_minutes) AS segment_arrival
    FROM routes r
    INNER JOIN trips t ON t.route_id = r.route_id
    INNER JOIN stops from_st ON from_st.route_id = r.route_id
    INNER JOIN stations from_s ON from_s.station_id = from_st.station_id
    INNER JOIN stops to_st ON to_st.route_id = r.route_id
    INNER JOIN stations to_s ON to_s.station_id = to_st.station_id
    WHERE r.route_status = 'ACTIVE'
      AND t.trip_status = 'SCHEDULED'
      AND from_s.station_name = 'Ковель'
      AND to_s.station_name = 'Київ-Пасажирський'
      AND from_st.stop_order < to_st.stop_order
      AND (t.departure_time + make_interval(mins => from_st.departure_offset_minutes))::date = '2026-11-01'
),

route_carriages AS (
    SELECT 
        c.route_id,
        c_type.carriage_type_id,
        c_type.carriage_type,
        c_type.carriage_type_price_multiplier,
        COUNT(s_type.seat_id) AS total_seats
    FROM (SELECT DISTINCT route_id FROM matched_trips) r
    INNER JOIN carriages c ON c.route_id = r.route_id
    INNER JOIN carriage_type_list c_type ON c_type.carriage_type_id = c.carriage_type_id
    INNER JOIN seat_templates_list s_type ON s_type.carriage_type_id = c_type.carriage_type_id
    GROUP BY
        c.route_id,
        c_type.carriage_type_id,
        c_type.carriage_type,
        c_type.carriage_type_price_multiplier
),

count_occupied_seats AS (
    SELECT
        COUNT(DISTINCT (ticket.carriage_id, ticket.seat_id)) AS booked_seats_count,
        ctl.carriage_type,
        trip.trip_id
    FROM matched_trips trip
    INNER JOIN ticket_segment ticket ON ticket.trip_id = trip.trip_id
    INNER JOIN carriages c ON c.carriage_id = ticket.carriage_id
    INNER JOIN carriage_type_list ctl ON ctl.carriage_type_id = c.carriage_type_id
    WHERE trip.to_stop_order > ticket.from_stop_order
      AND trip.from_stop_order < ticket.to_stop_order
      AND (ticket.ticket_status = 'PAID' 
           OR (ticket.ticket_status = 'HELD' AND ticket.hold_expires_at > NOW()))
    GROUP BY ctl.carriage_type, trip.trip_id
)

SELECT 
    trip.trip_id,
    trip.route_number,
    trip.route_name,
    trip.train_type,
    trip.base_segment_price,
    trip.from_station,
    trip.to_station,
    trip.segment_departure,
    trip.segment_arrival,
    trip.from_stop_order,
    trip.to_stop_order,
    route.carriage_type_id,
    route.carriage_type,
    route.carriage_type_price_multiplier,
    route.total_seats,
    COALESCE(seat.booked_seats_count, 0) AS booked_seats_count
FROM matched_trips trip
INNER JOIN route_carriages route ON route.route_id = trip.route_id
LEFT JOIN count_occupied_seats seat 
    ON seat.trip_id = trip.trip_id 
    AND seat.carriage_type = route.carriage_type 
ORDER BY trip.segment_departure ASC;
```

![Запит 1 Влад](screenshots/olap_vlad.png)

### Запит 2. Ефективність маршрутів: аналіз виручки та проблемних повернень
Аналіз фінансової ефективності маршрутів із рейсами за останні 90 днів: підрахунок кількості проданих квитків (`PAID`), загальної виручки, середньої, мінімальної та максимальної ціни у гривнях (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`), а також виявлення проблемних маршрутів, де кількість повернень (`RETURNED`) перевищує середнє по мережі.  
Використано CTE (`route_sales`, `high_return_routes`), `FULL JOIN` (щоб зберегти маршрути, де були лише повернення без жодного продажу), підзапит у `HAVING` (порівняння із середнім числом повернень), підзапит у `WHERE` (фільтрація за останні 90 днів), підзапит у `SELECT` (частка маршруту в загальній виручці), `COALESCE`, `NULLIF` та прапорець `is_problematic`.

```sql
WITH route_sales AS (
    SELECT
        t.route_id,
        COUNT(ts.ticket_id) AS tickets_sold,
        SUM(ts.price) AS revenue_kop,
        AVG(ts.price) AS avg_price_kop,
        MIN(ts.price) AS min_price_kop,
        MAX(ts.price) AS max_price_kop
    FROM ticket_segment ts
    INNER JOIN trips t ON t.trip_id = ts.trip_id
    WHERE ts.ticket_status = 'PAID'
    GROUP BY t.route_id
),

high_return_routes AS (
    SELECT
        t.route_id,
        COUNT(ts.ticket_id) AS returned_tickets
    FROM ticket_segment ts
    INNER JOIN trips t ON t.trip_id = ts.trip_id
    WHERE ts.ticket_status = 'RETURNED'
    GROUP BY t.route_id
    HAVING COUNT(ts.ticket_id) > (
        SELECT AVG(route_returns)
        FROM (
            SELECT COUNT(*) AS route_returns
            FROM ticket_segment ts2
            INNER JOIN trips t2 ON t2.trip_id = ts2.trip_id
            WHERE ts2.ticket_status = 'RETURNED'
            GROUP BY t2.route_id
        ) AS avg_calc
    )
)
SELECT
    r.route_number,
    r.route_name,
    r.train_type,
    COALESCE(s.tickets_sold, 0) AS tickets_sold,
    ROUND(COALESCE(s.revenue_kop, 0) / 100.0, 2) AS revenue_uah,
    ROUND(COALESCE(s.avg_price_kop, 0) / 100.0, 2) AS avg_price_uah,
    ROUND(COALESCE(s.min_price_kop, 0) / 100.0, 2) AS min_price_uah,
    ROUND(COALESCE(s.max_price_kop, 0) / 100.0, 2) AS max_price_uah,
    COALESCE(hr.returned_tickets, 0) AS returned_tickets,
    ROUND( 100.0 * COALESCE(hr.returned_tickets, 0)
        / NULLIF(COALESCE(s.tickets_sold, 0) + COALESCE(hr.returned_tickets, 0), 0),
        1) AS return_rate_pct,
    ROUND( 100.0 * COALESCE(s.revenue_kop, 0)
        / NULLIF((SELECT SUM(price) FROM ticket_segment WHERE ticket_status = 'PAID'), 0),
        1) AS revenue_share_pct,
    (hr.route_id IS NOT NULL) AS is_problematic
FROM route_sales s
FULL JOIN high_return_routes hr ON hr.route_id = s.route_id
INNER JOIN routes r ON r.route_id = COALESCE(s.route_id, hr.route_id)
WHERE r.route_id IN (
    SELECT tr.route_id
    FROM trips tr
    WHERE tr.departure_time >= NOW() - INTERVAL '90 days'
)
ORDER BY revenue_uah DESC, returned_tickets DESC;
```

![Запит 2 Влад](screenshots/olap2_vlad.png)

---

## Діма

### Запит 1. Зведена статистика квитків за статусами (агрегація та групування)
Агрегування показників продажів за кожним статусом квитка (`ticket_status`) у таблиці `ticket_segment`: підрахунок кількості квитків (`COUNT`), загальної суми (`SUM`), середньої (`AVG`), мінімальної (`MIN`) та максимальної (`MAX`) вартості з переведенням копійок у гривні та округленням (`ROUND`).  
Групування `GROUP BY ticket_status` дозволяє швидко оцінити фінансовий обсяг оплачених, утриманих, повернутих і прострочених бронювань, а сортування `ORDER BY total_amount_uah DESC` одразу виводить категорії з найбільшим обігом.

```sql
SELECT 
    ticket_status,
    COUNT(ticket_id) AS tickets_count,
    ROUND(SUM(price) / 100.0, 2) AS total_amount_uah,
    ROUND(AVG(price) / 100.0, 2) AS avg_price_uah,
    ROUND(MIN(price) / 100.0, 2) AS min_price_uah,
    ROUND(MAX(price) / 100.0, 2) AS max_price_uah
FROM ticket_segment
GROUP BY ticket_status
ORDER BY total_amount_uah DESC;
```

![Запит 1 Діма](screenshots/olap1_dima.png)

### Запит 2. Фактичний дохід за маршрутами з урахуванням маршрутів без продажів (`LEFT JOIN`)
Підрахунок кількості оплачених квитків (`PAID`) та фактичного виторгу в гривнях у розрізі кожного маршруту (`routes` → `trips` → `ticket_segment`).  
Використання `LEFT JOIN` і винесення фільтра `ts.ticket_status = 'PAID'` безпосередньо в умову `ON` (а не у `WHERE`) гарантує, що маршрути, які ще не мають рейсів або оплачених квитків, не зникнуть зі звіту, а завдяки `COALESCE(..., 0)` їхній дохід коректно відобразиться як `0.00`.

```sql
SELECT 
    r.route_number,
    r.route_name,
    COUNT(ts.ticket_id) AS paid_tickets_count,
    ROUND(COALESCE(SUM(ts.price), 0) / 100.0, 2) AS actual_revenue_uah
FROM routes r
LEFT JOIN trips t ON t.route_id = r.route_id
LEFT JOIN ticket_segment ts 
    ON ts.trip_id = t.trip_id 
    AND ts.ticket_status = 'PAID'
GROUP BY r.route_id, r.route_number, r.route_name
ORDER BY actual_revenue_uah DESC;
```

![Запит 2 Діма](screenshots/olap2_dima.png)

### Запит 3. Порівняння вартості квитка із середньою ціною по маршруту (корельований підзапит у `SELECT`)
Аналіз цінових відхилень кожного квитка відносно середньої вартості квитка на відповідному маршруті: виведення пасажира, сегмента поїздки, ціни квитка та різниці із середнім значенням (`diff_from_route_avg_uah`).  
Для розрахунку середньої ціни конкретного маршруту застосовано корельований підзапит у реченні `SELECT` (`WHERE t_sub.route_id = r.route_id`), що дозволяє порівняти кожен окремий квиток із середнім показником його маршруту без втрати деталізації рядків через `GROUP BY`.

```sql
SELECT 
    ts.ticket_id,
    r.route_number,
    r.route_name,
    ts.passenger_lastname || ' ' || ts.passenger_name AS passenger,
    ts.from_station_name || ' — ' || ts.to_station_name AS segment,
    ROUND(ts.price / 100.0, 2) AS ticket_price_uah,
    ROUND((
        ts.price - (
            SELECT AVG(ts_sub.price)
            FROM ticket_segment ts_sub
            INNER JOIN trips t_sub ON t_sub.trip_id = ts_sub.trip_id
            WHERE t_sub.route_id = r.route_id
        )
    ) / 100.0, 2) AS diff_from_route_avg_uah
FROM ticket_segment ts
INNER JOIN trips t ON t.trip_id = ts.trip_id
INNER JOIN routes r ON r.route_id = t.route_id
ORDER BY r.route_number, ts.price DESC;
```

![Запит 3 Діма](screenshots/olap3_dima.png)

---

## Хашім

### Запит 1. Тарифна сітка маршрутів за класами вагонів та ранжування цін
Формування тарифної сітки за класами вагонів для всіх активних (`ACTIVE`) маршрутів із підрахунком кількості вагонів, ціни одного перегону й повного маршруту (через CTE по `stops`) та ранжуванням тарифів усередині кожного маршруту й глобально по мережі (`DENSE_RANK`).  
Попереднє обчислення кількості перегонів (`MAX(stop_order) - 1`) у CTE `route_segments` запобігає множенню рядків при з’єднанні з таблицею `carriages`, а умова `rs.count_segments > 0` відфільтровує некоректні маршрути з менш ніж двома зупинками.

```sql
WITH route_segments AS (
	SELECT route_id, (MAX(stop_order)-1) as count_segments
	FROM stops
	GROUP BY route_id
),
route_tariffs AS (
	SELECT r.route_id, r.route_number, r.route_name, r.train_type, r.base_segment_price,
			ctl.carriage_type_id, ctl.carriage_type, ctl.carriage_type_price_multiplier,
			rs.count_segments,
			COUNT(c.carriage_id) AS carriage_count,
			(r.base_segment_price * ctl.carriage_type_price_multiplier) / 100 AS segment_price,
			(r.base_segment_price * ctl.carriage_type_price_multiplier * rs.count_segments) / 100 AS full_route_price
	FROM routes r
	INNER JOIN carriages c ON c.route_id=r.route_id
	INNER JOIN carriage_type_list ctl ON ctl.carriage_type_id=c.carriage_type_id
	INNER JOIN route_segments rs ON rs.route_id=r.route_id
	WHERE r.route_status = 'ACTIVE' AND rs.count_segments>0
	GROUP BY r.route_id, r.route_number, r.route_name, r.train_type, r.base_segment_price, 
			ctl.carriage_type_id, ctl.carriage_type, ctl.carriage_type_price_multiplier, 
			rs.count_segments)

SELECT *, 
		DENSE_RANK() OVER(PARTITION BY route_id ORDER BY segment_price ASC) AS route_price_rank,
		DENSE_RANK() OVER(ORDER BY segment_price ASC) AS global_price_rank,
		DENSE_RANK() OVER (ORDER BY full_route_price ASC) AS global_full_route_price_rank
		
FROM route_tariffs rt
ORDER BY global_full_route_price_rank ASC, route_number ASC;
```

![Запит 1 Хашім](screenshots/olap1_hashim.png)

### Запит 2. Аналіз продажів, утримань і повернень по рейсах
Аналіз продажів, утримань і повернень по рейсах із реальним попитом (`GROUP BY ... HAVING COUNT(ts.ticket_id) >= 2`) із підрахунком оплаченого виторгу, вартості повернутих квитків, фактично завершених (`COMPLETED`) відшкодувань із таблиці `refunds` та відсотка повернень (`LEFT JOIN`, `FILTER`, `NULLIF`).  
Застосування `LEFT JOIN` зберігає рейси без повернень, `FILTER (WHERE ...)` дозволяє отримати розбивку за кожним статусом за один прохід, а `COALESCE` і `NULLIF` захищають фінансові метрики від `NULL` та ділення на нуль.

```sql
WITH trip_stats AS (
		SELECT t.trip_id, r.route_number, r.route_name, t.departure_time, t.trip_status,
				COUNT(ts.ticket_id) AS total_tickets,
				COUNT(ts.ticket_id) FILTER (WHERE ts.ticket_status='PAID') AS paid_count,
				COUNT(ts.ticket_id) FILTER(WHERE ts.ticket_status='HELD') AS held_count,
				COUNT(ts.ticket_id) FILTER(WHERE ts.ticket_status='RETURNED') AS returned_count,
				COALESCE(SUM(ts.price) FILTER (WHERE ts.ticket_status='PAID'), 0) AS paid_revenue,
				COALESCE(SUM(ts.price) FILTER (WHERE ts.ticket_status='RETURNED'), 0) AS returned_ticket_value,
				COALESCE(SUM(rf.amount) FILTER (WHERE rf.refund_status = 'COMPLETED'), 0) AS actual_refunded_amount				
		
		FROM trips t
		INNER JOIN routes r ON r.route_id=t.route_id
		LEFT JOIN ticket_segment ts ON ts.trip_id=t.trip_id
		LEFT JOIN refunds rf ON rf.ticket_id=ts.ticket_id
		GROUP BY t.trip_id, r.route_number, r.route_name,
				 t.departure_time, t.trip_status
		HAVING COUNT(ts.ticket_id) >= 2
)

SELECT *, 
		COALESCE(ROUND((returned_count * 100.0)/(
		NULLIF(paid_count+returned_count,0)), 2), 0) AS return_rate_pct
FROM trip_stats 
ORDER BY paid_revenue DESC, departure_time ASC;
```

![Запит 2 Хашім](screenshots/olap2_hashim.png)

### Запит 3. Операційний графік зупинок для запланованих рейсів
Побудова операційного графіка зупинок для запланованих (`SCHEDULED`) рейсів через з’єднання 6 таблиць (`trips`, `routes`, `stops`, `stations`, а також `carriages` і `carriage_type_list` зі згортанням місткості вагонів у CTE `route_capacity`) та обчисленням фактичного часу прибуття й відправлення з урахуванням затримки `delay_minutes` і тривалості стоянки (`MAKE_INTERVAL`).  
Агрегація вагонів і місць у CTE `route_capacity` виконується до приєднання `stops`, щоб сума місць і кількість вагонів не множилися на кількість станцій маршруту.

```sql
WITH route_capacity AS(
	SELECT c.route_id, COUNT(c.carriage_id) AS carriage_count, SUM(ctl.number_of_seats) AS total_seats 
	FROM carriages c
	INNER JOIN carriage_type_list ctl ON c.carriage_type_id=ctl.carriage_type_id
	GROUP BY route_id
)

SELECT t.trip_id, r.route_number, r.route_name, r.train_type, t.trip_status, t.delay_minutes, rc.carriage_count, rc.total_seats,
	   st.stop_order, s.station_name, s.city,
	   t.departure_time + MAKE_INTERVAL(mins => st.arrival_offset_minutes + t.delay_minutes) AS actual_arrival_time,
	   t.departure_time + MAKE_INTERVAL(mins => st.departure_offset_minutes + t.delay_minutes) AS actual_departure_time,
	   st.departure_offset_minutes - st.arrival_offset_minutes AS stop_duration_minutes
FROM trips t
INNER JOIN routes r ON r.route_id=t.route_id
INNER JOIN stops st ON st.route_id=r.route_id
INNER JOIN stations s ON st.station_id=s.station_id
INNER JOIN route_capacity rc ON r.route_id=rc.route_id

WHERE t.trip_status = 'SCHEDULED'
ORDER BY t.departure_time ASC, r.route_number ASC, t.trip_id ASC, st.stop_order ASC;
```

![Запит 3 Хашім](screenshots/olap3_hashim.png)

### Запит 4. Проста та сегментна заповненість рейсів
Розрахунок простої та сегментної (за пасажиро-перегонами) заповненості кожного рейсу окремо для оплачених (`PAID`) та всіх активних (`PAID` або актуальних `HELD` з `hold_expires_at > NOW()`) квитків без множення рядків через незалежні CTE (`route_capacity`, `route_segments`, `trip_tickets`, `trip_occupancy`), із класифікацією рівня завантаження (`CASE`) та рейтингом рейсів (`DENSE_RANK`).  
Сегментний підхід (`to_stop_order - from_stop_order`) враховує, що пасажири часто їдуть не весь маршрут, а лише частину перегонів, тому коректніше відображає реальне завантаження поїзда, а розділення агрегацій у CTE повністю виключає ефект декартового множення.

```sql
WITH route_capacity AS(
	SELECT c.route_id, SUM(ctl.number_of_seats) AS total_seats 
	FROM carriages c
	INNER JOIN carriage_type_list ctl ON c.carriage_type_id=ctl.carriage_type_id
	GROUP BY route_id
),
route_segments AS (
	SELECT route_id, (MAX(stop_order)-1) AS segment_count
	FROM stops
	GROUP BY route_id
	HAVING MAX(stop_order) > 1
),
trip_tickets AS (
	SELECT trip_id, 
		   COUNT(ticket_id) FILTER (WHERE ticket_status='PAID') AS paid_tickets,
		   COUNT(ticket_id) FILTER (WHERE ticket_status = 'HELD' AND hold_expires_at > NOW()) AS held_tickets,
		   COALESCE(SUM(to_stop_order - from_stop_order) FILTER (WHERE ticket_status='PAID'), 0) AS paid_segments,
		   COALESCE(SUM(to_stop_order - from_stop_order) FILTER (WHERE ticket_status = 'PAID' OR (ticket_status = 'HELD' AND hold_expires_at > NOW())), 0) AS active_segments
	FROM ticket_segment
	GROUP BY trip_id
),
trip_occupancy AS (
	SELECT t.trip_id, r.route_number, r.route_name, t.departure_time, t.trip_status, rc.total_seats, rs.segment_count, 
		   (rc.total_seats * rs.segment_count) AS total_seat_segments,
		   COALESCE(tt.paid_tickets, 0) AS paid_tickets, COALESCE(tt.held_tickets, 0) AS held_tickets, 
		   COALESCE(tt.paid_segments, 0) AS paid_segments, COALESCE(tt.active_segments, 0) AS active_segments,
		   ROUND((COALESCE(tt.paid_tickets, 0) * 100.0) / NULLIF(rc.total_seats, 0), 2) AS simple_paid_occupancy_pct,
		   ROUND((COALESCE(tt.paid_segments, 0) * 100.0) / NULLIF(rc.total_seats * rs.segment_count, 0), 2) AS paid_segment_occupancy_pct,
		   ROUND((COALESCE(tt.active_segments, 0) * 100.0) / NULLIF(rc.total_seats * rs.segment_count, 0), 2) AS active_segment_occupancy_pct
	FROM trips t
	INNER JOIN routes r ON r.route_id=t.route_id
	INNER JOIN route_capacity rc ON rc.route_id=r.route_id
	INNER JOIN route_segments rs ON rs.route_id = r.route_id
	LEFT JOIN trip_tickets tt ON tt.trip_id = t.trip_id
)

SELECT *,
	   CASE 
	   		WHEN active_segment_occupancy_pct = 0 THEN 'EMPTY'
			WHEN active_segment_occupancy_pct < 25 THEN 'LOW'
			WHEN active_segment_occupancy_pct <= 75 THEN 'MEDIUM'
			ELSE 'HIGH'
		END AS occupancy_level,
		DENSE_RANK() OVER (ORDER BY active_segment_occupancy_pct DESC, paid_tickets DESC) AS occupancy_rank
FROM trip_occupancy
ORDER BY occupancy_rank ASC, departure_time ASC;
```

![Запит 4 Хашім](screenshots/olap4_hashim.png)