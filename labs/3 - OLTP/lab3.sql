-- select
select title, genre from movie;

select title, baseprice from movie
WHERE baseprice > 200;

select title, releaseyear, baseprice from movie
where releaseyear = 2026 AND baseprice > 200;

select title, baseprice from movie
order by baseprice desc;

select title, baseprice from movie
order by baseprice asc limit 2;


-- insert
insert into client (fullname, email, phone)
values ('Тарас Шевченко', 'shevchenko@gmail.com', '+380501234567');
select * from client where fullname = 'Тарас Шевченко';

insert into ticket (orderid, movieid, seatid, showtime)
values (1, 1, 3, '2026-06-15 18:00:00');
select * from ticket where seatid = 3 and showtime = '2026-06-15 18:00:00';


-- update
select * from client where email = 'shevchenko@gmail.com';

update client
set phone = '+380501234568' where email = 'shevchenko@gmail.com';

select * from client where email = 'shevchenko@gmail.com';



select * from seat where seatid = 2;

update seat
set seattype = 'Comfort' where seatid = 2;

select * from seat where seatid = 2;



select * from movie where movieid = 4;

update movie
set genre = 'наукова фантастика', baseprice = 230 where movieid = 4;

select * from movie where movieid = 4;


-- delete
select * from client;

select * from "ORDER" where clientid = 4;
delete from client where clientid = 4;

select * from client;



insert into movie (Title, Genre, ReleaseYear, BasePrice) 
values ('тест 1', 'фентезі', 1994, 67.00), ('тест 2', 'драма', 1994, 52.00);

select * from movie;

delete from movie where releaseyear = 1994;

select * from movie;

-- transactions
begin;
select clientid from client;

delete from ticket where orderid = 3;
delete from payment where orderid = 3;
delete from "ORDER" where orderid = 3;
delete from client where clientid = 3;

select clientid from client;
rollback;

select * from seat where seatid = 1;




begin;
select * from seat where seatid = 1;

update seat
set seattype = 'VIP' where seatid = 1;

select * from seat where seatid = 1;
rollback;

select * from seat where seatid = 1;





