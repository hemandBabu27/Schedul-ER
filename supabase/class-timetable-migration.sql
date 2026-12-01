-- Schedul-ER: five weekdays x seven periods per class.
-- Run this file in Supabase SQL Editor before using the timetable feature.

create table if not exists public.class_timetable (
  class_id text not null check (class_id in ('23','24','25','26')),
  day_index smallint not null check (day_index between 0 and 4),
  period_index smallint not null check (period_index between 1 and 7),
  subject text,
  course_code text,
  faculty_name text,
  faculty_designation text,
  room text,
  legend text,
  updated_at timestamptz not null default now(),
  primary key (class_id, day_index, period_index)
);

-- Add course metadata columns to existing timetable installations too.
alter table public.class_timetable
  add column if not exists course_code text,
  add column if not exists faculty_name text,
  add column if not exists faculty_designation text,
  add column if not exists room text,
  add column if not exists legend text;

alter table public.class_timetable enable row level security;

grant select on public.class_timetable to authenticated;
grant insert, update, delete on public.class_timetable to authenticated;

drop policy if exists "class members can view their timetable" on public.class_timetable;
create policy "class members can view their timetable"
on public.class_timetable for select to authenticated
using (class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email'));

drop policy if exists "class admins can insert timetable" on public.class_timetable;
create policy "class admins can insert timetable"
on public.class_timetable for insert to authenticated
with check (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
);

drop policy if exists "class admins can update timetable" on public.class_timetable;
create policy "class admins can update timetable"
on public.class_timetable for update to authenticated
using (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
)
with check (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
);

drop policy if exists "class admins can delete timetable" on public.class_timetable;
create policy "class admins can delete timetable"
on public.class_timetable for delete to authenticated
using (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
);

-- Store the semester label separately for each class timetable.
create table if not exists public.class_timetable_settings (
  class_id text primary key check (class_id in ('23','24','25','26')),
  semester text check (semester is null or semester ~ '^S[1-8]
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'class_timetable'
  ) then
    alter publication supabase_realtime add table public.class_timetable;
  end if;
end $$;

notify pgrst, 'reload schema';
),
  updated_at timestamptz not null default now()
);

alter table public.class_timetable_settings enable row level security;
grant select on public.class_timetable_settings to authenticated;
grant insert, update on public.class_timetable_settings to authenticated;

drop policy if exists "class members can view timetable settings" on public.class_timetable_settings;
create policy "class members can view timetable settings"
on public.class_timetable_settings for select to authenticated
using (class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email'));

drop policy if exists "class admins can manage timetable settings" on public.class_timetable_settings;
create policy "class admins can manage timetable settings"
on public.class_timetable_settings for all to authenticated
using (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
)
with check (
  class_id = public.schedul_er_class_for_email(auth.jwt() ->> 'email')
  and lower(coalesce(auth.jwt() ->> 'email','')) in
    ('er27@gmail.com','er28@gmail.com','er29@gmail.com','er30@gmail.com')
);

-- Enable live refresh for class members when a timetable is changed.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'class_timetable'
  ) then
    alter publication supabase_realtime add table public.class_timetable;
  end if;
end $$;

notify pgrst, 'reload schema';
