-- ─────────────────────────────────────────────────────────────────────────────
-- seed.sql — development data only
-- Run this against your local Supabase instance after applying all migrations.
-- Do NOT run in production.
-- ─────────────────────────────────────────────────────────────────────────────

-- To use this seed:
-- 1. Create a user via `supabase auth create` or the Supabase Studio
-- 2. Replace the placeholder UUIDs below with real user IDs
-- 3. Run: supabase db reset  (applies migrations + seed)

/*
-- Example campaign for local development
insert into public.campaigns (id, name, description, master_id, invite_code)
values
  (
    'aaaaaaaa-0000-0000-0000-000000000001',
    'Campanha Demo',
    'Campanha de demonstração do FichaDigital para testes locais.',
    '<REPLACE_WITH_MASTER_USER_ID>',
    'DEMO01'
  );

-- Add the master as a player too (so they can test the player view)
insert into public.campaign_players (campaign_id, player_id)
values
  (
    'aaaaaaaa-0000-0000-0000-000000000001',
    '<REPLACE_WITH_PLAYER_USER_ID>'
  );

-- Sample item in the catalog
insert into public.items_catalog (campaign_id, created_by, name, description, type, weight, properties)
values (
  'aaaaaaaa-0000-0000-0000-000000000001',
  '<REPLACE_WITH_MASTER_USER_ID>',
  'Espada Longa',
  'Uma espada longa de aço comum.',
  'arma',
  2.5,
  '{"dano": "1d8+2", "bonus": 0}'
);
*/
