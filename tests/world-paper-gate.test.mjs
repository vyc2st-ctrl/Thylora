import test from 'node:test';
import assert from 'node:assert/strict';
import { paperGate, paperHtml, emailHtml, worstContrast, loose, TWELVE } from '../play/src/paper/paper.mjs';
const H = 'a'.repeat(64);
const good = () => ({ kind: 'letter', title: 'A bell', serial: 'EI-PPR-0000', edition: 1, maker: 'Ana Reed', earth_time: 'December 29, 2026, 9:55 PM', ea_time: 'Day 158, 1:55 Solin', story: 'the bell he told us about', wide: true,
  house: { office: 'The Bell House', street: '1 Bell Street', city: 'MuusyMuur', state: 'Chesypyk', mirror: 'Baltimore, Maryland' }, voice: { who: 'Ana Reed', job: 'bell keeper' }, key: { for: 'the Chairman', last: 'he asked about bells', why: 'he asked' },
  pages: [{ subject: 'the bell', still: 'S1' }], inks: ['#14100a', '#081c44'], veil: { color: '#f6ebd6', alpha: 0.76 },
  stills: { S1: { subject: 'the bell', says: 'She rings it', posed: false, acted: true, real_person: false, moment: { person: 'Ana Reed', job: 'bell keeper', doing: 'pulls the rope', before: 'the boat was late', after: 'people come down', hour: '6:10 AM', place: 'the bell stair', light: 'first sun through the slats' },
    objects: [{ name: 'bell', job: 'calls people down', maker: 'Bell Yard', age: '40 years', links: [{ to: 'subject', why: 'it is the subject' }] }, { name: 'rope', job: 'moves the bell', maker: 'Net Loft', age: '2 years', links: [{ to: 'bell', why: 'tied to its arm' }] }, { name: 'boat', job: 'is why she rings', maker: 'Slip Yard', age: '11 years', links: [{ to: 'rope', why: 'she pulls when she sees it' }] }] } },
  eyes: [{ who: 'Bo Lane', saw: 'the rope is worn', sha256: H }, { who: 'Cy Moss', saw: 'the boat is late', sha256: H }] });
const run = (change = () => {}, cut = (h) => h) => { const p = good(); change(p); const body = '<p>I am Ana Reed, the bell keeper, and I am simulated.</p><p data-band="our-telling">Our telling</p>'; return paperGate(p, cut(paperHtml(good(), [body], { S1: 'x.jpg' })), H); };
const only = (r, k) => assert.deepEqual([r.result, Object.keys(r.ones).filter((q) => !r.ones[q])], ['HOLD', [k]], r.zeros.join('; '));
const S = (p) => p.stills.S1;
test('a paper with all twelve passes', () => { const r = run(); assert.equal(r.result, 'PASS', r.zeros.join('; ')); assert.equal(r.count, 12); assert.equal(TWELVE.length, 12); });
const bad = {
  STAMP: [[() => {}, (h) => h.replaceAll('EI-PPR-0000', '')], [() => {}, (h) => h.replace('Page 1 of 1', '')], [() => {}, (h) => h.replaceAll('Day 158, 1:55 Solin', '')]],
  HOUSE: [[() => {}, (h) => h.replaceAll('data-mark', 'x')], [() => {}, (h) => h.replaceAll('Baltimore', 'Boston')]],
  VOICE: [[() => {}, (h) => h.replace('simulated', 'real')], [(p) => { p.voice.job = 'diver'; }]],
  KEY: [[(p) => { delete p.key.last; }], [(p) => { p.key.for = ' '; }]],
  PROOF: [[(p) => { p.story = ''; }]],
  SUBJECT: [[(p) => { p.pages[0].subject = 'a horse'; }], [() => {}, (h) => h.replace('data-still="S1"', '')]],
  MOMENT: [[(p) => { delete S(p).moment.light; }], [(p) => { delete S(p).moment.place; }], [(p) => { delete S(p).moment.after; }], [(p) => { delete S(p).posed; }], [(p) => { S(p).posed = true; }]],
  PURPOSE: [[(p) => { S(p).objects[2].job = 'background'; }], [(p) => { S(p).objects[2].job = 'Moves the bell '; }]],
  THREAD: [[(p) => { S(p).objects[2].links = []; }], [(p) => { S(p).objects[2].links = [{ to: 'boat', why: 'itself' }]; }], [(p) => { S(p).objects[2].links[0].why = 'looks nice'; }], [(p) => { S(p).objects[1].links = [{ to: 'boat', why: 'she sees it' }]; }]],
  TRUTH: [[(p) => { delete S(p).objects[0].maker; }], [(p) => { S(p).wrong = ['the badges do not match']; }], [(p) => { delete S(p).real_person; }], [() => {}, (h) => h.replace('data-band', 'x')]],
  READ: [[(p) => { p.open = 0.9; }], [(p) => { p.veil.alpha = 0.4; }], [(p) => { p.inks.push('#777777'); }], [(p) => { p.inks = []; }]],
  EYES: [[(p) => { p.eyes[1].who = 'BO LANE'; }], [(p) => { p.eyes[1].who = 'Ana Reed'; }], [(p) => { p.eyes[1].sha256 = 'b'.repeat(64); }], [(p) => { p.eyes[1].saw = ''; }]],
};
for (const [k, cases] of Object.entries(bad)) test(`${k}: ${cases.length} broken papers are held, each for that one reason`, () => cases.forEach((c) => only(run(...c), k)));
test('a blank page is held', () => { const r = run((p) => { p.stills = {}; }); assert.equal(r.result, 'HOLD'); assert.match(r.zeros.join(), /no still of our world/); });
test('a report has to pass the report gate too', () => assert.equal(run((p) => { p.kind = 'report'; }).ones.PROOF, 0));
test('the worst spot really is the worst, over every gray a picture could have', () => { const v = { color: '#f6ebd6', alpha: 0.76 }, w = worstContrast('#14100a', v); assert.ok(w >= 7 && w <= worstContrast('#14100a', { ...v, alpha: 0.9 })); });
test('two things tied only to each other are both loose', () => assert.deepEqual(loose({ objects: [{ name: 'a', links: [{ to: 'b', why: 'leans on it' }] }, { name: 'b' }, { name: 'c', links: [{ to: 'subject', why: 'is it' }] }] }), ['a', 'b']));
test('words in a packet cannot break the page', () => { const p = good(); p.title = '<script>'; p.tags = ['"><img>']; assert.ok(!/<script>|"><img>/.test(paperHtml(p, [''], { S1: 'x' }))); });
test('the email form passes the same twelve', () => { const p = good(); p.kind = 'email'; const r = paperGate(p, emailHtml(p, '<p>I am Ana Reed, the bell keeper, and I am simulated.</p><p data-band="our-telling">Our telling</p>', 'https://x.test/a.jpg'), H); assert.equal(r.result, 'PASS', r.zeros.join('; ')); });
test('saying simulated once is honest, twice is selling', () => { const p = good(); const h = paperHtml(p, ['<p>Ana Reed, bell keeper, simulated. My street is simulated too.</p><p data-band="our-telling">x</p>'], { S1: 'a.png' }); assert.match(paperGate(p, h, H).zeros.join(), /simulated 2 times/); });
test('a report too faded to see into is held, and a teller who is only the presenter is held', () => { const r = run((p) => { p.kind = 'report'; p.acted_by = p.voice.who; }); assert.match(r.zeros.join(), /too faded/); assert.match(r.zeros.join(), /own teller/); });
test('an open still is bare in the middle and the words start under it', () => { const p = good(); p.open = 0.5; const h = paperHtml(p, ['<p>x</p>'], { S1: 'a.png' }); assert.match(h, /rgba\(246,235,214,0\) 41%/); assert.match(h, /padding-top:3\.27in/); });
