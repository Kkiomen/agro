// node tools/catalog-diagrams/build.mjs - generuje SVG i polozenie odnosnikow.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
import { build } from './zawieszenie.mjs';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), s = build();
fs.writeFileSync(path.join(root, 'public/media/catalog/demo/kosiarka-zawieszenie.svg'), s.svg('Zawieszenie kosiarki dyskowej – rysunek rozstrzelony', 'Rysunek poglądowy – opracowanie własne'));
const rows = fs.readFileSync(path.join(root, 'tools/catalog-diagrams/kosiarka-zawieszenie.rows.txt'), 'utf8').trim().split(/\r?\n/).map((l) => l.split('|'));
const spots = s.spots(), data = rows.map(([number, drawing, name, quantity, note]) => ({ number, drawing, name, quantity: Number(quantity), note: note || null, spots: spots[number] }));
fs.writeFileSync(path.join(root, 'config/catalog/kosiarka-zawieszenie.json'), '[\n' + data.map((d) => '  ' + JSON.stringify(d)).join(',\n') + '\n]\n');
const have = Object.keys(s.spots()), miss = Array.from({ length: 57 }, (_, i) => String(i + 1)).filter((n) => !have.includes(n));
const L = s.labels, near = []; L.forEach((a, i) => L.slice(i + 1).forEach((b) => { const d = Math.hypot(a.l[0] - b.l[0], a.l[1] - b.l[1]); if (d < 72) near.push(`${a.num}/${b.num}:${Math.round(d)}`); }));
console.log(`odnosniki: ${L.length}, brak: ${miss.join(',') || '-'}, za blisko: ${near.join(' ') || '-'}`);
