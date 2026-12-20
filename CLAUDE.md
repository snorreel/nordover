# Nordover!

Spillet er én selvstendig fil, `index.html`, uten avhengigheter. Norsk bokmål, vennlig tone som sier «dere» til spillerne.

## Repoet og claude.ai-siden skal alltid være like

Spillet ligger også som en artifact på claude.ai:
https://claude.ai/artifact/J9X8ZabR7osuXfpQetxd1v

Den åpne utgaven ligger på GitHub Pages, https://snorreel.github.io/nordover/, og bygges fra `index.html` på `main`.

Eieren vil at alle endringer skal lagres i dette repoet. Derfor:

1. Gjør endringen i `index.html` i repoet.
2. Publiser den samme filen til artifacten (`publish_files` med `index.html`, eller `edit_version`).
3. Commit og push `index.html` til `main` med en kort norsk melding som sier hva som ble endret. Ingen pull request.

Hvis artifacten er endret utenfor repoet (for eksempel i appen), les den med `read_artifact` først og legg den inn i repoet før du gjør nye endringer, så ingenting går tapt.

## Felles toppliste (Supabase)

Utenfor claude.ai bruker spillet Supabase-prosjektet `jqsvaqrkwqqsrgnsgdjl` (tabellen `spillere`, oppsett i `supabase.sql`). URL og den offentlige nøkkelen står i `KONFIG.supabase`. Den hemmelige nøkkelen skal aldri inn i repoet. På claude.ai brukes sidens egen database.

## Regler fra eieren

- Temaet er reinsdyr og julenissen som kommer nærmere Nordpolen. Ikke dykking.
- Premien er flere reinsdyr foran sleden, ikke poeng.
- Spillet skal aldri skrive hva det beste svaret («full pott») er.
- Rampenissen vises ved feil svar og når tiden går ut.
- Minst 30 sekunder tenketid per spørsmål.
- Små skrivefeil skal godtas.
- Topplista viser ulike spillere.
- En duell teller på Rekord og Totalt, som en vanlig tur.
