// The report gate (L76, custody 1060). REPORT = OURS × TAUGHT × SHOWN × READ × ORDER × BALANCE. One zero holds it.
// Run: node scripts/report-balance-gate.mjs report.html   (reports themselves stay out of this repository)
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
const ORDER = ['ours', 'taught', 'shown', 'read'];
const words = (html) => html.replace(/<style[\s\S]*?<\/style>/g, ' ').replace(/<[^>]+>/g, ' ').split(/\s+/).filter(Boolean).length;
export function reportGate(html) {
  const zeros = [];
  const subjects = [...html.matchAll(/<section\b[^>]*>([\s\S]*?)<\/section>/g)].map((m) => m[1]).filter((s) => /data-part=/.test(s));
  if (!subjects.length) zeros.push('OURS: no subject has our world in it');
  subjects.forEach((s, i) => {
    const got = [...s.matchAll(/data-part="(\w+)"/g)].map((m) => m[1]), n = `subject ${i + 1}`;
    for (const p of ORDER) if (!got.includes(p)) zeros.push(`${p.toUpperCase()}: missing in ${n}`);
    if (ORDER.every((p) => got.includes(p)) && got.join() !== ORDER.join()) zeros.push(`ORDER: ${n} must go our world, what Earth teaches, the evidence, where to read it`);
    const read = s.split('data-part="read"')[1] || '';
    if (got.includes('read') && !/href="https:\/\//.test(read)) zeros.push(`READ: ${n} has nothing the reader can open`);
  });
  const about = [...html.matchAll(/<div data-who="doctor">([\s\S]*?)<\/div>/g)].reduce((n, m) => n + words(m[1]), 0), all = words(html);
  const share = all ? about / all : 1;
  if (!about) zeros.push('BALANCE: the writer never says who they are');
  else if (share > 0.05) zeros.push(`BALANCE: ${Math.round(share * 100)}% of the words are about the writer; 5% is the most`);
  return { result: zeros.length ? 'HOLD' : 'PASS', zeros, subjects: subjects.length, words_about_writer: about, words: all };
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const r = reportGate(readFileSync(process.argv[2], 'utf8')); console.log(JSON.stringify(r, null, 1)); process.exit(r.result === 'PASS' ? 0 : 1);
}
