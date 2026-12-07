create schema if not exists public;

create type book_status as enum ('available', 'unavailable');

create type loan_status as enum ('issued', 'returned', 'overdue');

create type reader_status as enum ('active', 'inactive');

create table authors (
    author_id serial not null,
    first_name varchar(32) not null,
    last_name varchar(32) not null,
    middle_name varchar(32),

    constraint authors_pkey primary key (author_id)
);

create table books (
    book_id serial not null,
    author_id integer not null,
    genre_id integer,
    language_id integer,
    title varchar(256) not null,
    publication_year smallint,
    pages integer not null,
    book_status book_status not null default 'available',

    constraint books_pkey primary key (book_id)
);

create table genres (
    genre_id serial not null,
    name varchar(32) not null,

    constraint genres_pkey primary key (genre_id)
);

create table languages (
    language_id serial not null,
    name varchar(32) not null,

    constraint languages_pkey primary key (language_id)
);

create table loans (
    loan_id serial not null,
    reader_id integer not null,
    book_id integer not null,
    loan_status loan_status not null default 'issued',
    loan_date date not null default current_date,
    due_date date not null,
    return_date date,

    constraint loans_pkey primary key (loan_id)
);

create table readers (
    reader_id serial not null,
    first_name varchar(32) not null,
    last_name varchar(32) not null,
    middle_name varchar(32) not null,
    phone varchar(32) not null,
    email varchar(64) not null,
    registration_date date not null default current_date,
    reader_status reader_status not null default 'active',

    constraint readers_pkey primary key (reader_id)
);

create unique index genres_name_key on genres(name);

create unique index languages_name_key on languages(name);

create unique index readers_phone_key on readers(phone);

create unique index readers_email_key on readers(email);

alter table books add constraint books_author_id_fkey foreign key (author_id) references authors(author_id) on delete no action on update no action;

alter table books add constraint books_genre_id_fkey foreign key (genre_id) references genres(genre_id) on delete no action on update no action;

alter table books add constraint books_language_id_fkey foreign key (language_id) references languages(language_id) on delete no action on update no action;

alter table loans add constraint loans_book_id_fkey foreign key (book_id) references books(book_id) on delete no action on update no action;

alter table loans add constraint loans_reader_id_fkey foreign key (reader_id) references readers(reader_id) on delete no action on update no action;
