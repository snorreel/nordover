-- Felles toppliste for Nordover!
-- Kjør hele filen én gang i Supabase: SQL Editor → New query → lim inn → Run.
-- Alle som har spillet, kan lese og skrive i lista (det finnes ingen innlogging).
-- Sjekkene under stopper urimelige verdier, men ikke noen som vil tulle med navn.

create table if not exists public.spillere (
  id     text primary key check (id ~ '^p[a-z0-9]{1,12}$'),
  navn   text not null check (char_length(navn) between 1 and 24),
  farge  int  not null default 0 check (farge between 0 and 5),
  antall int  not null default 0 check (antall between 0 and 100000),
  best   int  not null default 0 check (best between 0 and 301),
  "sum"  int  not null default 0 check ("sum" between 0 and 10000000),
  rad    int  not null default 0 check (rad between 0 and 10000),
  sist   int  not null default 0 check (sist between 0 and 100000),
  dagens int  not null default 0 check (dagens between 0 and 301),
  runde  int  not null default 0 check (runde between 0 and 10000000),
  ver    int  not null default 3
);

-- Rundene med nye spørsmål hver fjerde time. Trengs også om tabellen ble laget før rundene kom
alter table public.spillere add column if not exists runde int not null default 0 check (runde between 0 and 10000000);

alter table public.spillere enable row level security;
grant select, insert, update, delete on public.spillere to anon;

drop policy if exists "alle kan lese" on public.spillere;
drop policy if exists "alle kan legge til" on public.spillere;
drop policy if exists "alle kan oppdatere" on public.spillere;
drop policy if exists "alle kan fjerne" on public.spillere;
create policy "alle kan lese"      on public.spillere for select to anon using (true);
create policy "alle kan legge til" on public.spillere for insert to anon with check (true);
create policy "alle kan oppdatere" on public.spillere for update to anon using (true) with check (true);
create policy "alle kan fjerne"    on public.spillere for delete to anon using (true);

-- ── Dueller: to spillere mot hverandre ──
-- Hver duell har en kode på fire tegn. Hver spiller har sin egen rad (kode + «a» for den som lager
-- duellen, «b» for den som blir med), så de to aldri skriver over hverandre.
-- «oppsett» har spørsmålene og tida (bare i a-raden). «svar» har spillerens svar så langt.
-- «puls» telles opp jevnlig, så den andre ser at spilleren fortsatt er med.
-- Dueller som ikke er rørt på et døgn, ryddes bort når noen lager en ny.

create table if not exists public.dueller (
  id      text primary key check (id ~ '^[A-Z0-9]{4}[ab]$'),
  kode    text not null check (kode ~ '^[A-Z0-9]{4}$'),
  plass   text not null check (plass in ('a','b')),
  spiller text not null check (spiller ~ '^p[a-z0-9]{1,12}$'),
  navn    text not null check (char_length(navn) between 1 and 24),
  farge   int  not null default 0 check (farge between 0 and 5),
  oppsett jsonb check (oppsett is null or pg_column_size(oppsett) < 200000),
  svar    jsonb not null default '[]' check (jsonb_typeof(svar) = 'array' and pg_column_size(svar) < 20000),
  puls    int  not null default 0 check (puls between 0 and 1000000),
  ute     boolean not null default false,
  laget   timestamptz not null default now(),
  sett    timestamptz not null default now(),
  check (id = kode || plass)
);
create index if not exists dueller_kode on public.dueller (kode);

create or replace function public.dueller_sett() returns trigger language plpgsql as $$
begin new.sett := now(); return new; end $$;
drop trigger if exists dueller_sett on public.dueller;
create trigger dueller_sett before insert or update on public.dueller for each row execute function public.dueller_sett();

create or replace function public.dueller_rydd() returns trigger language plpgsql as $$
begin delete from public.dueller where sett < now() - interval '1 day'; return null; end $$;
drop trigger if exists dueller_rydd on public.dueller;
create trigger dueller_rydd after insert on public.dueller for each statement execute function public.dueller_rydd();

alter table public.dueller enable row level security;
grant select, insert, update, delete on public.dueller to anon;

drop policy if exists "alle kan lese" on public.dueller;
drop policy if exists "alle kan legge til" on public.dueller;
drop policy if exists "alle kan oppdatere" on public.dueller;
drop policy if exists "alle kan fjerne" on public.dueller;
create policy "alle kan lese"      on public.dueller for select to anon using (true);
create policy "alle kan legge til" on public.dueller for insert to anon with check (true);
create policy "alle kan oppdatere" on public.dueller for update to anon using (true) with check (true);
create policy "alle kan fjerne"    on public.dueller for delete to anon using (true);

-- Last skjemaet på nytt i API-et, så nye kolonner virker med en gang
notify pgrst, 'reload schema';
