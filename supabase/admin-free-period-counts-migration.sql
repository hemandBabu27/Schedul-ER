-- Secure aggregate counts for explicitly marked-free timetable periods.
-- Run this migration in Supabase SQL Editor after the timetable tables exist.
-- Admins can see counts for all four ER calendars; no timetable row details are exposed.

create or replace function public.get_admin_free_period_counts()
returns table (class_id text, free_count integer)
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
    select classes.class_id,
           count(t.period_index)::integer as free_count
    from (values ('23'), ('24'), ('25'), ('26')) as classes(class_id)
    left join public.class_timetable as t
      on t.class_id = classes.class_id
     and lower(trim(coalesce(t.subject, ''))) = 'free'
    group by classes.class_id
    order by classes.class_id;
end;
$$;

revoke all on function public.get_admin_free_period_counts() from public;
grant execute on function public.get_admin_free_period_counts() to authenticated;

