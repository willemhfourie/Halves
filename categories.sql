-- Halves: lets the two of you add and remove categories in the app.
-- Run once: Supabase → SQL Editor → New query → paste this whole file → Run.
-- It only adds a new table. Expenses and payments are not touched.

create table if not exists public.categories (
  id         text primary key check (id ~ '^[a-z0-9-]{1,40}$'),
  label      text not null check (char_length(label) between 1 and 24),
  color      text check (color ~ '^#[0-9a-f]{6}$'),
  removed    boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.categories enable row level security;

drop policy if exists "categories read"   on public.categories;
drop policy if exists "categories insert" on public.categories;
drop policy if exists "categories update" on public.categories;
create policy "categories read"   on public.categories for select to authenticated
  using (exists (select 1 from public.members m where m.user_id = auth.uid()));
create policy "categories insert" on public.categories for insert to authenticated
  with check (exists (select 1 from public.members m where m.user_id = auth.uid()));
create policy "categories update" on public.categories for update to authenticated
  using (exists (select 1 from public.members m where m.user_id = auth.uid()))
  with check (exists (select 1 from public.members m where m.user_id = auth.uid()));

-- Live sync between both phones
do $$ begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'categories') then
    alter publication supabase_realtime add table public.categories;
  end if;
end $$;
