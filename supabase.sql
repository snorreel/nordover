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

-- Last skjemaet på nytt i API-et, så nye kolonner virker med en gang
notify pgrst, 'reload schema';
