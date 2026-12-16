-- агрегатні функції
select count(*) as total_tickets
from ticket;

select sum(amount) as total_payments
from payment;

select
avg(baseprice) as avg_price,
min(baseprice) as min_price,
max(baseprice) as max_price
from movie;

select count(*), sum(baseprice), avg(baseprice) from movie
where releaseyear = 2026;

-- групування
select movieid, count(*) as total_tickets 
from ticket
group by movieid;

select movieid, count(*) as total_tickets
from ticket
where orderid = 2
group by movieid
having count(*) >= 1;

select paymentmethod, count(*), sum(amount)
from payment
group by paymentmethod
having sum(amount) >= 200;


-- joins
select t.ticketid, m.title, m.baseprice
from ticket t
inner join movie m on t.movieid = m.movieid;


select m.title, t.ticketid
from movie m
left join ticket t on m.movieid = t.movieid;

select m.title, t.ticketid
from ticket t
right join movie m on t.movieid = m.movieid;


select m.title, t.ticketid
from movie m
full join ticket t on m.movieid = t.movieid;


select m.title, count(t.ticketid) as total_tickets
from movie m
left join ticket t on m.movieid = t.movieid
group by m.movieid, m.title;


select m.title, count(t.ticketid) as total_tickets
from movie m
left join ticket t on m.movieid = t.movieid
group by m.movieid, m.title
having count(t.ticketid) = 0;


select m.title, h.hallname
from movie m
cross join hall h;


-- підзапити
select title, baseprice
from movie
where baseprice > (select avg(baseprice) from movie);

select title
from movie
where movieid in (select movieid from ticket);

select title, baseprice,
(select avg(baseprice)from movie) as avg_baseprice
from movie;

select m.title,
(select count(*) from ticket t
where t.movieid = m.movieid) as total_tickets
from movie m;

select paymentmethod, sum(amount) as total_payments
from payment
group by paymentmethod
having sum(amount) > (select avg(amount) from payment); 
