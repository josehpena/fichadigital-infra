-- ─────────────────────────────────────────────────────────────────────────────
-- 007_add_grant_moedas.sql
-- Adds 'grant_moedas' to the allowed action_type values on master_actions.
-- Maps to INVENTORY_CHANGE_MOEDAS in the APK reducer.
-- ─────────────────────────────────────────────────────────────────────────────

-- Drop the existing check constraint and recreate with the new value
alter table public.master_actions
  drop constraint master_actions_action_type_check;

alter table public.master_actions
  add constraint master_actions_action_type_check
  check (action_type in (
    'damage',
    'heal',
    'grant_xp',
    'grant_moedas',
    'add_effect',
    'remove_effect'
  ));

-- Update the column comment to reflect the new mapping
comment on column public.master_actions.payload is
  'Flexible JSON payload. Examples:
   damage/heal:     { "statusKey": "vida", "amount": 10 }
   grant_xp:        { "amount": 50 }
   grant_moedas:    { "amount": 100 }
   add_effect:      { "effect": { "nome": "Envenenado", "linhas": [...] } }
   remove_effect:   { "index": 2 }';
