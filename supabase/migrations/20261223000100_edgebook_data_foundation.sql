-- EdgeBook Sprint 1 foundation.
-- Restore the table contract used by the existing dashboard, tracker, and calendar.
-- On a brand-new Supabase project this creates the table required by the current UI.
-- If an old project still exists, export its bets before switching projects.
create table if not exists public.bets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  sport text not null,
  event text not null,
  market text not null,
  bookmaker text not null default 'Ukendt',
  odds numeric(12, 4) not null check (odds > 1),
  stake numeric(12, 2) not null check (stake >= 0),
  result text not null default 'Pending'
    check (result in ('Pending', 'Win', 'Loss', 'Void')),
  created_at timestamptz not null default now()
);

create index if not exists bets_user_created_at_idx
  on public.bets (user_id, created_at desc);

alter table public.bets enable row level security;
grant select, insert, update, delete on public.bets to authenticated;

drop policy if exists "Users can read their own bets" on public.bets;
create policy "Users can read their own bets"
  on public.bets for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can insert their own bets" on public.bets;
create policy "Users can insert their own bets"
  on public.bets for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own bets" on public.bets;
create policy "Users can update their own bets"
  on public.bets for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own bets" on public.bets;
create policy "Users can delete their own bets"
  on public.bets for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Additive only: does not modify or delete existing application tables.
-- Provider credentials must live in Supabase Edge Function secrets, never in SQL rows.

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to service_role;
grant select, insert, update, delete on all tables in schema private to service_role;

create table if not exists private.provider_sync_runs (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  resource text not null,
  status text not null check (status in ('running', 'succeeded', 'partial', 'failed')),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  records_received integer not null default 0 check (records_received >= 0),
  records_written integer not null default 0 check (records_written >= 0),
  error_code text,
  error_message text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists provider_sync_runs_provider_started_idx
  on private.provider_sync_runs (provider, started_at desc);
create index if not exists provider_sync_runs_status_started_idx
  on private.provider_sync_runs (status, started_at desc);

create table if not exists private.provider_api_usage (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  endpoint text not null,
  usage_window_start timestamptz not null,
  requests integer not null default 0 check (requests >= 0),
  credits integer not null default 0 check (credits >= 0),
  last_request_at timestamptz,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (provider, endpoint, usage_window_start)
);

create index if not exists provider_api_usage_provider_window_idx
  on private.provider_api_usage (provider, usage_window_start desc);

comment on schema private is 'Internal EdgeBook ingestion metadata; not exposed through the public API.';
comment on table private.provider_sync_runs is 'Audit log for scheduled and manual provider synchronization jobs.';
comment on table private.provider_api_usage is 'Tracks provider request and credit consumption for budget-aware polling.';
