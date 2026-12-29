drop table if exists booking_audit_log;
drop table if exists bookings;
drop table if exists resources;
drop table if exists users;

create table users(
   user_id SERIAL primary key,
   full_name VARCHAR(100) not null,
   email VARCHAR(150) unique not null,
   created_at TIMESTAMPTZ default NOW()
);

create table resources(
   resource_id SERIAL primary key, 
   name VARCHAR(100) not null,
   resource_type VARCHAR(150) not null,
   hourly_rate NUMERIC(10,2) not null check(hourly_rate > 0),
   is_active BOOLEAN default TRUE
);

create table bookings(
   booking_id SERIAL primary key,
   user_id INT not null references users(user_id) on delete restrict,
   resource_id int not null references resources(resource_id) on delete restrict,
   start_time TIMESTAMPTZ not null,
   end_time TIMESTAMPTZ not null,
   status VARCHAR(20) not null default 'confirmed'
   check (status in ('pending','cancelled','confirmed')),
   total_price NUMERIC(10,2) not null check (total_price >=0),
   created_at TIMESTAMPTZ default NOW(),
   constraint valid_time_range check (end_time > start_time)
);

create table booking_audit_log(
   log_id SERIAL primary key,
   booking_id INT not null references bookings(booking_id) on delete cascade,
   old_status VARCHAR(20),
   new_status VARCHAR(20) not null, 
   changed_at TIMESTAMPTZ default NOW()
);
