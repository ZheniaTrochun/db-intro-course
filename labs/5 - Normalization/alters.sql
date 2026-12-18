create table Car_make (
    make_id int generated always as identity primary key,
    make_name varchar(50) unique not null
);
create table Car_model (
    model_id int generated always as identity primary key,
    model_name varchar(50) not null,
    make_id int not null references Car_make(make_id),
    unique(make_id, model_name)
);
insert into Car_make(make_name) select distinct make from Car;
insert into Car_model(make_id, model_name) select distinct m.make_id, c.model from Car c join Car_make m on m.make_name = c.make;
alter table Car add column model_id int references Car_model(model_id);
update Car c set model_id = cm.model_id 
from Car_model cm join Car_make mk on mk.make_id = cm.make_id
where mk.make_name = c.make and cm.model_name = c.model;
alter table Car alter column model_id set not null;
alter table Car drop column make, drop column model;

create table Location (
    location_id int generated always as identity primary key,
    address text unique not null
);
insert into Location(address) select pickup_location from Ride union select dropoff_location from Ride;
alter table Ride add column pickup_location_id int references Location(location_id),
add column dropoff_location_id int references Location(location_id);
update Ride r set pickup_location_id = l.location_id from Location l
where l.address = r.pickup_location;
update Ride r set dropoff_location_id = l.location_id from Location l
where l.address = r.dropoff_location;
alter table Ride alter column pickup_location_id set not null,
alter column dropoff_location_id set not null;
alter table Ride drop column pickup_location, drop column dropoff_location;