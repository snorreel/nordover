// Bygger sporsmal/database.json fra tekstfilene i sporsmal/kilder/ og sjekker at alt er i orden.
// Kjør: node sporsmal/bygg.mjs
//
// Sjekker:
//  - hvert spørsmål har nøyaktig ti trinn med minst ett svar på hvert
//  - ingen svar står to ganger i samme spørsmål (samme normalisering som spillet bruker)
//  - ingen spørsmålstekst står to ganger, verken i databasen eller i index.html
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const her = dirname(fileURLToPath(import.meta.url));
const kilder = join(her, "kilder");

// Samme normalisering som i index.html, så «duplikat» betyr det samme her som i spillet
const norm = s => s.toLowerCase().replace(/[æä]/g, "ae").replace(/[øö]/g, "oe").replace(/å/g, "aa")
  .normalize("NFD").replace(/[^a-z0-9]/g, "");
const slug = s => norm(s.replace(/^Nevn\s+(en|ei|et|noe|to|tre)?\s*/i, "")).slice(0, 48);

const feil = [];
const sporsmal = [];

for (const fil of readdirSync(kilder).filter(f => f.endsWith(".txt")).sort()) {
  const kategori = fil.replace(/\.txt$/, "");
  const linjer = readFileSync(join(kilder, fil), "utf8").split("\n");
  let q = null;
  const ferdig = () => {
    if (!q) return;
    if (q.svar.length !== 10) feil.push(`${fil}:${q.linje}: «${q.tekst}» har ${q.svar.length} trinn, skal ha 10`);
    sporsmal.push(q);
    q = null;
  };
  linjer.forEach((rå, i) => {
    const l = rå.trim();
    if (!l || l.startsWith("#")) return;
    if (l.startsWith("?")) {
      ferdig();
      const jul = /\[jul\]\s*$/.test(l);
      const tekst = l.slice(1).replace(/\[jul\]\s*$/, "").trim();
      q = { id: slug(tekst), kategori, jul, tekst, svar: [], linje: i + 1 };
      return;
    }
    const m = l.match(/^(\d+):\s*(.*)$/);
    if (!m || !q) return feil.push(`${fil}:${i + 1}: forstår ikke linjen «${l}»`);
    if (+m[1] !== q.svar.length + 1) feil.push(`${fil}:${i + 1}: forventet trinn ${q.svar.length + 1}, fant ${m[1]}`);
    if (!m[2].trim()) feil.push(`${fil}:${i + 1}: trinn ${m[1]} er tomt`);
    q.svar.push(m[2].split(",").map(x => x.trim()).filter(Boolean).join(", "));
  });
  ferdig();
}

// Duplikate svar innen et spørsmål
for (const q of sporsmal) {
  const sett = new Map();
  q.svar.forEach((l, n) => l.split(",").forEach(x => x.split("/").map(norm).filter(Boolean).forEach(f => {
    if (sett.has(f) && sett.get(f).n !== n + 1 || sett.has(f) && sett.get(f).x !== x.trim())
      feil.push(`«${q.tekst}»: «${x.trim()}» (trinn ${n + 1}) finnes også som «${sett.get(f).x}» (trinn ${sett.get(f).n})`);
    else sett.set(f, { n: n + 1, x: x.trim() });
  })));
}

// Duplikate spørsmål, også mot dem som allerede ligger i spillet
// Spørsmålene som til-spillet.mjs har lagt inn mellom merkene, er databasen selv og telles ikke
const spillet = readFileSync(join(her, "..", "index.html"), "utf8").replace(/\n    \/\/ ── SPØRSMÅLSBANKEN ──[\s\S]*?\/\/ ── SPØRSMÅLSBANKEN SLUTT ──/, "");
const iSpillet = [...spillet.matchAll(/tekst: "([^"]+)", svar:/g)].map(m => m[1]);
const sett = new Map(iSpillet.map(t => [norm(t), "index.html"]));
const ider = new Set();
for (const q of sporsmal) {
  if (sett.has(norm(q.tekst))) feil.push(`«${q.tekst}» finnes allerede (${sett.get(norm(q.tekst))})`);
  sett.set(norm(q.tekst), q.kategori);
  let id = q.id, k = 2;
  while (ider.has(id)) id = `${q.id}${k++}`;
  ider.add(id); q.id = id;
}

if (feil.length) {
  console.error(feil.join("\n"));
  console.error(`\n${feil.length} feil. database.json er ikke oppdatert.`);
  process.exit(1);
}

const ut = {
  beskrivelse: "Spørsmålsbanken til Nordover! Bygges fra sporsmal/kilder/*.txt med «node sporsmal/bygg.mjs». Ikke rediger for hånd.",
  format: "svar er ti lister, én per trinn (1 = alle tenker på det, 10 = nesten ingen). Komma mellom svar, skråstrek mellom skrivemåter. Samme format som KONFIG.sporsmal i index.html.",
  antall: { totalt: sporsmal.length, jul: sporsmal.filter(q => q.jul).length, vanlige: sporsmal.filter(q => !q.jul).length },
  sporsmal: sporsmal.map(({ linje, ...q }) => q)
};
writeFileSync(join(her, "database.json"), JSON.stringify(ut, null, 1) + "\n");
console.log(`OK: ${ut.antall.totalt} spørsmål (${ut.antall.jul} jul og vinter, ${ut.antall.vanlige} vanlige).`);
