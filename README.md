# fichadigital-infra

Supabase infrastructure for the **FichaDigital** RPG character sheet app.

This repo contains all SQL migrations, RLS policies, seed data and schema documentation. The database is shared between:

- **fichadigital** — React Native / Expo APK (players)
- **fichadigital-master** — React web panel (game masters)

## Structure

```
supabase/
  migrations/
    001_auth_and_profiles.sql   — profiles table + auto-create trigger
    002_campaigns.sql           — campaigns table
    003_characters.sql          — characters + campaign_players tables
    004_items.sql               — items_catalog + item_grants tables
    005_realtime_events.sql     — master_actions table + Realtime setup
    006_rls_policies.sql        — all RLS policies
  seed.sql                      — dev/test data (local only)
docs/
  schema.md                     — full schema documentation
```

## Applying Migrations

### Local development (Supabase CLI)

```bash
# Start local Supabase
supabase start

# Apply migrations
supabase db push

# Apply seed data (optional)
supabase db reset  # runs migrations + seed
```

### Production (Supabase Studio)

Paste each migration file in order into the **SQL Editor** in Supabase Studio.

## Key Design Decisions

- **Role is per-campaign**: any player can be master of one campaign and player in another.
- **Characters stored as JSONB**: the entire sheet state (matching `INITIAL_CHARACTER` from the APK) is stored in `data`. This avoids complex relational mapping for a highly dynamic schema.
- **Realtime via Supabase publications**: `master_actions`, `item_grants`, and `characters` are added to the `supabase_realtime` publication so both APK and web panel can subscribe to live changes.
- **Offline-first APK**: the APK works fully offline with AsyncStorage. Supabase sync is additive — it runs on top of the existing storage layer.

## Environment Variables

Both apps require:

```env
EXPO_PUBLIC_SUPABASE_URL=https://<project>.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=<anon-key>
```

These are set per-app in their respective `.env` / `app.config.js` files.
