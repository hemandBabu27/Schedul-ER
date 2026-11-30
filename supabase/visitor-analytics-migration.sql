-- Schedul-ER: anonymous all-time unique visitors + live online count.
-- Run this once in Supabase Dashboard -> SQL Editor for the project used by Schedul-ER.
-- A row represents one browser installation (localStorage ID), not a person.
-- No IP addresses, names, emails, or page-view logs are stored.

create table if not exists public.site_visitors (
  visitor_id uuid primary key,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now()
);

-- Browser clients must use the RPC only; direct table access is not exposed.
alter table public.site_visitors enable row level security;
revoke all on table public.site_visitors from public, anon, authenticated;

create or replace function public.track_site_visitor(p_visitor_id uuid)
returns table(total_visitors bigint, online_now bigint)
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
begin
  if p_visitor_id is null then
    raise exception 'A visitor ID is required';
  end if;

  insert into public.site_visitors(visitor_id, first_seen, last_seen)
  values (p_visitor_id, now(), now())
  on conflict (visitor_id)
  do update set last_seen = excluded.last_seen;

  return query
  select
    (select count(*)::bigint from public.site_visitors),
    (select count(*)::bigint
       from public.site_visitors
      where last_seen >= now() - interval '90 seconds');
end;
$function$;

revoke all on function public.track_site_visitor(uuid) from public;
grant usage on schema public to anon, authenticated;
grant execute on function public.track_site_visitor(uuid) to anon, authenticated;

comment on table public.site_visitors is
  'Minimal anonymous browser visitor IDs and timestamps for Schedul-ER public visitor counts.';
comment on function public.track_site_visitor(uuid) is
  'Upserts one anonymous browser heartbeat and returns all-time unique browser count plus browsers seen in the last 90 seconds.';

notify pgrst, 'reload schema';
