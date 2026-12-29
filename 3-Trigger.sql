create or replace function log_booking_status_change()
returns trigger as $$
begin 
	if old.status is distinct from new.status then
	   insert into booking_audit_log(booking_id, old_status, new_status)
	   values (new.booking_id, old.status, new.status);
    end if;
    
return new;
end;
$$ language plpgsql;

create trigger trg_booking_status_audit
after update on bookings 
for each row execute function log_booking_status_change();






