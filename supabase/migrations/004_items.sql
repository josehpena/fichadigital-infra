-- ─────────────────────────────────────────────────────────────────────────────
-- 004_items.sql
-- Per-campaign item catalog created by the master, and item_grants
-- which represent the master sending an item to a specific player.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── items_catalog ─────────────────────────────────────────────────────────────
create table public.items_catalog (
  id           uuid        primary key default uuid_generate_v4(),
  campaign_id  uuid        not null references public.campaigns(id) on delete cascade,
  -- Always the master of the campaign
  created_by   uuid        not null references public.profiles(id) on delete cascade,
  name         text        not null,
  description  text,
  type         text        not null
               check (type in ('arma', 'armadura', 'consumivel', 'misc')),
  weight       numeric,
  -- Free-form properties: { dano, bonus, efeitos, ... }
  properties   jsonb,
  created_at   timestamptz not null default now()
);

create index idx_items_catalog_campaign_id  on public.items_catalog(campaign_id);
create index idx_items_catalog_created_by   on public.items_catalog(created_by);
create index idx_items_catalog_type         on public.items_catalog(type);

-- ── item_grants ────────────────────────────────────────────────────────────────
-- Tracks master → player item deliveries and their confirmation status.
create table public.item_grants (
  id             uuid        primary key default uuid_generate_v4(),
  campaign_id    uuid        not null references public.campaigns(id) on delete cascade,
  from_master_id uuid        not null references public.profiles(id) on delete cascade,
  to_player_id   uuid        not null references public.profiles(id) on delete cascade,
  item_id        uuid        not null references public.items_catalog(id) on delete cascade,
  -- 'pending' → item sent; 'received' → player confirmed; 'rejected' → player rejected
  status         text        not null default 'pending'
                 check (status in ('pending', 'received', 'rejected')),
  granted_at     timestamptz not null default now(),
  received_at    timestamptz
);

create index idx_item_grants_campaign_id    on public.item_grants(campaign_id);
create index idx_item_grants_to_player_id   on public.item_grants(to_player_id);
create index idx_item_grants_from_master_id on public.item_grants(from_master_id);
create index idx_item_grants_status         on public.item_grants(status);
