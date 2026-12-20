# Nordover!

Et norsk ordspill til jul for familie og venner. Dere får fem «Nevn en …»-spørsmål og 30 sekunder på hvert. Jo sjeldnere svaret er, jo flere reinsdyr får julenissen foran sleden. Spannet drar fra Drøbak mot Nordpolen, og rampenissen dukker opp når svaret er feil.

Hver fjerde time (klokka 00, 04, 08, 12, 16 og 20) kommer en ny runde med spørsmål, og alle som spiller i samme runde får de samme spørsmålene.

## Spill

- På nett for alle, uten konto: https://snorreel.github.io/nordover/
- På claude.ai: https://claude.ai/artifact/J9X8ZabR7osuXfpQetxd1v (har sin egen delte toppliste, atskilt fra den åpne utgaven)
- Lokalt: last ned `index.html` og åpne den i en nettleser. Da lagres resultatene bare i den nettleseren.

## Spill mot en venn (duell)

I den åpne utgaven kan to spillere spille mot hverandre med «Spill mot en venn» på forsiden. Den ene lager en duell og får en kode på fire tegn. Den andre skriver inn koden. Begge får de samme spørsmålene, og spannet med flest reinsdyr vinner. Duellen bruker aldri spørsmålene i rundens tur.

- Duellen lagres på enheten, så den fortsetter hvis siden lastes på nytt (i opptil én time).
- Har den andre ikke vært med på en stund, kan dere fortsette alene. Dere vinner bare hvis den andre har forlatt duellen, har vært borte i over to minutter, eller hvis dere velger «Avslutt duellen».
- Duellen finnes ikke på claude.ai. Den trenger tabellen `dueller` i Supabase, som lages av `supabase.sql`. Er prosjektet satt opp før duellen kom, må `supabase.sql` kjøres én gang til.

## Endre spillet

Alt innhold (spørsmål, svar, rangering, regler og tekster) ligger i `KONFIG` øverst i skriptet i `index.html`. Det meste kan også endres med «Rediger» i spillets meny.

Hvert spørsmål har en fast `id` som aldri skal endres. Nye spørsmål legges til nederst i spørsmålsbanken.

## Selvtest

Legg til `?selvtest` i adressen (for eksempel `index.html?selvtest`) for å sjekke spillet etter en endring. Den sjekker spørsmålsbanken (faste og unike id-er, ti trinn, at hver skrivemåte gjenkjennes på sitt eget trinn), at «Mente dere …?» alltid kan velges, og at rundene gir de samme spørsmålene som før. Resultatet står i nettleserens konsoll og i en kort melding nederst. Uten `?selvtest` kjører ingenting av dette, og spillerne ser ingen forskjell.

Har dere lagt til spørsmål med vilje, får rundene andre spørsmål, og selvtesten sier fra om det. Oppdater da kontrollverdiene i `KONTROLL` i `index.html`.

## Hvordan endringer lagres

Siden på claude.ai og `index.html` i dette repoet skal alltid være like. Hver gang siden endres, legges den nye utgaven inn her som en commit på `main`. Se `CLAUDE.md`.

## Felles toppliste med Supabase

Den åpne utgaven deler toppliste gjennom en gratis Supabase-database, og det er satt opp. Slik gjør du det på nytt, for eksempel med et nytt prosjekt:

1. Lag et prosjekt på supabase.com.
2. Åpne **SQL Editor**, lim inn hele `supabase.sql` og trykk **Run**.
3. Har dere kjørt `supabase.sql` før, kjør den én gang til. Den legger til kolonnen for rundene og lar resten stå.
4. Fyll inn prosjektets URL og den offentlige nøkkelen (publishable/anon) i `KONFIG.supabase` i `index.html`. Bruk aldri secret- eller service_role-nøkkelen.

Alle kan lese topplista, men bare enheten som laget en spiller (eller en plass i en duell), kan endre eller slette den. Hver enhet har en hemmelig, tilfeldig nøkkel som sendes med når den skriver, og databasen tar bare imot skriving gjennom funksjonene i `supabase.sql`. Mister en enhet det den har lagret, mister den også spilleren sin.

Står feltene tomme, lagres topplista bare på hver enhet. På claude.ai brukes sidens egen database, så det er to separate lister. Gratisprosjekter på Supabase settes på pause etter en uke uten bruk og må da startes igjen i Supabase.
