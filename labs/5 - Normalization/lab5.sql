
begin;

create table hall (
    hallid serial primary key,
    hallname varchar(50) not null,
    totalseats integer not null check (totalseats > 0)
);

create table seat (
    seatid serial primary key,
    hallid integer not null references hall(hallid),
    rownumber integer not null check (rownumber > 0),
    seatnumber integer not null check (seatnumber > 0),
    seattype varchar(50) not null default 'Standard'
);

create table client (
    clientid serial primary key,
    fullname varchar(100) not null,
    email varchar(100) unique not null,
    phone varchar(20) unique not null
);

create table movie (
    movieid serial primary key,
    title varchar(150) not null,
    releaseyear integer check (releaseyear > 1900),
    baseprice numeric(8,2) not null check (baseprice >= 0)
);

create table genre (
    genreid serial primary key,
    genrename varchar(100) unique not null
);

create table movie_genre (
    movieid integer not null references movie(movieid),
    genreid integer not null references genre(genreid),
    primary key (movieid, genreid)
);

create table screening (
    screeningid serial primary key,
    movieid integer not null references movie(movieid),
    hallid integer not null references hall(hallid),
    showtime timestamp not null,
    unique (hallid, showtime)
);

create table "ORDER" (
    orderid serial primary key,
    clientid integer not null references client(clientid),
    orderdate timestamp not null default current_timestamp
);

create table ticket (
    ticketid serial primary key,
    orderid integer not null references "ORDER"(orderid),
    seatid integer not null references seat(seatid),
    screeningid integer not null references screening(screeningid),
    unique (seatid, screeningid)
);

create table payment (
    paymentid serial primary key,
    orderid integer not null references "ORDER"(orderid),
    amount numeric(10,2) not null check (amount > 0),
    paymentdate timestamp not null default current_timestamp,
    paymentmethod varchar(50) not null
);


-- Тестові дані

insert into hall (hallname, totalseats) values
('Зал 1 (2D)', 100),
('Зал 2 (3D)', 60),
('Зал 3 (VIP)', 30);

insert into seat (hallid, rownumber, seatnumber, seattype) values
(1, 1, 5, 'Standard'),
(1, 1, 6, 'Standard'),
(2, 3, 10, 'Comfort'),
(3, 2, 2, 'VIP');

insert into client (fullname, email, phone) values
('Йосип Бігуді', 'yosip@example.com', '+380691122333'),
('Марія Потужна', 'maria@example.com', '+380672223344'),
('Іван Переможний', 'ivan@example.com', '+380523334455');

insert into movie (title, releaseyear, baseprice) values
('Залаштунки', 2026, 250.00),
('Бійцівський клуб', 1999, 200.00),
('Потяг "Червона рута" ', 2026, 180.00),
('Матриця', 1999, 220.00);

insert into genre (genrename) values
('психологічний хоррор'),
('психологічний трилер'),
('комедія'),
('фантастика');

insert into movie_genre (movieid, genreid) values
(1, 1),
(2, 2),
(3, 3),
(4, 4);

insert into screening (movieid, hallid, showtime) values
(1, 1, '2026-06-10 18:00:00'),
(2, 2, '2026-06-11 20:30:00'),
(3, 3, '2026-06-12 15:00:00'),
(1, 1, '2026-06-12 17:30:00');

insert into "ORDER" (clientid) values
(1),
(2),
(3);

insert into ticket (orderid, seatid, screeningid) values
(1, 1, 1),
(1, 2, 1),
(2, 3, 2),
(3, 4, 3),
(2, 2, 4);

insert into payment (orderid, amount, paymentmethod) values
(1, 500.00, 'Credit Card'),
(2, 180.00, 'Apple Pay'),
(3, 200.00, 'Cash');

commit;


select t.ticketid, t.orderid, sc.movieid, t.seatid, sc.showtime
from ticket t
join screening sc on t.screeningid = sc.screeningid
order by t.ticketid;


select m.movieid, m.title, g.genrename as genre,
       m.releaseyear, m.baseprice
from movie m
join movie_genre mg on m.movieid = mg.movieid
join genre g on mg.genreid = g.genreid
order by m.movieid;


select t.ticketid
from ticket t
join seat s on t.seatid = s.seatid
join screening sc on t.screeningid = sc.screeningid
where s.hallid != sc.hallid;


select table_name
from information_schema.tables
where table_schema = 'public';
