-- ─────────────────────────────────────────────────────────────────────────────
-- 005_realtime_events.sql
-- master_actions table (real-time RPG events from master → player).
-- Also enables Supabase Realtime on master_actions, item_grants and characters.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── master_actions ───────────────────────────────────────────────────────────
-- The master dispatches actions that the APK listens to via Realtime.
-- The APK applies the action to the local CharacterContext reducer and
-- then marks applied=true to acknowledge.
create table public.master_actions (
  id               uuid        primary key default uuid_generate_v4(),
  campaign_id      uuid        not null references public.campaigns(id) on delete cascade,
  master_id        uuid        not null references public.profiles(id) on delete cascade,
  target_player_id uuid        not null references public.profiles(id) on delete cascade,
  -- Reducer action type dispatched on the APK
  -- damage        → CHANGE_STATUS (subtract from current)
  -- heal          → CHANGE_STATUS (add to current)
  -- grant_xp      → CHANGE_STATUS on xp
  -- add_effect    → ADD_NARRATIVE_EFFECT
  -- remove_effect → REMOVE_NARRATIVE_EFFECT
  action_type      text        not null
                   check (action_type in ('damage', 'heal', 'grant_xp', 'add_effect', 'remove_effect')),
  -- Flexible payload: { amount, statusKey, effect: { nome, linhas }, index }
  payload          jsonb       not null default '{}',
  -- APK sets this to true once the action has been applied locally
  applied          boolean     not null default false,
  created_at       timestamptz not null default now()
);

create index idx_master_actions_campaign_id      on public.master_actions(campaign_id);
create index idx_master_actions_target_player_id on public.master_actions(target_player_id);
create index idx_master_actions_applied          on public.master_actions(applied);
create index idx_master_actions_created_at       on public.master_actions(created_at desc);

comment on column public.master_actions.payload is
  'Flexible JSON payload. Examples:
   damage/heal:     { "statusKey": "vida", "amount": 10 }
   grant_xp:        { "amount": 50 }
   add_effect:      { "effect": { "nome": "Envenenado", "linhas": [...] } }
   remove_effect:   { "index": 2 }';

-- ── Enable Supabase Realtime ──────────────────────────────────────────────────
-- APK subscribes to master_actions and item_grants for live game events.
-- fichadigital-master subscribes to characters for live sheet updates.
alter publication supabase_realtime add table public.master_actions;
alter publication supabase_realtime add table public.item_grants;
alter publication supabase_realtime add table public.characters;
