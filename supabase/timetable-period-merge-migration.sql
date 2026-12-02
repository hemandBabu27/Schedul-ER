-- Schedul-ER: support two adjacent periods displayed as one timetable block.
-- Run this once in the Supabase SQL Editor for the Schedul-ER project.
alter table public.class_timetable
  add column if not exists period_span integer not null default 1;

alter table public.class_timetable
  drop constraint if exists class_timetable_period_span_check;

alter table public.class_timetable
  add constraint class_timetable_period_span_check
  check (period_span in (1, 2));

-- A merged block must start no later than period 6 so it never exceeds period 7.
alter table public.class_timetable
  drop constraint if exists class_timetable_merged_start_check;

alter table public.class_timetable
  add constraint class_timetable_merged_start_check
  check (period_span = 1 or period_index between 1 and 6);
