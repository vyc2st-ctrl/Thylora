// The World Paper (custody 1061). PASS = STAMP × HOUSE × VOICE × KEY × PROOF × SUBJECT × MOMENT × PURPOSE × THREAD × TRUTH × READ × EYES.
// Twelve small equations. Each is 1 or 0, and one 0 holds the paper. Papers and pictures themselves stay out of this repository.
import { createHash } from 'node:crypto';
import { reportGate } from '../../../scripts/report-balance-gate.mjs';
export const TWELVE = [
  ['STAMP', 'T = E × A × S × P', 'Earth time, EdereAirah time, the serial and the page number are printed on it.'],
  ['HOUSE', 'H = M × W × C × B', 'Our mark, our world, our city, and the city on Earth it mirrors.'],
  ['VOICE', 'V = N × J × S', 'The one talking gives a name, a job, and says they are simulated.'],
  ['KEY', 'K = F × L × Y', 'Who it is for, the last thing between them, and why it is coming to them now.'],
  ['PROOF', 'P = O × T × E × R', 'Our world, what is taught, the evidence, and where to open it. A letter starts from a real story of his.'],
  ['SUBJECT', 'S = 1 when still = page', 'The still shows the very thing the page is talking about.'],
  ['MOMENT', 'M = N × J × D × B × A × C', 'A named person with a job is doing something. We know what came before and after, and nobody is posing.'],
  ['PURPOSE', 'U = u₁ × u₂ × … × uₙ', 'Everything in the still has its own job.'],
  ['THREAD', 'L = r ÷ n', 'Start at the subject and follow the threads. Everything in the still can be reached.'],
  ['TRUTH', 'R = M × G × W × Y', 'Everything has a maker and an age, acted parts are marked, and a real person said yes.'],
  ['READ', 'C = (b + 0.05) ÷ (i + 0.05)', 'The words can be read over the darkest and the lightest spot the still could have. Seven or more.'],
  ['EYES', 'Y = y₁ × y₂', 'Two people who did not make it looked at this exact file.'],
];
const has = (v) => (Array.isArray(v) ? v.length > 0 : String(v ?? '').trim().length > 1);
const EMPTY = /^(decor(ation)?|background|filler|detail|atmosphere|mood|looks? (nice|good|cool)|for (looks|show|effect)|n\/?a|none|unknown|tbd)\b/i;
const strip = (h) => h.replace(/<style[\s\S]*?<\/style>/g, ' ').replace(/<[^>]+>/g, ' ').replace(/&nbsp;/g, ' ').replace(/\s+/g, ' ');
const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
const light = (c) => { const [r, g, b] = c.map((v) => (v /= 255) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
/** The worst contrast any picture at all could leave, because it tries a black spot and a white spot under the veil. */
export function worstContrast(ink, veil) {
  const i = light(rgb(ink)), v = rgb(veil.color);
  return Math.min(...[0, 255].map((px) => { const b = light(v.map((c) => c * veil.alpha + px * (1 - veil.alpha))); return (Math.max(b, i) + 0.05) / (Math.min(b, i) + 0.05); }));
}
/** What cannot be reached from the subject by threads that say why. */
export function loose(still) {
  const names = still.objects.map((o) => o.name), near = {};
  for (const o of still.objects) for (const l of o.links || []) if (has(l.why) && !EMPTY.test(l.why) && l.to !== o.name && (l.to === 'subject' || names.includes(l.to))) { (near[o.name] ||= []).push(l.to); (near[l.to] ||= []).push(o.name); }
  const seen = new Set(['subject']), next = ['subject'];
  while (next.length) for (const n of near[next.pop()] || []) if (!seen.has(n)) { seen.add(n); next.push(n); }
  return names.filter((n) => !seen.has(n));
}
export const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
export function paperGate(p, html, fileSha) {
  const text = strip(html), shown = (v) => has(v) && text.includes(String(v)), zeros = [], z = (k, why) => zeros.push([k, why]);
  const stills = Object.values(p.stills || {}), pages = p.pages || [];
  const need = (k, o, list) => { for (const [f, why] of list) if (!has(o?.[f])) z(k, why); };
  for (const [f, w] of [['earth_time', 'Earth time'], ['ea_time', 'EdereAirah time'], ['serial', 'the serial']]) if (!shown(p[f])) z('STAMP', `${w} is not printed`);
  pages.forEach((_, i) => { if (!text.includes(`Page ${i + 1} of ${pages.length}`)) z('STAMP', `page ${i + 1} has no number`); });
  for (const w of ['EdereAirah', p.house?.city, p.house?.mirror]) if (!shown(w)) z('HOUSE', `${w || 'a place name'} is not printed`);
  if (!/data-mark=/.test(html)) z('HOUSE', 'our mark is missing');
  if (!shown(p.voice?.who) || !shown(p.voice?.job)) z('VOICE', 'the one talking does not give a name and a job');
  const said = (text.match(/simulat/gi) || []).length;
  if (!said) z('VOICE', 'it does not say they are simulated');
  if (said > 1) z('VOICE', `it says simulated ${said} times. Once is honest, more is selling`);
  if (p.kind === 'report' && p.acted_by !== undefined && (!shown(p.acted_by) || p.acted_by === p.voice?.who)) z('VOICE', 'the story needs its own teller, by name');
  need('KEY', p.key, [['for', 'nobody is named as the reader'], ['last', 'the last thing between them was not read'], ['why', 'no reason it is coming to them now']]);
  if (p.kind === 'report') { const r = reportGate(html); r.zeros.forEach((q) => z('PROOF', q)); } else if (!has(p.story)) z('PROOF', 'no real story of his is behind it');
  if (!pages.length || !stills.length) for (const k of ['SUBJECT', 'MOMENT', 'PURPOSE', 'THREAD', 'TRUTH']) z(k, 'there is no still of our world');
  pages.forEach((g, i) => { const s = p.stills?.[g.still]; if (!s) z('SUBJECT', `page ${i + 1} is blank`); else if (!has(g.subject) || s.subject !== g.subject) z('SUBJECT', `page ${i + 1} is about ${g.subject}, the still is about ${s.subject}`); if (s && !html.includes(`data-still="${g.still}"`)) z('SUBJECT', `page ${i + 1} never prints its still`); });
  for (const s of stills) {
    need('MOMENT', s.moment, [['place', 'no place in our world'], ['light', 'nobody said what the light is doing'], ['person', 'nobody is named'], ['job', 'the person has no job'], ['doing', 'nobody is doing anything'], ['before', 'nothing happened before it'], ['after', 'nothing happens after it'], ['hour', 'no hour']]);
    if (s.posed !== false) z('MOMENT', 'nobody checked if they are posing');
    const obj = s.objects || [], jobs = obj.map((o) => String(o.job ?? '').trim().toLowerCase());
    if (obj.length < 3) z('PURPOSE', 'fewer than three things are listed');
    obj.forEach((o, i) => { if (!has(o.job) || EMPTY.test(o.job) || jobs.indexOf(jobs[i]) !== i) z('PURPOSE', `${o.name} has no job of its own`); if (!has(o.maker) || !has(o.age)) z('TRUTH', `${o.name} has no maker or no age`); });
    loose(s).forEach((n) => z('THREAD', `${n} is not tied to anything`));
    if (new Set(obj.map((o) => o.name)).size !== obj.length) z('THREAD', 'two things have the same name');
    for (const o of s.wrong || []) z('TRUTH', o);
    if (s.real_person !== false && !has(s.real_person?.yes)) z('TRUTH', 'a real person is in it with no yes in writing');
    if (s.acted !== false && !/data-band="our-telling"/.test(html)) z('TRUTH', 'the acted part is not marked');
  }
  const worst = p.inks?.length && p.veil ? Math.min(...p.inks.map((i) => worstContrast(i, p.veil))) : 0;
  if (p.open !== undefined && !(p.open >= 0.3 && p.open <= 0.6)) z('READ', 'an open still needs three to six tenths of the page');
  if (p.kind === 'report' && p.open === undefined && p.veil?.alpha > 0.7) z('READ', 'the still is too faded to see into');
  if (!(worst >= 7)) z('READ', `the worst spot is ${worst.toFixed(1)} to 1, and it needs 7`);
  const eyes = new Set((p.eyes || []).filter((e) => has(e.who) && has(e.saw) && fileSha && e.sha256 === fileSha && e.who.toLowerCase() !== String(p.maker).toLowerCase()).map((e) => e.who.toLowerCase()));
  if (eyes.size < 2) z('EYES', `${eyes.size} of 2 people looked at this exact file`);
  const ones = Object.fromEntries(TWELVE.map(([k]) => [k, zeros.some(([q]) => q === k) ? 0 : 1]));
  return { result: zeros.length ? 'HOLD' : 'PASS', count: Object.values(ones).reduce((a, b) => a + b, 0), ones, worst_contrast: Number(worst.toFixed(2)), zeros: zeros.map(([k, w]) => `${k}: ${w}`) };
}
const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const MARK = (c = '#175cd3') => '<svg data-mark="EI" viewBox="0 0 48 48" width="34" height="34"><circle cx="24" cy="24" r="22" fill="none" stroke="#175cd3" stroke-width="2.4"/><text x="24" y="31" text-anchor="middle" font-family="Liberation Serif,Georgia,serif" font-size="20" fill="#175cd3">E<tspan font-size="12" dy="4">V</tspan></text></svg>'.replaceAll('#175cd3', c);
const deep = (v, a) => `rgba(${rgb(v.color).join(',')},${a})`;
/** open: that much of the page from the top shows the still nearly bare, so the reader can see into it. The words start under it, on the full veil. */
const openCss = (p, h) => { const c = p.veil, at = p.open * 100; return `.veil{opacity:1;background:linear-gradient(${deep(c, c.alpha)} 0,${deep(c, c.alpha)} .92in,${deep(c, 0)} 1.35in,${deep(c, 0)} ${at - 9}%,${deep(c, c.alpha)} ${at}%)}.main{padding-top:${(p.open * h - 0.98).toFixed(2)}in}`; };
/** Every page carries its own still under a veil, with the stamp, house, serial and page number on it. wide: 11 by 8.5. */
export function paperHtml(p, bodies, stillSrc) {
  const [w, h] = p.wide ? [11, 8.5] : [8.5, 11];
  const css = `@page{size:${w}in ${h}in;margin:0}*{box-sizing:border-box}body{margin:0;color:${p.inks[0]};font:11.4pt/1.42 "Liberation Serif",Georgia,serif}.sheet{position:relative;width:${w}in;height:${h}in;overflow:hidden;break-after:page;padding:.42in .6in .4in;display:flex;flex-direction:column}.sheet:last-child{break-after:auto}.still{position:absolute;inset:0;width:100%;height:100%;object-fit:cover}.veil{position:absolute;inset:0;background:${p.veil.color};opacity:${p.veil.alpha}}.on{position:relative;flex:1;display:flex;flex-direction:column;min-height:0}.top{display:flex;gap:.14in;align-items:center;border-bottom:1.3pt solid ${p.inks[0]};padding-bottom:.08in;font:8.6pt/1.4 "Liberation Sans",Arial,sans-serif}.top b{font-size:10.5pt}.top div:last-child{margin-left:auto;text-align:right}.main{flex:1;min-height:0}.foot{display:flex;justify-content:space-between;gap:.2in;border-top:.7pt solid ${p.inks[0]};padding-top:.06in;font:8pt "Liberation Mono",Courier,monospace}`;
  const pages = p.pages.map((g, i) => `<div class="sheet"><img class="still" data-still="${esc(g.still)}" src="${esc(stillSrc[g.still])}" alt="${esc(p.stills[g.still]?.says)}"><div class="veil"></div><div class="on"><div class="top">${MARK(p.mark)}<div><b>${esc(p.house.office)}</b><br>${esc(p.house.street)}, ${esc(p.house.city)}, ${esc(p.house.state)}, EdereAirah · Earth mirror: ${esc(p.house.mirror)}</div><div>${esc(p.ea_time)}<br>${esc(p.earth_time)}</div></div><div class="main">${bodies[i]}</div><div class="foot"><span>${esc(p.serial)} · Edition ${esc(p.edition)}</span><span>${(p.tags || []).map(esc).join(' · ')}</span><span>Page ${i + 1} of ${p.pages.length}</span></div></div></div>`).join('');
  return `<!doctype html><html lang="en"><meta charset="utf-8"><title>${esc(p.title)}</title><style>${css}${p.open ? openCss(p, h) : ''}${p.css || ''}</style><body>${pages}</body></html>`;
}
/** The same paper as an email. Mail apps drop pictures behind words, so the still sits on top, whole, and the words go under it on our cream. */
export function emailHtml(p, body, stillUrl) {
  const still = p.stills[p.pages[0].still], line = 'font:13px/1.5 Arial,sans-serif;padding:12px 22px';
  return `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>${esc(p.title)}</title><body style="margin:0;background:${p.veil.color};color:${p.inks[0]}"><table role="presentation" align="center" width="100%" style="max-width:640px;border-collapse:collapse"><tr><td style="${line}"><b data-mark="EI" style="color:#175cd3;font-size:20px">E<sub>V</sub></b> &nbsp;<b>${esc(p.house.office)}</b><br>${esc(p.house.street)}, ${esc(p.house.city)}, ${esc(p.house.state)}, EdereAirah. Earth mirror: ${esc(p.house.mirror)}<br>${esc(p.ea_time)}<br>${esc(p.earth_time)}</td></tr><tr><td><img data-still="${esc(p.pages[0].still)}" src="${esc(stillUrl)}" alt="${esc(still?.says)}" width="640" style="display:block;width:100%;height:auto"></td></tr><tr><td style="font:17px/1.55 Georgia,serif;padding:18px 22px">${body}</td></tr><tr><td style="${line};border-top:1px solid ${p.inks[0]}">${esc(p.serial)} &middot; Edition ${esc(p.edition)} &middot; ${(p.tags || []).map(esc).join(' &middot; ')} &middot; Page 1 of 1</td></tr></table></body></html>`;
}
