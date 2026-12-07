-- Bet Book: run once in Supabase > SQL Editor > New query.
create table if not exists public.bets (
  id text primary key,
  owner uuid not null default auth.uid() references auth.users on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.settings (
  user_id uuid primary key references auth.users on delete cascade,
  data jsonb not null default '{}'::jsonb
);
create table if not exists public.players (
  user_id uuid primary key references auth.users on delete cascade,
  name text not null
);
alter table public.bets enable row level security;
alter table public.settings enable row level security;
alter table public.players enable row level security;

-- Only signed-in users can reach the tables at all.
revoke all on public.bets, public.settings, public.players from anon;
grant select, insert, update, delete on public.bets, public.settings, public.players to authenticated;

-- Anyone signed in (only the accounts you create) can see everything.
create policy "read bets" on public.bets for select to authenticated using (true);
create policy "add bets" on public.bets for insert to authenticated with check (true);
create policy "edit bets" on public.bets for update to authenticated using (true) with check (true);
create policy "delete bets" on public.bets for delete to authenticated using (true);
create policy "read settings" on public.settings for select to authenticated using (true);
create policy "own settings" on public.settings for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "read players" on public.players for select to authenticated using (true);
create policy "own player" on public.players for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Live updates between the two of you.
alter publication supabase_realtime add table public.bets, public.settings, public.players;

-- Private storage for bet slip screenshots.
insert into storage.buckets (id, name, public) values ('slips', 'slips', false) on conflict (id) do nothing;
create policy "slips read" on storage.objects for select to authenticated using (bucket_id = 'slips');
create policy "slips add" on storage.objects for insert to authenticated with check (bucket_id = 'slips');
create policy "slips delete" on storage.objects for delete to authenticated using (bucket_id = 'slips');
