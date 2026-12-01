-- Show weekdays when all four ER batches have a free slot in Period 6 or Period 7.
-- A batch may be free in Period 6 OR Period 7; the period may differ by batch.
-- Only the weekday index is returned. No class timetable rows/details are exposed.
-- Run this file in Supabase SQL Editor after class_timetable exists.

create or replace function public.get_common_free_last_hour_days()
returns table (day_index integer)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if lower(coalesce(auth.jwt() ->> 'email', '')) not in (
    'er27@gmail.com',
    'er28@gmail.com',
    'er29@gmail.com',
    'er30@gmail.com'
  ) then
    raise exception 'Administrator access required'
      using errcode = '42501';
  end if;

  return query
    select t.day_index::integer
    from public.class_timetable as t
    where t.class_id in ('23', '24', '25', '26')
      and t.period_index in (6, 7)
      and lower(trim(coalesce(t.subject, ''))) = 'free'
    group by t.day_index
    having count(distinct t.class_id) = 4
    order by t.day_index;
end;
$$;

revoke all on function public.get_common_free_last_hour_days() from public;
grant execute on function public.get_common_free_last_hour_days() to authenticated;
