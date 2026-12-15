-- Diavwan Picnic: admin panel + sponsors.
-- Run this AFTER supabase-setup.sql, once, in Supabase (SQL Editor -> New query).
--
-- BEFORE running (in this order):
--   1. Authentication -> Sign In / Providers -> turn OFF "Allow new users to sign up".
--   2. Authentication -> Users -> Add user -> Create new user. Enter your admin email and a strong
--      password and tick "Auto Confirm User".
-- Every user that exists when this runs becomes an admin, so create only your own user.
-- Nothing in this file needs editing.

-- ---------- admins ----------
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.admins enable row level security;      -- no policies: not readable through the API
revoke all on public.admins from anon, authenticated;

insert into public.admins (user_id)
  select id from auth.users
  on conflict do nothing;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- ---------- registrations: new admin-managed columns ----------
alter table public.registrations
  add column if not exists team text,
  add column if not exists games text[] not null default '{}',
  add column if not exists note text check (note is null or char_length(note) <= 500),
  add column if not exists checked_in boolean not null default false;

-- The public may read name, category, team and games (never notes or check-in)
-- and may add only a name and category.
revoke select, insert on public.registrations from anon;
grant select (id, name, cat, created_at, team, games) on public.registrations to anon;
grant insert (name, cat) on public.registrations to anon;

-- Admin can do everything.
grant select, insert, update, delete on public.registrations to authenticated;
drop policy if exists "admin manages registrations" on public.registrations;
create policy "admin manages registrations"
  on public.registrations for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------- sponsors ----------
create table if not exists public.sponsors (
  id          bigint generated always as identity primary key,
  name        text not null check (char_length(name) between 1 and 80),
  contact     text not null check (char_length(contact) between 3 and 80),
  kind        text not null check (kind in ('money', 'items', 'both')),
  amount      numeric(14, 2) check (amount is null or amount >= 0),
  items       text check (items is null or char_length(items) <= 400),
  message     text check (message is null or char_length(message) <= 500),
  status      text not null default 'pledged' check (status in ('pledged', 'received')),
  created_at  timestamptz not null default now()
);
alter table public.sponsors enable row level security;

-- The public can submit a pledge but can never read any (contacts stay private).
revoke all on public.sponsors from anon;
grant insert (name, contact, kind, amount, items, message) on public.sponsors to anon;
drop policy if exists "anyone can pledge" on public.sponsors;
create policy "anyone can pledge"
  on public.sponsors for insert to anon with check (status = 'pledged');

grant select, insert, update, delete on public.sponsors to authenticated;
drop policy if exists "admin manages sponsors" on public.sponsors;
create policy "admin manages sponsors"
  on public.sponsors for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
