create table reviews (
    review_id serial not null,
    reader_id integer not null,
    book_id integer not null,
    rating smallint not null,
    comment text,
    created_at date not null default current_timestamp,

    constraint reviews_pkey primary key (review_id)
);

alter table reviews add constraint reviews_reader_id_fkey foreign key (reader_id) references readers(reader_id) on delete restrict on update cascade;

alter table reviews add constraint reviews_book_id_fkey foreign key (book_id) references books(book_id) on delete restrict on update cascade;
