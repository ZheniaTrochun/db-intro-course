-- Агрегація

select count(*) as total_books,
    sum(pages) as total_pages,
    round(avg(pages), 1) as avg_pages,
    min(publication_year) as oldest_year,
    max(publication_year) as newest_year
from books;

select genre, count(*) as books_count, round(avg(pages)) as avg_pages
from books
group by genre
order by books_count desc, genre;

select loan_status, count(*) as loans_count
from loans
group by loan_status
order by loans_count desc;

select language, count(*) as books_count
from books
group by language
having count(*) > 3;


-- JOIN

select b.title, a.first_name, a.last_name
from books b
inner join authors a on a.author_id = b.author_id
order by b.title;

select r.first_name, r.last_name, l.loan_id, l.loan_status
from readers r
left join loans l on l.reader_id = r.reader_id
order by r.reader_id;

select b.title, l.loan_id, l.loan_date
from loans l
right join books b on b.book_id = l.book_id
order by b.book_id;


-- Багатотаблична агрегація

select r.first_name, r.last_name, count(l.loan_id) as loans_count, sum(b.pages) as total_pages
from readers r
inner join loans l on l.reader_id = r.reader_id
inner join books b on b.book_id = l.book_id
group by r.reader_id
order by total_pages desc;


-- Підзапити

select title, pages
from books
where pages > (select avg(pages) from books)
order by pages desc;

select a.first_name, a.last_name,
    (select count(*) from books b where b.author_id = a.author_id) as books_count
from authors a
order by books_count desc, a.last_name;

select genre, round(avg(pages)) as avg_pages
from books
group by genre
having avg(pages) > (select avg(pages) from books);
