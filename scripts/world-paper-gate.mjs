// Run: node scripts/world-paper-gate.mjs packet.json paper.html [paper.pdf]   PASS exits 0. HOLD names every zero and exits 1.
import { readFileSync } from 'node:fs';
import { paperGate, sha } from '../play/src/paper/paper.mjs';
const [packet, html, file] = process.argv.slice(2);
const r = paperGate(JSON.parse(readFileSync(packet, 'utf8')), readFileSync(html, 'utf8'), file && sha(readFileSync(file)));
console.log(JSON.stringify(r, null, 1)); process.exit(r.result === 'PASS' ? 0 : 1);
