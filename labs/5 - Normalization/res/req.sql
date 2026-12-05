---------product----------

create table brand (
    brand_id int generated always as identity primary key,
    name varchar(100) not null unique
);

insert into brand (name)
select distinct brand
from product
where brand is not null;

alter table product
    add column brand_id int references brand(brand_id);

update product p
set brand_id = b.brand_id
from brand b
where p.brand = b.name;

alter table product
    drop column brand;

---------location----------


create table city (
    city_id int generated always as identity primary key,
    name varchar(100) not null unique
);

insert into city (name)
select distinct trim(split_part(address, ',', 1))
from location;

alter table location
    add column city_id int references city(city_id),
    add column street_address varchar(200);

update location l
set 
    city_id = c.city_id,
    street_address = trim(substring(l.address from position(',' in l.address) + 1))
from city c
where trim(split_part(l.address, ',', 1)) = c.name;

alter table location
    alter column city_id set not null,
    alter column street_address set not null,
    drop column address;
