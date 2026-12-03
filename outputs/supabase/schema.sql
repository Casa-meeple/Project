-- La ludoteca: catalogo pubblico, scrittura riservata al proprietario.
-- Prima crea l'utente proprietario in Supabase > Authentication > Users.
-- Sostituisci OWNER_UUID qui sotto con il suo User UID prima di eseguire lo script.

create extension if not exists pgcrypto;

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  name text not null,
  players text not null default '2-4',
  weight numeric(3,2) not null default 2,
  duration integer not null default 60,
  category text not null default 'Strategia',
  description text not null default '',
  tags text[] not null default '{}',
  color text not null default '#e8ebd9',
  created_at timestamptz not null default now(),
  constraint games_owner_is_catalog_owner check (owner_id = 'OWNER_UUID'::uuid)
);

-- Note e preferiti restano visibili solo al proprietario.
create table if not exists public.private_game_data (
  game_id uuid primary key references public.games(id) on delete cascade,
  owner_id uuid not null,
  notes text not null default '',
  favorite boolean not null default false,
  constraint private_data_owner_is_catalog_owner check (owner_id = 'OWNER_UUID'::uuid)
);

create table if not exists public.site_settings (
  id text primary key default 'main' check (id = 'main'),
  owner_id uuid not null,
  brand text not null,
  headline text not null,
  intro text not null,
  footer text not null,
  constraint settings_owner_is_catalog_owner check (owner_id = 'OWNER_UUID'::uuid)
);

alter table public.games enable row level security;
alter table public.private_game_data enable row level security;
alter table public.site_settings enable row level security;

drop policy if exists "Catalogo visibile a tutti" on public.games;
create policy "Catalogo visibile a tutti" on public.games
  for select using (true);
drop policy if exists "Solo il proprietario gestisce i giochi" on public.games;
create policy "Solo il proprietario gestisce i giochi" on public.games
  for all to authenticated
  using (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid())
  with check (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid());

drop policy if exists "Solo il proprietario vede i dati personali" on public.private_game_data;
create policy "Solo il proprietario vede i dati personali" on public.private_game_data
  for all to authenticated
  using (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid())
  with check (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid());

drop policy if exists "Impostazioni visibili a tutti" on public.site_settings;
create policy "Impostazioni visibili a tutti" on public.site_settings
  for select using (true);
drop policy if exists "Solo il proprietario aggiorna le impostazioni" on public.site_settings;
create policy "Solo il proprietario aggiorna le impostazioni" on public.site_settings
  for all to authenticated
  using (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid())
  with check (auth.uid() = 'OWNER_UUID'::uuid and owner_id = auth.uid());

grant usage on schema public to anon, authenticated;
grant select on public.games, public.site_settings to anon, authenticated;
grant insert, update, delete on public.games, public.site_settings to authenticated;
grant select, insert, update, delete on public.private_game_data to authenticated;
