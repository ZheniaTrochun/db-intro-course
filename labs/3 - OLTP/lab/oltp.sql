-- SELECT

select title, genre, publication_year
from books
where book_status = 'available';

select loan_id, reader_id, book_id, loan_status, due_date
from loans
where loan_status in ('issued', 'overdue');


-- INSERT

insert into readers (first_name, last_name, middle_name, phone, email)
values ('Дмитро', 'Савченко', 'Олегович', '+380936667788', 'dmytro.savchenko@example.com');

select reader_id, first_name, last_name, registration_date, reader_status
from readers
where email = 'dmytro.savchenko@example.com';


-- INSERT + UPDATE

insert into loans (reader_id, book_id, due_date)
values ((select reader_id from readers where email = 'dmytro.savchenko@example.com'), 8, current_date + 14);

update books
set book_status = 'unavailable'
where book_id = 8;

select loan_id, reader_id, loan_status, loan_date, due_date
from loans
where book_id = 8;

select book_id, title, book_status
from books
where book_id = 8;


-- UPDATE

update loans
set loan_status = 'returned', return_date = current_date
where loan_id = 4;

update books
set book_status = 'available'
where book_id = 6;

select loan_id, loan_status, return_date
from loans
where loan_id = 4;

select book_id, title, book_status
from books
where book_id = 6;


-- DELETE

select loan_id, reader_id, book_id, return_date
from loans
where loan_status = 'returned' and return_date < '2026-07-01';

delete from loans
where loan_status = 'returned' and return_date < '2026-07-01';

select loan_id, reader_id, book_id, return_date
from loans
where loan_status = 'returned' and return_date < '2026-07-01';
