-- Diavwan Picnic: run this once in Supabase (SQL Editor -> New query -> paste -> Run).

create table if not exists public.registrations (
  id          bigint generated always as identity primary key,
  name        text not null check (char_length(name) between 1 and 60),
  cat         text not null check (cat in ('GC', 'GGC')),
  created_at  timestamptz not null default now()
);

-- Same name in the same category can only be registered once (case-insensitive).
create unique index if not exists registrations_name_cat_uniq
  on public.registrations (lower(name), cat);

-- Row Level Security: the public site can read the list and add a name.
-- There is deliberately NO update or delete policy, so visitors cannot
-- change or remove anyone's name. Remove entries from the Supabase dashboard.
alter table public.registrations enable row level security;

drop policy if exists "anyone can read registrations" on public.registrations;
create policy "anyone can read registrations"
  on public.registrations for select to anon using (true);

drop policy if exists "anyone can add a registration" on public.registrations;
create policy "anyone can add a registration"
  on public.registrations for insert to anon with check (true);

grant select, insert on public.registrations to anon;
