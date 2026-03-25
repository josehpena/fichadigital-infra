-- ─────────────────────────────────────────────────────────────────────────────
-- 003_characters.sql
-- Character sheets stored as JSONB (mirrors INITIAL_CHARACTER from the APK).
-- campaign_players joins campaigns ↔ characters ↔ profiles.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── characters ───────────────────────────────────────────────────────────────
create table public.characters (
  id         uuid        primary key default uuid_generate_v4(),
  owner_id   uuid        not null references public.profiles(id) on delete cascade,
  name       text        not null default 'Personagem',
  -- Full sheet state: same shape as INITIAL_CHARACTER in initialCharacter.js
  data       jsonb       not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_characters_owner_id on public.characters(owner_id);

comment on column public.characters.data is
  'Complete character sheet JSON – mirrors the INITIAL_CHARACTER shape from the APK.';

-- ── Auto-update updated_at ────────────────────────────────────────────────────
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger characters_set_updated_at
  before update on public.characters
  for each row
  execute function public.set_updated_at();

-- ── campaign_players ─────────────────────────────────────────────────────────
-- Junction table: which players belong to which campaign, and which
-- character sheet each player is using in that campaign.
create table public.campaign_players (
  id           uuid        primary key default uuid_generate_v4(),
  campaign_id  uuid        not null references public.campaigns(id) on delete cascade,
  player_id    uuid        not null references public.profiles(id) on delete cascade,
  -- Optional link: the character this player is using in this campaign
  character_id uuid        references public.characters(id) on delete set null,
  joined_at    timestamptz not null default now(),
  constraint uq_campaign_player unique (campaign_id, player_id)
);

create index idx_campaign_players_campaign_id   on public.campaign_players(campaign_id);
create index idx_campaign_players_player_id     on public.campaign_players(player_id);
create index idx_campaign_players_character_id  on public.campaign_players(character_id);
