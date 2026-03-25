-- ─────────────────────────────────────────────────────────────────────────────
-- 006_rls_policies.sql
-- Row Level Security policies for all tables.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Enable RLS on every table ────────────────────────────────────────────────
alter table public.profiles         enable row level security;
alter table public.campaigns        enable row level security;
alter table public.campaign_players enable row level security;
alter table public.characters       enable row level security;
alter table public.items_catalog    enable row level security;
alter table public.item_grants      enable row level security;
alter table public.master_actions   enable row level security;

-- ═════════════════════════════════════════════════════════════════════════════
-- profiles
-- ═════════════════════════════════════════════════════════════════════════════
-- Any authenticated user can read profiles (needed to display usernames)
create policy "profiles_select_authenticated"
  on public.profiles for select
  to authenticated
  using (true);

-- Users can only edit their own profile
create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id);

-- ═════════════════════════════════════════════════════════════════════════════
-- campaigns
-- ═════════════════════════════════════════════════════════════════════════════
-- Master has full access to campaigns they own
create policy "campaigns_master_all"
  on public.campaigns for all
  using (auth.uid() = master_id);

-- Players who joined can read the campaign
create policy "campaigns_player_select"
  on public.campaigns for select
  using (
    exists (
      select 1 from public.campaign_players cp
      where cp.campaign_id = id
        and cp.player_id = auth.uid()
    )
  );

-- Anyone authenticated can read a campaign by invite_code (to join)
create policy "campaigns_select_by_invite"
  on public.campaigns for select
  using (is_active = true);

-- ═════════════════════════════════════════════════════════════════════════════
-- campaign_players
-- ═════════════════════════════════════════════════════════════════════════════
-- Master can manage all players in their campaigns
create policy "campaign_players_master_all"
  on public.campaign_players for all
  using (
    exists (
      select 1 from public.campaigns c
      where c.id = campaign_id
        and c.master_id = auth.uid()
    )
  );

-- Player can read their own memberships
create policy "campaign_players_player_select"
  on public.campaign_players for select
  using (player_id = auth.uid());

-- Player can join a campaign (insert their own row)
create policy "campaign_players_player_insert"
  on public.campaign_players for insert
  with check (player_id = auth.uid());

-- Player can leave a campaign (delete their own row)
create policy "campaign_players_player_delete"
  on public.campaign_players for delete
  using (player_id = auth.uid());

-- Player can update their own record (link/unlink character)
create policy "campaign_players_player_update"
  on public.campaign_players for update
  using (player_id = auth.uid());

-- ═════════════════════════════════════════════════════════════════════════════
-- characters
-- ═════════════════════════════════════════════════════════════════════════════
-- Owner has full access to their own characters
create policy "characters_owner_all"
  on public.characters for all
  using (auth.uid() = owner_id);

-- Masters can read characters of players in their campaigns
create policy "characters_master_select"
  on public.characters for select
  using (
    exists (
      select 1 from public.campaign_players cp
      join public.campaigns c on c.id = cp.campaign_id
      where cp.character_id = id
        and c.master_id = auth.uid()
    )
  );

-- ═════════════════════════════════════════════════════════════════════════════
-- items_catalog
-- ═════════════════════════════════════════════════════════════════════════════
-- Master has full access to items in campaigns they own
create policy "items_catalog_master_all"
  on public.items_catalog for all
  using (
    exists (
      select 1 from public.campaigns c
      where c.id = campaign_id
        and c.master_id = auth.uid()
    )
  );

-- Players can read items from campaigns they're in
create policy "items_catalog_player_select"
  on public.items_catalog for select
  using (
    exists (
      select 1 from public.campaign_players cp
      where cp.campaign_id = campaign_id
        and cp.player_id = auth.uid()
    )
  );

-- ═════════════════════════════════════════════════════════════════════════════
-- item_grants
-- ═════════════════════════════════════════════════════════════════════════════
-- Master can create and read grants in their campaigns
create policy "item_grants_master_all"
  on public.item_grants for all
  using (
    exists (
      select 1 from public.campaigns c
      where c.id = campaign_id
        and c.master_id = auth.uid()
    )
  );

-- Target player can read grants addressed to them
create policy "item_grants_player_select"
  on public.item_grants for select
  using (to_player_id = auth.uid());

-- Target player can update status (received / rejected)
create policy "item_grants_player_update"
  on public.item_grants for update
  using (to_player_id = auth.uid())
  with check (status in ('received', 'rejected'));

-- ═════════════════════════════════════════════════════════════════════════════
-- master_actions
-- ═════════════════════════════════════════════════════════════════════════════
-- Master can create and read actions in their campaigns
create policy "master_actions_master_all"
  on public.master_actions for all
  using (
    exists (
      select 1 from public.campaigns c
      where c.id = campaign_id
        and c.master_id = auth.uid()
    )
  );

-- Target player can read actions directed at them
create policy "master_actions_player_select"
  on public.master_actions for select
  using (target_player_id = auth.uid());

-- Target player can mark an action as applied (acknowledge)
create policy "master_actions_player_update"
  on public.master_actions for update
  using (target_player_id = auth.uid())
  with check (applied = true);
