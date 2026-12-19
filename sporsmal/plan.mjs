// Viser hvilke spørsmål som kommer i de neste firetimersbolkene.
// Kjør: node sporsmal/plan.mjs [antall bolker, standard 12]
//
// Slik velges spørsmålene: døgnet deles i seks bolker på fire timer (norsk tid: 00, 04, 08, 12, 16, 20).
// Hver bolk har et nummer som teller oppover fra 1. januar 1970. Nummeret bestemmer hvilke spørsmål
// som brukes, så alle som spiller i samme bolk får de samme. Bunken stokkes én gang med et fast frø,
// og så tas de neste spørsmålene etter tur. Ingen spørsmål kommer igjen før hele bunken er brukt.
// Samme oppskrift kan brukes i index.html når databasen tas i bruk.
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const her = dirname(fileURLToPath(import.meta.url));
const db = JSON.parse(readFileSync(join(her, "database.json"), "utf8"));
const TIMER = 4, JUL = 3, VANLIGE = 2;

// Norsk tid, så bolkene starter ved midnatt i Norge og ikke i UTC
const osloOffset = d => {
  const s = d.toLocaleString("en-US", { timeZone: "Europe/Oslo", hour12: false });
  return (new Date(s + " UTC") - new Date(d.toLocaleString("en-US", { timeZone: "UTC", hour12: false }) + " UTC")) / 36e5;
};
const bolkNr = (d = new Date()) => Math.floor((d.getTime() / 36e5 + osloOffset(d)) / TIMER);

function stokk(a, frø) {
  let f = frø; const r = () => (f = (f * 16807) % 2147483647) / 2147483647;
  a = [...a];
  for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(r() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; }
  return a;
}
// Bunken stokkes på nytt hver gang den er brukt opp, med runden som frø
function trekk(liste, n, bolk, salt) {
  const per = Math.floor(liste.length / n), runde = Math.floor(bolk / per), plass = bolk % per;
  return stokk(liste, runde * 7919 + salt).slice(plass * n, plass * n + n);
}

const jul = db.sporsmal.filter(q => q.jul), vanlige = db.sporsmal.filter(q => !q.jul);
const antall = Math.max(1, +process.argv[2] || 12), start = bolkNr();
console.log(`${db.antall.totalt} spørsmål i databasen. Julebunken varer ${Math.floor(jul.length / JUL)} bolker, den vanlige ${Math.floor(vanlige.length / VANLIGE)} bolker.\n`);
for (let b = start; b < start + antall; b++) {
  const fra = new Date((b * TIMER - osloOffset(new Date())) * 36e5);
  const når = fra.toLocaleString("nb-NO", { timeZone: "Europe/Oslo", weekday: "short", day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" });
  console.log(`Bolk ${b} (${når}):`);
  [...trekk(jul, JUL, b, 17), ...trekk(vanlige, VANLIGE, b, 118)].forEach(q => console.log(`   ${q.jul ? "🎄" : "  "} ${q.tekst}`));
}
