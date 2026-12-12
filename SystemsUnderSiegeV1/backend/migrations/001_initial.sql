-- Migration 001: initial Supabase schema and row-level security.
-- Systems Under Siege: Supabase schema and row-level security.
-- Run this once in the Supabase SQL Editor. The game client only ever uses
-- the public anon key. No service-role key is stored in the project.

-- Private profile rows. One row per authenticated user.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 30),
  xp integer not null default 0 check (xp >= 0),
  level integer not null default 1 check (level >= 1),
  score integer not null default 0 check (score >= 0),
  save_data jsonb not null default '{}'::jsonb,
  leaderboard_opt_in boolean not null default false,
  leaderboard_name text,
  updated_at timestamptz not null default now(),
  constraint leaderboard_name_safe check (
    leaderboard_opt_in = false
    or (
      leaderboard_name is not null
      and char_length(leaderboard_name) between 2 and 20
      and position('@' in leaderboard_name) = 0
      and position('.' in leaderboard_name) = 0
    )
  )
);

-- Append-only assessment log. Each record belongs to one user.
create table if not exists public.assessment_history (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_id text not null,
  topic text not null,
  objective text not null default '',
  correct boolean not null,
  attempts integer not null default 1 check (attempts >= 1),
  recorded_at timestamptz not null default now(),
  constraint assessment_once unique (user_id, question_id, recorded_at)
);

create index if not exists assessment_history_user_idx
  on public.assessment_history (user_id, recorded_at desc);

-- Keep updated_at current when the profile is patched by the game.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_touch_updated_at on public.profiles;
create trigger profiles_touch_updated_at
before update on public.profiles
for each row execute function public.touch_updated_at();

-- Row-level security: users can only see and write their own rows.
alter table public.profiles enable row level security;
alter table public.assessment_history enable row level security;

drop policy if exists "Users read own profile" on public.profiles;
create policy "Users read own profile"
  on public.profiles for select to authenticated
  using (auth.uid() = id);

drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile"
  on public.profiles for insert to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile"
  on public.profiles for update to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "Users read own assessments" on public.assessment_history;
create policy "Users read own assessments"
  on public.assessment_history for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users insert own assessments" on public.assessment_history;
create policy "Users insert own assessments"
  on public.assessment_history for insert to authenticated
  with check (auth.uid() = user_id);

-- Remove broad default grants, then grant only what the client needs.
revoke all on public.profiles from anon, authenticated;
grant select, insert on public.profiles to authenticated;
grant update (display_name, xp, level, score, save_data, leaderboard_opt_in,
              leaderboard_name, updated_at) on public.profiles to authenticated;

revoke all on public.assessment_history from anon, authenticated;
grant select, insert on public.assessment_history to authenticated;

-- Optional public leaderboard. This view runs with the owner's rights so it
-- can expose opted-in rows, but it publishes only a pseudonym, score and level.
-- No email address, display name from the profile, save data or free text.
drop view if exists public.public_leaderboard;
create view public.public_leaderboard as
select
  leaderboard_name as display_name,
  score,
  level
from public.profiles
where leaderboard_opt_in is true
  and leaderboard_name is not null
order by score desc, level desc
limit 100;

revoke all on public.public_leaderboard from anon, authenticated;
grant select on public.public_leaderboard to anon, authenticated;

-- The API needs the view exposed through PostgREST.
notify pgrst, 'reload schema';
