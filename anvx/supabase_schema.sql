-- AnvX (Agricultural Network for Visionary eXploration) Supabase Schema with Auth & Row-Level Security

create table if not exists public.profiles (
  id text primary key,
  user_id uuid unique references auth.users(id) on delete cascade,
  farmer_name text not null,
  orchard_name text not null,
  location_name text not null,
  crop_variety text not null,
  acreage double precision not null default 1.0,
  email text not null default '',
  updated_at timestamptz not null default now()
);

create table if not exists public.forum_posts (
  id text primary key,
  user_id uuid references auth.users(id) on delete set null,
  author_name text not null,
  author_location text not null default '',
  category text not null default 'General',
  title text not null,
  body text not null,
  reply_count integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.forum_replies (
  id text primary key,
  post_id text not null references public.forum_posts(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  author_name text not null,
  author_location text not null default '',
  body text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_profiles_user_id on public.profiles(user_id);
create index if not exists idx_forum_posts_user_id on public.forum_posts(user_id);
create index if not exists idx_forum_replies_post_id on public.forum_replies(post_id);
create index if not exists idx_forum_replies_user_id on public.forum_replies(user_id);
create index if not exists idx_forum_posts_created_at on public.forum_posts(created_at desc);

alter table public.profiles enable row level security;
alter table public.forum_posts enable row level security;
alter table public.forum_replies enable row level security;

create policy "Users read own profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "Users insert own profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Users update own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Anyone can read forum_posts"
  on public.forum_posts for select
  to anon, authenticated
  using (true);

create policy "Authenticated users insert own forum_posts"
  on public.forum_posts for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Authenticated users update own forum_posts"
  on public.forum_posts for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Anyone can read forum_replies"
  on public.forum_replies for select
  to anon, authenticated
  using (true);

create policy "Authenticated users insert own forum_replies"
  on public.forum_replies for insert
  to authenticated
  with check ((select auth.uid()) = user_id);
