# FichaDigital — Database Schema

## Overview

This database is shared between the **APK** (React Native / Expo) and the **Master Panel** (React web app). Both connect to the same Supabase project via their respective anon keys.

```
 auth.users ──────────────────────────────────────┐
      │                                           │
      ▼                                           │
  profiles ◄──────────────────────────────────────┤
      │            master_id                      │
      ├──────────────────────────► campaigns       │
      │                               │           │
      │         player_id             │           │
      └──────────────────────► campaign_players ◄─┘
                                      │  character_id
  characters ◄──────────────────────┘
      │ owner_id → profiles
      │
  items_catalog (campaign_id → campaigns)
  item_grants   (campaign_id, to_player_id, item_id)
  master_actions (campaign_id, target_player_id)
```

---

## Tables

### `profiles`
Extension of `auth.users`. Created automatically via trigger on sign-up.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | FK → auth.users |
| username | text UNIQUE | Derived from email if not provided |
| avatar_url | text | Nullable |
| created_at | timestamptz | |

### `campaigns`
A campaign is owned by one master. Any profile can be a master.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| name | text | |
| description | text | Nullable |
| master_id | uuid FK | → profiles |
| invite_code | text UNIQUE | Short code for players to join (e.g. `A3F9K2`) |
| is_active | boolean | |
| created_at | timestamptz | |

### `campaign_players`
Junction table linking players to campaigns. Stores which character sheet is active.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| campaign_id | uuid FK | → campaigns |
| player_id | uuid FK | → profiles |
| character_id | uuid FK | → characters (nullable) |
| joined_at | timestamptz | |

**Unique constraint:** `(campaign_id, player_id)`

### `characters`
Character sheets stored as JSONB. The `data` field mirrors the `INITIAL_CHARACTER` shape from the APK.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| owner_id | uuid FK | → profiles |
| name | text | Denormalized from data.name for quick lookups |
| data | jsonb | Complete sheet state |
| created_at | timestamptz | |
| updated_at | timestamptz | Auto-updated via trigger |

**`data` shape (abbreviated):**
```json
{
  "name": "Personagem",
  "status": { "vida": { "current": 13, "max": 13 }, "xp": { "current": 0, "max": 20000 } },
  "attributes": { "robustez": { "forca": 1, "destreza": 1, "vigor": 1 }, ... },
  "skills": { "reflexo": 0, ... },
  "equipment": { "peiteira": { ... }, ... },
  "inventory": { "bolsa": { ... }, ... },
  "narrativeEffects": [],
  "skillTree": { ... },
  "titles": { ... }
}
```

### `items_catalog`
Per-campaign item library, created exclusively by the master.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| campaign_id | uuid FK | → campaigns |
| created_by | uuid FK | → profiles (always the master) |
| name | text | |
| description | text | Nullable |
| type | text | `arma` / `armadura` / `consumivel` / `misc` |
| weight | numeric | Nullable |
| properties | jsonb | Free-form: `{ dano, bonus, efeitos, ... }` |
| created_at | timestamptz | |

### `item_grants`
Delivery of an item from master to a specific player.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| campaign_id | uuid FK | → campaigns |
| from_master_id | uuid FK | → profiles |
| to_player_id | uuid FK | → profiles |
| item_id | uuid FK | → items_catalog |
| status | text | `pending` → `received` / `rejected` |
| granted_at | timestamptz | |
| received_at | timestamptz | Nullable, set when received |

### `master_actions`
Real-time RPG events dispatched by the master. The APK listens via Supabase Realtime, applies the action to the local reducer, then acknowledges with `applied = true`.

| Column | Type | Notes |
|--------|------|-------|
| id | uuid PK | |
| campaign_id | uuid FK | → campaigns |
| master_id | uuid FK | → profiles |
| target_player_id | uuid FK | → profiles |
| action_type | text | See mapping below |
| payload | jsonb | Flexible, see examples |
| applied | boolean | APK sets true after applying |
| created_at | timestamptz | |

**`action_type` → APK reducer mapping:**

| action_type | Reducer Action | Payload |
|-------------|---------------|---------|
| `damage` | `CHANGE_STATUS` (subtract) | `{ statusKey, amount }` |
| `heal` | `CHANGE_STATUS` (add) | `{ statusKey, amount }` |
| `grant_xp` | `CHANGE_STATUS` on xp | `{ amount }` |
| `add_effect` | `ADD_NARRATIVE_EFFECT` | `{ effect: { nome, linhas } }` |
| `remove_effect` | `REMOVE_NARRATIVE_EFFECT` | `{ index }` |

---

## RLS Summary

| Table | Master | Player (own) | Player (other) |
|-------|--------|-------------|----------------|
| profiles | read/update own | read/update own | read |
| campaigns | full (own) | read (joined) | — |
| campaign_players | full (own campaign) | select/insert/update/delete own | — |
| characters | read (linked to campaign) | full | — |
| items_catalog | full (own campaign) | read (joined campaign) | — |
| item_grants | full (own campaign) | read + update status | — |
| master_actions | full (own campaign) | read + update applied | — |

---

## Realtime

The following tables have Realtime enabled (`supabase_realtime` publication):

- **`master_actions`** — APK subscribes to receive live game events
- **`item_grants`** — APK subscribes to receive item notifications
- **`characters`** — Master panel subscribes to see live sheet updates

---

## Migrations

Run in order via `supabase db push` or the Supabase Studio SQL editor:

```
001_auth_and_profiles.sql
002_campaigns.sql
003_characters.sql
004_items.sql
005_realtime_events.sql
006_rls_policies.sql
```

For local development, after running migrations run `seed.sql` to populate test data.
