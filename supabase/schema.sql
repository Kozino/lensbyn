-- ============================================================================
--  LENS BY N — database schema
--  Run this in the Supabase SQL Editor (supabase.com → your project →
--  SQL Editor → New query → paste → Run).
--
--  Safe to run again: it never deletes photos, videos, text or messages.
--  Create Nonyelum's login FIRST (Authentication → Users), then run this.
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
--  Admins: the only logins that may change the site or read messages.
--  Being signed in is not enough, because Supabase allows public sign-ups
--  unless they are switched off.
-- ---------------------------------------------------------------------------
create table if not exists public.admins (
  user_id    uuid        primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

-- First run only: the logins that already exist become admins.
insert into public.admins (user_id)
select id from auth.users
where not exists (select 1 from public.admins);

-- To add another login later, run this with the right address:
--   insert into public.admins (user_id)
--   select id from auth.users where email = 'her@email.com'
--   on conflict do nothing;

create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

-- ---------------------------------------------------------------------------
--  Messages: everything sent through the contact form
-- ---------------------------------------------------------------------------
create table if not exists public.messages (
  id             uuid        primary key default gen_random_uuid(),
  name           text        not null check (char_length(name)  between 1 and 120),
  phone          text        not null default '' check (char_length(phone) <= 40),
  email          text        not null default '' check (char_length(email) <= 200),
  need           text        not null default '' check (char_length(need)  <= 120),
  preferred_date date,
  body           text        not null check (char_length(body) between 1 and 4000),
  is_read        boolean     not null default false,
  archived       boolean     not null default false,
  created_at     timestamptz not null default now()
);

create index if not exists messages_inbox_idx
  on public.messages (archived, created_at desc);

-- Stops a bot from filling the inbox: at most 20 messages in 10 minutes.
create or replace function public.messages_limit()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if (select count(*) from public.messages
      where created_at > now() - interval '10 minutes') >= 20 then
    raise exception 'Too many messages right now, please try again shortly';
  end if;
  return new;
end;
$$;

drop trigger if exists messages_limit on public.messages;
create trigger messages_limit before insert on public.messages
  for each row execute function public.messages_limit();

-- ---------------------------------------------------------------------------
--  Who may do what
--  Visitors: see published work and site text, send a message.
--  Admins:   everything. Nobody else can read messages.
-- ---------------------------------------------------------------------------
alter table public.media    enable row level security;
alter table public.settings enable row level security;
alter table public.admins   enable row level security;
alter table public.messages enable row level security;

revoke all on public.messages, public.admins from anon, authenticated;
grant select on public.media, public.settings to anon, authenticated;
grant insert, update, delete on public.media, public.settings to authenticated;
grant insert (name, phone, email, need, preferred_date, body)
  on public.messages to anon, authenticated;
grant select, delete on public.messages to authenticated;
grant update (is_read, archived) on public.messages to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

drop policy if exists "public read published media" on public.media;
create policy "public read published media"
  on public.media for select
  using (published = true);

drop policy if exists "admin write media" on public.media;
create policy "admin write media"
  on public.media for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "public read settings" on public.settings;
create policy "public read settings"
  on public.settings for select
  using (true);

drop policy if exists "admin write settings" on public.settings;
create policy "admin write settings"
  on public.settings for all
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "anyone can send a message" on public.messages;
create policy "anyone can send a message"
  on public.messages for insert
  to anon, authenticated
  with check (is_read = false and archived = false);

drop policy if exists "admin read messages" on public.messages;
create policy "admin read messages"
  on public.messages for select
  using (public.is_admin());

drop policy if exists "admin update messages" on public.messages;
create policy "admin update messages"
  on public.messages for update
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "admin delete messages" on public.messages;
create policy "admin delete messages"
  on public.messages for delete
  using (public.is_admin());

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
  with check (bucket_id = 'work' and public.is_admin());

drop policy if exists "admin update work bucket" on storage.objects;
create policy "admin update work bucket"
  on storage.objects for update
  using (bucket_id = 'work' and public.is_admin());

drop policy if exists "admin delete work bucket" on storage.objects;
create policy "admin delete work bucket"
  on storage.objects for delete
  using (bucket_id = 'work' and public.is_admin());

-- Refresh the API so the new table is visible straight away
notify pgrst, 'reload schema';
