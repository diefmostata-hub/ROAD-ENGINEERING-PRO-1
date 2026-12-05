-- ROAD ENGINEERING PRO: cloud sync table
-- Run this script in Supabase Dashboard > SQL Editor.
create table if not exists public.road_user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.road_user_data enable row level security;

-- Each signed-in user can read and change only their own backup.
drop policy if exists "Users can read their own road data" on public.road_user_data;
create policy "Users can read their own road data"
  on public.road_user_data for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own road data" on public.road_user_data;
create policy "Users can insert their own road data"
  on public.road_user_data for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own road data" on public.road_user_data;
create policy "Users can update their own road data"
  on public.road_user_data for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
