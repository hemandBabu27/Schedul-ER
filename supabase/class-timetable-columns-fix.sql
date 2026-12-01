-- Schedul-ER timetable repair.
-- Run this small patch if the timetable table already exists but course details
-- columns are missing. Safe to run more than once.

alter table public.class_timetable
  add column if not exists course_code text,
  add column if not exists faculty_name text,
  add column if not exists faculty_designation text,
  add column if not exists room text,
  add column if not exists legend text;

notify pgrst, 'reload schema';
