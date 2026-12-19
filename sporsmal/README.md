# Spørsmålsbanken

Her ligger alle spørsmålene som etter hvert skal brukes i Nordover!. Målet er at det skal komme nye spørsmål hver fjerde time.

## Filene

- `kilder/*.txt` er selve spørsmålene, sortert etter tema. Det er her dere legger til og retter.
- `database.json` bygges fra tekstfilene. Ikke rediger den for hånd.
- `bygg.mjs` sjekker spørsmålene og bygger `database.json`.
- `plan.mjs` viser hvilke spørsmål fra databasen som kommer i de neste firetimersbolkene.
- `til-spillet.mjs` legger spørsmålene inn i `index.html`.

## Slik skriver dere et spørsmål

```
? Nevn noe som er kaldt [jul]
1: Is, Snø
2: Kjøleskap, Fryser, Iskrem
...
10: Kaldfront, Kald krig
```

- Linjen med `?` er spørsmålet. Skriv `[jul]` på slutten hvis det handler om jul og vinter.
- Så kommer nøyaktig ti linjer, én per trinn. Trinn 1 er svarene alle kommer på (1 reinsdyr), trinn 10 er dem nesten ingen tenker på (10 reinsdyr).
- Komma mellom svarene. Skråstrek mellom ulike skrivemåter av samme svar: `Ole Brumm/Brumm`.
- Linjer som starter med `#` er kommentarer.

Formatet er det samme som `KONFIG.sporsmal` i `index.html`, så spørsmålene kan flyttes rett inn i spillet.

## Sjekk og bygg

```bash
node sporsmal/bygg.mjs
```

Skriptet stopper og sier fra hvis et spørsmål mangler trinn, hvis samme svar står to ganger i ett spørsmål (med samme regler for skrivemåte som spillet), eller hvis spørsmålet allerede finnes i databasen eller i `index.html`.

## Nye spørsmål hver fjerde time

```bash
node sporsmal/plan.mjs 12
```

Døgnet deles i seks bolker på fire timer, norsk tid (00, 04, 08, 12, 16 og 20). Hver bolk får tre julespørsmål og to vanlige, slik som en tur i spillet i dag. Bolkens nummer bestemmer spørsmålene, så alle som spiller samtidig får de samme. Ingen spørsmål kommer igjen før hele bunken er brukt.

Med 117 nye spørsmål (45 jul og vinter, 72 vanlige) varer julebunken i 15 bolker, omtrent to og et halvt døgn, og den vanlige i 36 bolker, seks døgn. Legger vi til de 35 som alt ligger i spillet, blir det 152 spørsmål. Julebunken er den som går tom først, så det er lurest å skrive flere julespørsmål.

## Inn i spillet

```bash
node sporsmal/bygg.mjs && node sporsmal/til-spillet.mjs
```

Spørsmålene legges inn i `KONFIG.sporsmal` i `index.html`, mellom to merkelinjer etter de 35 som lå i spillet fra før. Alt mellom merkene skrives på nytt hver gang, så rett i `kilder/` og ikke i `index.html`. Hvert spørsmål har en fast id (`b-…`). Har noen lagret egne endringer med «Rediger», får de likevel de nye spørsmålene, mens spørsmål de har slettet, ikke kommer tilbake.

Etterpå publiseres `index.html` til siden på claude.ai og pushes til `main`, som vanlig (se `CLAUDE.md`).

Spillet velger selv spørsmål med samme oppskrift som `plan.mjs`, men fra alle spørsmålene i spillet, også de 35 gamle. Derfor viser `plan.mjs` ikke nøyaktig de samme spørsmålene som spillet. Hvor mange timer det skal gå mellom hver runde, står i `KONFIG.regler.nyeHver`.
