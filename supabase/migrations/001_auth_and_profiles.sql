-- ─────────────────────────────────────────────────────────────────────────────
-- 001_auth_and_profiles.sql
-- Creates the profiles table linked to auth.users and a trigger to
-- automatically provision a profile when a new user signs up.
-- ─────────────────────────────────────────────────────────────────────────────

-- Enable UUID generation
create extension if not exists "uuid-ossp";

-- ── profiles ─────────────────────────────────────────────────────────────────
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  username    text unique not null,
  avatar_url  text,
  created_at  timestamptz not null default now()
);

create index idx_profiles_username on public.profiles(username);

comment on table public.profiles is 'Extended user data linked to auth.users. One profile per user.';

-- ── Auto-create profile on user sign-up ──────────────────────────────────────
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data->>'username',
      split_part(new.email, '@', 1)
    )
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
