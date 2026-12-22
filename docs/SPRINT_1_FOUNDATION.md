# EdgeBook — Sprint 1 Foundation

## Scope

This branch adds the first safe foundation for provider integrations. Existing dashboard, authentication, bet tracking, calendar, and performance pages are intentionally untouched.

## Added

- `.env.example`: safe variable-name template; contains no credentials.
- `supabase/config.toml`: Supabase CLI project configuration.
- `supabase/migrations/20261223000100_edgebook_data_foundation.sql`: creates the existing app's `public.bets` table contract with user-scoped RLS on a fresh project, plus private provider sync logs and API usage accounting.
- `src/lib/data/providers/types.ts`: shared provider contracts.
- `src/lib/data/providers/odds-api.ts`: server-side client scaffold for The Odds API sports catalogue.

## Environment variables

Copy `.env.example` to `.env.local` and fill in values locally. Never commit `.env.local` or paste secret keys into chat.

- `NEXT_PUBLIC_SUPABASE_URL`: Supabase project URL.
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`: Supabase publishable key (safe for browser use with RLS).
- `ODDS_API_KEY`: The Odds API key; server-side only.
- `FOOTBALL_DATA_API_KEY`: football-data.org token; server-side only.

## Create / connect Supabase

1. Create a new Supabase project at https://supabase.com/dashboard.
2. Choose a project name such as `edgebook`, a strong unique database password, and a region close to your users (Europe region).
3. In Project Settings → API, copy the Project URL and publishable key into local `.env.local`.
4. Open SQL Editor and run the migration file in this repository, or use Supabase CLI with `supabase link` and `supabase db push` after linking the new project.
5. Keep the database password and any secret/service-role keys private. Do not put secret keys in `NEXT_PUBLIC_*` variables.
6. Configure the same URL and publishable key in your deployment environment before deploying.

## Supabase SQL Editor location

Supabase Dashboard → select the EdgeBook project → left sidebar → SQL Editor → New query. Paste the contents of the migration file and run it. The migration is designed for a fresh project: it creates `public.bets` if missing, enables RLS, and adds per-user policies, plus internal provider metadata tables. It does not drop or delete existing tables. If the previous Supabase project still exists and contains bet history, export that data before switching; a new project does not automatically restore old users or bets.

## Provider secrets

When available, add provider keys as Supabase Edge Function secrets (or server-side deployment secrets). Do not store API keys in database tables or browser code.

## Safety and verification

- Keep all changes on `feature/sprint-1-foundation` until reviewed.
- Do not merge this branch to `main` until the app build, lint, auth, bet CRUD, calendar, and dashboard smoke tests pass.
- The migration is additive. Review the SQL against the target project's migration history before applying it.
- Provider requests must be budget-aware. Record request/credit usage and use caching; do not poll all sports continuously on the free tier.

## Not yet implemented

- Odds snapshots and event normalization.
- Scheduled Edge Functions / Cron jobs.
- Football provider client.
- CLV calculation.
- UI changes for ingestion monitoring.

These are follow-up sprint tasks, not assumed to be live after this foundation commit.
