// Legger spørsmålene fra sporsmal/database.json inn i KONFIG.sporsmal i index.html.
// Kjør: node sporsmal/bygg.mjs && node sporsmal/til-spillet.mjs
//
// Spørsmålene havner mellom to merkelinjer etter spørsmålene som alt ligger i spillet.
// Alt mellom merkene skrives på nytt hver gang, så rett i kilder/*.txt og ikke i index.html.
// Hvert spørsmål får en fast id («b-…»), så spill som har lagret egne endringer også får de nye.
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const her = dirname(fileURLToPath(import.meta.url));
const filsti = join(her, "..", "index.html");
const db = JSON.parse(readFileSync(join(her, "database.json"), "utf8"));
let html = readFileSync(filsti, "utf8");

const START = "    // ── SPØRSMÅLSBANKEN ── fra sporsmal/database.json. Ikke rediger her: rett i sporsmal/kilder/ og kjør sporsmal/til-spillet.mjs\n";
const SLUTT = "    // ── SPØRSMÅLSBANKEN SLUTT ──\n";

const s = v => JSON.stringify(v);
const blokk = START + db.sporsmal.map(q =>
  `    { id: ${s("b-" + q.id)}, ${q.jul ? "jul: true, " : ""}tekst: ${s(q.tekst)}, svar: [\n${q.svar.map(l => "      " + s(l)).join(",\n")}] },\n`
).join("") + SLUTT;

if (html.includes(START)) {
  const a = html.indexOf(START), b = html.indexOf(SLUTT) + SLUTT.length;
  html = html.slice(0, a) + blokk + html.slice(b);
} else {
  // Første gang: rett før slutten av sporsmal-lista i KONFIG
  const a = html.indexOf("  sporsmal: [\n");
  const b = html.indexOf("\n  ]", a);
  if (a < 0 || b < 0) throw Error("Fant ikke KONFIG.sporsmal i index.html");
  html = html.slice(0, b) + ",\n" + blokk.replace(/,\n    \/\/ ── SPØRSMÅLSBANKEN SLUTT/, "\n    // ── SPØRSMÅLSBANKEN SLUTT").trimEnd() + html.slice(b);
}
// Siste spørsmål før sluttmerket skal ikke ha komma
html = html.replace(/\] \},\n(    \/\/ ── SPØRSMÅLSBANKEN SLUTT ──)/, "] }\n$1");
writeFileSync(filsti, html);
console.log(`La ${db.sporsmal.length} spørsmål fra databasen inn i index.html.`);
