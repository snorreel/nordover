# Nordover!

Et norsk ordspill til jul for familie og venner. Dere får fem «Nevn en …»-spørsmål og 30 sekunder på hvert. Jo sjeldnere svaret er, jo flere reinsdyr får julenissen foran sleden. Spannet drar fra Drøbak mot Nordpolen, og rampenissen dukker opp når svaret er feil.

Hver fjerde time (klokka 00, 04, 08, 12, 16 og 20) kommer en ny runde med spørsmål, og alle som spiller i samme runde får de samme spørsmålene.

## Spill

- På nett for alle, uten konto: https://snorreel.github.io/nordover/
- På claude.ai: https://claude.ai/artifact/J9X8ZabR7osuXfpQetxd1v (har sin egen delte toppliste, atskilt fra den åpne utgaven)
- Lokalt: last ned `index.html` og åpne den i en nettleser. Da lagres resultatene bare i den nettleseren.

## Endre spillet

Alt innhold (spørsmål, svar, rangering, regler og tekster) ligger i `KONFIG` øverst i skriptet i `index.html`. Det meste kan også endres med «Rediger» i spillets meny.

## Hvordan endringer lagres

Siden på claude.ai og `index.html` i dette repoet skal alltid være like. Hver gang siden endres, legges den nye utgaven inn her som en commit på `main`. Se `CLAUDE.md`.

## Felles toppliste med Supabase

Den åpne utgaven deler toppliste gjennom en gratis Supabase-database, og det er satt opp. Slik gjør du det på nytt, for eksempel med et nytt prosjekt:

1. Lag et prosjekt på supabase.com.
2. Åpne **SQL Editor**, lim inn hele `supabase.sql` og trykk **Run**.
3. Har dere kjørt `supabase.sql` før, kjør den én gang til. Den legger til kolonnen for rundene og lar resten stå.
4. Fyll inn prosjektets URL og den offentlige nøkkelen (publishable/anon) i `KONFIG.supabase` i `index.html`. Bruk aldri secret- eller service_role-nøkkelen.

Står feltene tomme, lagres topplista bare på hver enhet. På claude.ai brukes sidens egen database, så det er to separate lister. Gratisprosjekter på Supabase settes på pause etter en uke uten bruk og må da startes igjen i Supabase.
