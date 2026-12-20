-- Felles toppliste for Nordover!
-- Kjør hele filen én gang i Supabase: SQL Editor → New query → lim inn → Run.
-- Alle kan lese lista. Skriving går bare gjennom funksjonene nederst (lagre_spiller, slett_spiller, skriv_duell),
-- som krever enhetens hemmelige nøkkel. Da kan bare enheten som laget en rad, endre eller slette den.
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
-- Bare lesing direkte. Skriving går gjennom funksjonene nederst
revoke insert, update, delete, truncate, references, trigger on public.spillere from anon, authenticated;
grant select on public.spillere to anon;

drop policy if exists "alle kan lese" on public.spillere;
drop policy if exists "alle kan legge til" on public.spillere;
drop policy if exists "alle kan oppdatere" on public.spillere;
drop policy if exists "alle kan fjerne" on public.spillere;
create policy "alle kan lese" on public.spillere for select to anon using (true);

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

-- Gamle dueller ryddes nå i skriv_duell (under), sammen med nøklene deres
drop trigger if exists dueller_rydd on public.dueller;
drop function if exists public.dueller_rydd();

alter table public.dueller enable row level security;
-- Bare lesing direkte. Skriving går gjennom funksjonene nederst
revoke insert, update, delete, truncate, references, trigger on public.dueller from anon, authenticated;
grant select on public.dueller to anon;

drop policy if exists "alle kan lese" on public.dueller;
drop policy if exists "alle kan legge til" on public.dueller;
drop policy if exists "alle kan oppdatere" on public.dueller;
drop policy if exists "alle kan fjerne" on public.dueller;
create policy "alle kan lese" on public.dueller for select to anon using (true);

-- ── Nøkler: bare enheten som laget en rad, kan endre eller slette den ──
-- Hver enhet lager en tilfeldig, hemmelig nøkkel og sender den med når den skriver. Her lagres bare
-- et hash av nøkkelen. Første gang en rad skrives, får den nøkkelen til den som skrev. Rader fra før
-- nøklene kom, får nøkkelen til den første enheten som skriver dem etterpå (spillet gjør det av seg selv).
-- Tabellen kan ikke leses eller endres utenfra; bare funksjonene under bruker den.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.nokler (
  tabell text not null check (tabell in ('spillere','dueller')),
  id     text not null,
  hash   text not null,
  laget  timestamptz not null default now(),
  primary key (tabell, id)
);
alter table public.nokler enable row level security;
revoke all on public.nokler from anon, authenticated;

create or replace function public.nokkel_hash(p_nokkel text) returns text
language plpgsql immutable set search_path = public, extensions as $$
begin
  if p_nokkel is null or char_length(p_nokkel) not between 20 and 100 then
    raise exception 'ugyldig nøkkel' using errcode = '42501';
  end if;
  return encode(extensions.digest(p_nokkel, 'sha256'), 'hex');
end $$;

-- Gir raden nøkkelen hvis den ikke har en ennå (bare når p_lag er sann), og stopper hvis nøkkelen ikke stemmer
create or replace function public.sjekk_nokkel(p_tabell text, p_id text, p_nokkel text, p_lag boolean) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare h text := public.nokkel_hash(p_nokkel);
begin
  if p_lag then
    insert into public.nokler (tabell, id, hash) values (p_tabell, p_id, h) on conflict (tabell, id) do nothing;
  end if;
  if not exists (select 1 from public.nokler where tabell = p_tabell and id = p_id and hash = h) then
    raise exception 'feil nøkkel' using errcode = '42501';
  end if;
end $$;

create or replace function public.lagre_spiller(spiller jsonb, nokkel text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare v public.spillere := jsonb_populate_record(null::public.spillere, spiller);
begin
  if v.id is null then raise exception 'mangler id' using errcode = '22023'; end if;
  perform public.sjekk_nokkel('spillere', v.id, nokkel, true);
  insert into public.spillere as s (id, navn, farge, antall, best, "sum", rad, sist, dagens, runde, ver)
  values (v.id, v.navn, coalesce(v.farge, 0), coalesce(v.antall, 0), coalesce(v.best, 0), coalesce(v."sum", 0),
          coalesce(v.rad, 0), coalesce(v.sist, 0), coalesce(v.dagens, 0), coalesce(v.runde, 0), coalesce(v.ver, 3))
  on conflict (id) do update set navn = excluded.navn, farge = excluded.farge, antall = excluded.antall,
    best = excluded.best, "sum" = excluded."sum", rad = excluded.rad, sist = excluded.sist,
    dagens = excluded.dagens, runde = excluded.runde, ver = excluded.ver;
end $$;

create or replace function public.slett_spiller(spiller_id text, nokkel text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform public.sjekk_nokkel('spillere', spiller_id, nokkel, false);
  delete from public.spillere where id = spiller_id;
  delete from public.nokler where tabell = 'spillere' and id = spiller_id;
end $$;

create or replace function public.skriv_duell(duell jsonb, nokkel text) returns void
language plpgsql security definer set search_path = public, extensions as $$
declare v public.dueller := jsonb_populate_record(null::public.dueller, duell);
        h text := public.nokkel_hash(nokkel);
begin
  if v.id is null then raise exception 'mangler id' using errcode = '22023'; end if;
  -- Rydd dueller som ikke er rørt på et døgn, og nøklene deres
  delete from public.dueller where sett < now() - interval '1 day';
  delete from public.nokler n where n.tabell = 'dueller' and not exists (select 1 from public.dueller d where d.id = n.id);
  -- Har den som hadde plassen, forlatt duellen, kan en annen ta den
  if exists (select 1 from public.dueller where id = v.id and ute) then
    delete from public.nokler where tabell = 'dueller' and id = v.id and hash <> h;
  end if;
  perform public.sjekk_nokkel('dueller', v.id, nokkel, true);
  insert into public.dueller as d (id, kode, plass, spiller, navn, farge, oppsett, svar, puls, ute)
  values (v.id, v.kode, v.plass, v.spiller, v.navn, coalesce(v.farge, 0), v.oppsett, coalesce(v.svar, '[]'::jsonb),
          coalesce(v.puls, 0), coalesce(v.ute, false))
  on conflict (id) do update set kode = excluded.kode, plass = excluded.plass, spiller = excluded.spiller,
    navn = excluded.navn, farge = excluded.farge, oppsett = excluded.oppsett, svar = excluded.svar,
    puls = excluded.puls, ute = excluded.ute;
end $$;

revoke all on function public.nokkel_hash(text) from public, anon, authenticated;
revoke all on function public.sjekk_nokkel(text, text, text, boolean) from public, anon, authenticated;
revoke all on function public.lagre_spiller(jsonb, text) from public;
revoke all on function public.slett_spiller(text, text) from public;
revoke all on function public.skriv_duell(jsonb, text) from public;
grant execute on function public.lagre_spiller(jsonb, text) to anon;
grant execute on function public.slett_spiller(text, text) to anon;
grant execute on function public.skriv_duell(jsonb, text) to anon;

-- Last skjemaet på nytt i API-et, så nye kolonner virker med en gang
notify pgrst, 'reload schema';
