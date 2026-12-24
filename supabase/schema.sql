-- ============================================================================
--  LENS BY N — database schema
--  Run this once in the Supabase SQL Editor (supabase.com → your project →
--  SQL Editor → New query → paste → Run).
-- ============================================================================

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
--  Media: every photograph and video on the site
-- ---------------------------------------------------------------------------
create table if not exists public.media (
  id            uuid        primary key default gen_random_uuid(),
  kind          text        not null check (kind in ('photo', 'video')),
  title         text        not null default '',
  caption       text        not null default '',
  storage_path  text        not null,          -- path inside the storage bucket
  poster_path   text,                          -- still frame for videos
  post_url      text,                          -- optional TikTok / Instagram link
  sort_order    integer     not null default 0,
  published     boolean     not null default true,
  created_at    timestamptz not null default now()
);

create index if not exists media_public_idx
  on public.media (published, sort_order, created_at desc);

-- ---------------------------------------------------------------------------
--  Settings: the hero before/after pair and other one-off values
-- ---------------------------------------------------------------------------
create table if not exists public.settings (
  key   text  primary key,
  value jsonb not null default '{}'::jsonb
);

-- ---------------------------------------------------------------------------
--  Storage bucket for uploads
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('work', 'work', true)
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
--  Row level security
--  Anyone may read published work. Only a logged-in admin may write.
-- ---------------------------------------------------------------------------
alter table public.media    enable row level security;
alter table public.settings enable row level security;

drop policy if exists "public read published media" on public.media;
create policy "public read published media"
  on public.media for select
  using (published = true);

drop policy if exists "admin write media" on public.media;
create policy "admin write media"
  on public.media for all
  using (auth.role() = 'authenticated')
  with check (auth.role() = 'authenticated');

drop policy if exists "public read settings" on public.settings;
create policy "public read settings"
  on public.settings for select
  using (true);

drop policy if exists "admin write settings" on public.settings;
create policy "admin write settings"
  on public.settings for all
  using (auth.role() = 'authenticated')
  with check (auth.role() = 'authenticated');

-- ---------------------------------------------------------------------------
--  Storage policies
-- ---------------------------------------------------------------------------
drop policy if exists "public read work bucket" on storage.objects;
create policy "public read work bucket"
  on storage.objects for select
  using (bucket_id = 'work');

drop policy if exists "admin upload work bucket" on storage.objects;
create policy "admin upload work bucket"
  on storage.objects for insert
  with check (bucket_id = 'work' and auth.role() = 'authenticated');

drop policy if exists "admin update work bucket" on storage.objects;
create policy "admin update work bucket"
  on storage.objects for update
  using (bucket_id = 'work' and auth.role() = 'authenticated');

drop policy if exists "admin delete work bucket" on storage.objects;
create policy "admin delete work bucket"
  on storage.objects for delete
  using (bucket_id = 'work' and auth.role() = 'authenticated');
