-- Past Dispatch database setup.
-- Run this once in Supabase: Dashboard → SQL Editor → New query → paste → Run.
-- Running it again is safe; it skips what already exists.
--
-- Vocabulary (see CLAUDE.md): a "brief" is one item; a "Dispatch" is the day's set of 10.

-- ─────────────────────────────────────────────────────────────
-- Briefs
-- ─────────────────────────────────────────────────────────────
-- status:
--   draft      written (by you or by Claude), waiting for review
--   approved   reviewed and ready, not yet given a date
--   scheduled  assigned to a Dispatch (publish_date + position 1–10).
--              It is "published" automatically once publish_date arrives.
--   rejected   kept so the same subject is not written again
create table if not exists public.briefs (
  id           uuid primary key default gen_random_uuid(),
  headline     text not null,
  body         text not null,
  tags         text[] not null default '{}',
  source_url   text,
  subject      text,                 -- short topic name used to avoid repeats, e.g. "Battle of Antietam"
  status       text not null default 'draft'
               check (status in ('draft', 'approved', 'scheduled', 'rejected')),
  publish_date date,
  position     smallint check (position between 1 and 10),
  notes        text,                 -- private reviewer notes, never shown in the app
  created_by   text not null default 'manual',   -- 'manual', 'claude', 'original library'
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  -- Scheduled briefs have a date and a slot; all others have neither.
  constraint scheduled_needs_slot check (
    (status = 'scheduled' and publish_date is not null and position is not null) or
    (status <> 'scheduled' and publish_date is null and position is null)),
  -- One brief per slot in a Dispatch (checked at the end of each change, so slots can be swapped).
  constraint briefs_dispatch_slot unique (publish_date, position) deferrable initially deferred
);

-- Never two live briefs on the same subject (rejected ones don't count).
create unique index if not exists briefs_subject_unique
  on public.briefs (lower(subject)) where subject is not null and status <> 'rejected';

create index if not exists briefs_status_date on public.briefs (status, publish_date);

-- Keep updated_at current.
create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists briefs_touch on public.briefs;
create trigger briefs_touch before update on public.briefs
  for each row execute function public.touch_updated_at();

-- Reorders one Dispatch in a single step: ids listed in reading order become positions 1, 2, 3…
create or replace function public.set_dispatch_order(day date, ids uuid[]) returns void
language plpgsql security invoker set search_path = '' as $$
begin
  update public.briefs b
     set position = o.pos
    from unnest(ids) with ordinality as o(id, pos)
   where b.id = o.id and b.status = 'scheduled' and b.publish_date = day;
end $$;

-- ─────────────────────────────────────────────────────────────
-- Who may use the Control Center
-- ─────────────────────────────────────────────────────────────
create table if not exists public.admins (
  email text primary key
);

-- Lets the security rules below check the signed-in person.
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.admins a
    where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

-- ─────────────────────────────────────────────────────────────
-- Security rules (Row Level Security)
-- ─────────────────────────────────────────────────────────────
alter table public.briefs enable row level security;
alter table public.admins enable row level security;   -- no policies: only the dashboard can edit it

grant select on public.briefs to anon, authenticated;
grant insert, update, delete on public.briefs to authenticated;
grant execute on function public.is_admin() to anon, authenticated;
revoke execute on function public.set_dispatch_order(date, uuid[]) from public, anon;
grant execute on function public.set_dispatch_order(date, uuid[]) to authenticated;

-- The app (anyone) can read briefs whose Dispatch has been released.
-- "+ 1" lets readers in time zones ahead of UTC get their morning Dispatch on time.
drop policy if exists "Released briefs are public" on public.briefs;
create policy "Released briefs are public" on public.briefs
  for select to anon, authenticated
  using (status = 'scheduled' and publish_date <= (now() at time zone 'utc')::date + 1);

-- Admins can see and change everything.
drop policy if exists "Admins manage briefs" on public.briefs;
create policy "Admins manage briefs" on public.briefs
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ─────────────────────────────────────────────────────────────
-- YOUR LOGIN: replace the address below with the email you used
-- when you added yourself under Authentication → Users, then run.
-- ─────────────────────────────────────────────────────────────
insert into public.admins (email) values ('YOUR-EMAIL@example.com')
on conflict do nothing;
