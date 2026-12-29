	create extension if not exists btree_gist;
	alter table bookings
	add constraint no_overlapping_bookings
	exclude using gist(
	   resource_id with =,
	   tstzrange(start_time,end_time) with &&
	)
	where (status != 'cancelled');
	
	
create or replace function create_booking(
    p_user_id int,
    p_resource_id int,
    p_start timestamptz,
    p_end timestamptz
)
returns int as $$
declare
    v_hourly_rate numeric(10, 2);
    v_hours numeric;
    v_total_price numeric(10, 2);
    v_booking_id int;
begin
    select hourly_rate into v_hourly_rate
    from resources
    where resource_id = p_resource_id and is_active = true;

    if v_hourly_rate is null then
        raise exception 'Resource with ID % does not exist or is inactive', p_resource_id;
    end if;

    v_hours := extract(epoch from (p_end - p_start)) / 3600.0;
    v_total_price := round(v_hours * v_hourly_rate, 2);

    insert into bookings (user_id, resource_id, start_time, end_time, total_price)
    values (p_user_id, p_resource_id, p_start, p_end, v_total_price)
    returning booking_id into v_booking_id;

    return v_booking_id;
end;
$$ language plpgsql;
