create or replace function reschedule_booking(
   	p_booking_id int,
   	p_new_start timestamptz,
   	p_new_end timestamptz
)
returns int
as $$
declare v_user_id int;
v_resource_id int;
v_new_booking_id int;

begin
select user_id, resource_id into v_user_id, v_resource_id from bookings
where booking_id = p_booking_id and status = 'confirmed';

if v_user_id is null then
raise exception 'Reservation with ID % is not valid or does not exist', p_booking_id;
end if;

update bookings 
set status = 'cancelled'
where booking_id = p_booking_id;

v_new_booking_id := create_booking(v_user_id, v_resource_id, p_new_start, p_new_end);

return v_new_booking_id;
end;
$$ language plpgsql;

-- Seed sample users and resources
insert into users (full_name, email) values
('Alex Iorga', 'alex@example.com'),
('Maria Popescu', 'maria@example.com');

insert into resources (name, resource_type, hourly_rate) values
('Tennis Court 1', 'Tennis', 120.00),
('Football Pitch A', 'Football', 200.00);
select create_booking(1, 1, '2026-12-31 10:00:00+02', '2026-12-31 11:30:00+02');

insert into bookings ( user_id, resource_id, start_time, end_time, total_price)
select 2,1,
'2027-01-01 08:00:00+02'::timestamptz + (gs * interval '2 hours'),
'2027-01-01 09:00:00+02'::timestamptz + (gs * interval '2 hours'),
120.00
from generate_series(1,10000) as gs;

create index idx_bookings_user_start
on bookings(user_id, start_time desc);

analyze bookings;

explain analyze 
select booking_id, resource_id, start_time, total_price, status
from bookings
where user_id = 1 
order by start_time desc;