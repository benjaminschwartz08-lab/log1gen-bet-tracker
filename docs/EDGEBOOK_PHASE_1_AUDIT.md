# EdgeBook Phase 1 — Repository audit and foundation plan

Date: 2026-12-17
Branch: phase-1/foundation-audit
Base branch: main

## Executive summary

The repository is an existing Next.js App Router application using React 19, TypeScript, Tailwind CSS 4 and Supabase. It is not a blank project. Preserve the existing bet tracker, calendar, authentication and Supabase integration while evolving the product into EdgeBook.

This audit is based on the files currently present in the GitHub repository. The live Supabase schema, Row Level Security policies, environment configuration and deployed application have not been independently inspected.

## Current repository inventory

- `src/app/page.tsx`: authenticated dashboard, bet creation, result updates, deletion, search/filter, summary metrics and a simple profit chart.
- `src/app/bets/page.tsx`: bet history with search, sport/result/bookmaker filters, result updates and deletion.
- `src/app/bets/calendar/page.tsx`: calendar view based on bet creation timestamps; unit size currently stored in browser localStorage.
- `src/app/login/page.tsx`: Supabase email/password login and signup.
- `src/lib/supabase/client.ts`: Supabase browser client.
- `src/lib/supabase/server.ts`: Supabase server client.
- `src/proxy.ts`: session-aware route protection using Supabase claims.
- `package.json`: Next.js 16, React 19, TypeScript 5, Tailwind CSS 4, Supabase SSR and Supabase JS.

## Existing functionality to preserve

1. Email/password signup and login.
2. Authenticated dashboard and logout.
3. Add a bet with sport, event, market, bookmaker, odds, stake and result.
4. Update bet result and delete a bet.
5. Bet history search and filters.
6. Calendar view and configurable unit size.
7. Supabase-backed user data.

## Findings and known gaps

### Product gaps

- Sidebar items such as EV Tools, Tennis Lab, MLB Lab, NBA Props, CLV Engine, Analytics and Settings are currently presentation-only buttons, not implemented routes.
- Dashboard CLV is a placeholder ("Kommer snart").
- Bankroll is calculated from a hard-coded starting value of DKK 10,000.
- No odds provider integration, sports-data provider integration, EV scanner, model runner, automated settlement or alert worker is present in the inspected source.
- No model/version/backtest UI or persistence is present in the inspected source.
- Bet calendar groups records by `created_at`; there is no separate event start time in the selected bet fields.

### Data and calculation risks

- The bet history page calculates ROI using all filtered stake, including Pending and Void bets, while profit is zero for those states. This can understate/ distort ROI. Use settled stake only (Win/Loss) as denominator; define Void handling explicitly.
- Dashboard bankroll is not user-configurable or transaction-based.
- Bet rows currently expose only the basic fields selected in the UI. CLV, units, closing odds, event IDs, market IDs, line/selection, source timestamps and model provenance are not represented in the current UI data contract.
- The current client-side bet updates rely on Supabase access policies for user isolation. Confirm RLS policies before adding any new data tables or API writes.
- Calendar unit size is stored in localStorage, not in a user profile/settings table, so it will not sync across devices.

### Infrastructure gaps / not yet verified

- No `supabase/` migration directory appeared in the repository root listing.
- Live database schema and RLS policies are unknown.
- Environment variables are intentionally excluded by `.gitignore`; do not commit secrets.
- Build/lint checks have not been run in a local checkout during this audit.

## Recommended target architecture

Keep the existing stack and introduce modules incrementally:

- Frontend: Next.js App Router + React + TypeScript + Tailwind.
- Auth and primary database: Supabase Auth + PostgreSQL + RLS.
- Server-side provider adapters: Next.js route handlers or Supabase Edge Functions; never expose provider API secrets in browser code.
- Scheduled ingestion: Supabase Cron/Edge Functions or a dedicated worker when volume requires it.
- Model computation: Python worker/service for statistical models and backtesting, called through authenticated server-side jobs.
- Data contracts: normalized internal event, market, selection, bookmaker and odds snapshot records independent of any single provider.
- Auditability: immutable odds snapshots, model version IDs, source timestamps and ingestion job logs.

## Proposed data domains

1. Identity/settings: profiles, user_settings, bankroll_accounts, bankroll_transactions.
2. Sports reference data: sports, leagues, teams, players, events, player_game_stats, team_game_stats, injuries, lineups.
3. Market data: bookmakers, markets, market_selections, current_odds, odds_snapshots, provider_sync_runs.
4. Betting: bets, bet_legs, bet_results, clv_records, bet_tags, bet_notes.
5. Models: model_definitions, model_versions, model_features, predictions, backtest_runs, backtest_bets.
6. Automation: scheduled_jobs, alerts, notification_deliveries, api_usage, raw_provider_payloads.

Do not create all tables in one migration before confirming the existing live schema. First inspect the Supabase project and take a schema/policy backup.

## Implementation sequence

### Phase 1A — safe foundation
- Keep the existing main branch untouched.
- Work on `phase-1/foundation-audit`.
- Establish the current app inventory, known gaps and target architecture (this document).
- Confirm the deployed environment and live Supabase schema/RLS before schema changes.

### Phase 1B — shared application shell
- Extract a reusable EdgeBook sidebar/topbar/layout without changing bet data behavior.
- Replace placeholder sidebar buttons with explicit disabled "Coming soon" states until routes exist.
- Add consistent route metadata and responsive navigation.
- Keep Dashboard, Bet Tracker, Calendar and Login working.

### Phase 1C — correctness and data foundation
- Correct ROI denominator to settled stake.
- Move starting bankroll and unit size into user settings / bankroll records after schema inspection.
- Introduce typed domain contracts and server-side validation.
- Add tests for profit, ROI, voids, pushes and parlays before expanding calculations.

### Phase 1D — provider and EV foundations
- Add provider adapter interfaces and provider health/sync logs.
- Normalize events and markets before ingesting odds.
- Store timestamped immutable odds snapshots.
- Implement a shared EV calculation service with explicit probability source, price timestamp and model version.
- Only then build Bet Finder.

## Acceptance criteria for Phase 1

- Existing login, dashboard, bet CRUD and calendar remain available.
- No secrets are committed or exposed to the client.
- Existing user records remain untouched.
- Supabase schema and RLS are documented before migrations.
- ROI and bankroll definitions are consistent across dashboard, tracker and calendar.
- New provider data is timestamped and attributable to a provider.
- New features are added behind stable routes and typed contracts.

## Next required input

To complete the database audit, obtain read-only access to the Supabase project schema (tables, columns, constraints and RLS policies), or export the schema/migrations. Do not send service-role keys or other secrets in chat or commit them to GitHub.
