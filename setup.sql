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

-- Each login sees and changes only its own bets, settings and name.
create policy "own bets" on public.bets for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
create policy "own settings" on public.settings for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own player" on public.players for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Live updates between the two of you.
alter publication supabase_realtime add table public.bets, public.settings, public.players;

-- Private storage for bet slip screenshots.
insert into storage.buckets (id, name, public) values ('slips', 'slips', false) on conflict (id) do nothing;
-- Each login can only reach the slips in its own folder.
create policy "slips read" on storage.objects for select to authenticated using (bucket_id = 'slips' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "slips add" on storage.objects for insert to authenticated with check (bucket_id = 'slips' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "slips delete" on storage.objects for delete to authenticated using (bucket_id = 'slips' and (storage.foldername(name))[1] = auth.uid()::text);
