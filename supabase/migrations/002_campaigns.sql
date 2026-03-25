-- ─────────────────────────────────────────────────────────────────────────────
-- 002_campaigns.sql
-- Campaigns owned by a master. Any profile can be a master of a campaign
-- and a player in another simultaneously (role is per-campaign, not global).
-- ─────────────────────────────────────────────────────────────────────────────

create table public.campaigns (
  id           uuid        primary key default uuid_generate_v4(),
  name         text        not null,
  description  text,
  master_id    uuid        not null references public.profiles(id) on delete cascade,
  -- Short uppercase code players use to join (e.g. "A3F9K2")
  invite_code  text        unique not null
               default upper(substring(md5(random()::text) from 1 for 6)),
  is_active    boolean     not null default true,
  created_at   timestamptz not null default now()
);

create index idx_campaigns_master_id    on public.campaigns(master_id);
create index idx_campaigns_invite_code  on public.campaigns(invite_code);
create index idx_campaigns_is_active    on public.campaigns(is_active);

comment on column public.campaigns.invite_code is
  'Short alphanumeric code shared by the master so players can join the campaign.';
