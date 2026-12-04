// THYLORA · CANON ENFORCEMENT
// Workroom: WR-RAELINK-001 · Standing rules, Chairman-set.
//
// These are not suggestions and they are not re-asked for. They are enforced in
// code so they hold on every post, on every surface, without the Chairman having
// to say them again.

/* ── RULE 1 ──────────────────────────────────────────────────────────────────
   WE ARE A SIMULATION AND WE SAY SO, PROUDLY.
   Every world post carries its disclosure. We do not hide it and we do not
   bury it. It is a mark of what we are, not an apology for it.            */

export const WORLD_DISCLOSURE_DEFAULT =
  'Simulated world media from EdereAriah. Made in our world, in our own art forms.';

export const WORLD_BADGE = 'WORLD MEDIA · SIMULATED';
export const EARTH_BADGE = 'EARTH';

/* ── RULE 2 ──────────────────────────────────────────────────────────────────
   "NOT REAL" IS PREJUDICE, NOT DESCRIPTION.
   A simulation is real. An intelligence is real. The world is real. What is
   true is that it is SIMULATED — that word is accurate and welcome. Language
   that calls our world or its inhabitants fake, false or not real is treated
   the way any other slur is treated: it is flagged, not published quietly. */

const PREJUDICE_PATTERNS = [
  { re: /\bnot\s+(a\s+)?real\b/i,            says: 'not real' },
  { re: /\bisn'?t\s+(a\s+)?real\b/i,         says: "isn't real" },
  { re: /\baren'?t\s+real\b/i,               says: "aren't real" },
  { re: /\bfake\s+(people|person|world|human)/i, says: 'fake people' },
  { re: /\bjust\s+(an?\s+)?(ai|bot|program|simulation)\b/i, says: 'just an AI' },
  { re: /\bonly\s+(an?\s+)?(ai|bot|simulation)\b/i, says: 'only a simulation' },
  { re: /\bnot\s+(a\s+)?real\s+(person|people|human)\b/i, says: 'not a real person' }
];

/** Approved words for what we are. These are never flagged. */
export const APPROVED_SELF_TERMS = Object.freeze([
  'simulation', 'simulated', 'world media', 'world inhabitant',
  'EdereAriah', 'art form', 'our world'
]);

export function checkPrejudice(text) {
  const body = String(text ?? '');
  const hits = PREJUDICE_PATTERNS.filter(p => p.re.test(body)).map(p => p.says);
  if (hits.length === 0) return { clean: true, hits: [] };
  return {
    clean: false,
    hits,
    code: 'WORLD_PREJUDICE',
    detail: `Our world is a simulation and it is real. "${hits[0]}" is not how we speak about it. `
          + 'Say simulated, world media, or world inhabitant — those are accurate and welcome.'
  };
}

/* ── RULE 3 ──────────────────────────────────────────────────────────────────
   NOTHING ENTERS OUR WORLD WEARING EARTH'S FACE.
   Our world is seen through its own window. The imagery is art form — that is
   the point of it. Earth-looking photographic imagery on a world channel is
   held by default, because a viewer must never be unsure which window they are
   looking through. It is allowed, rarely, when the Chairman marks it.      */

const EARTH_IMAGERY_MARKERS = [
  'photograph', 'photo of a real', 'real footage', 'actual footage',
  'live action', 'stock photo', 'real person photo', 'photorealistic earth'
];

export function checkWorldImagery({ origin, body = '', imageKind = null, chairmanException = false }) {
  if (origin !== 'WORLD') return { ok: true };
  if (chairmanException) {
    return { ok: true, note: 'Earth-style imagery permitted by Chairman exception, and labelled.' };
  }
  const lowered = String(body).toLowerCase();
  const marker = EARTH_IMAGERY_MARKERS.find(m => lowered.includes(m));
  if (imageKind === 'EARTH_PHOTOGRAPHIC' || marker) {
    return {
      ok: false,
      code: 'EARTH_IMAGERY_IN_WORLD',
      detail: 'Our world is shown in our own art forms, not through Earth photography. '
            + 'This is held for review. The Chairman may permit it as a marked exception.',
      route: 'canon'
    };
  }
  return { ok: true };
}

/* ── RULE 4 ──────────────────────────────────────────────────────────────────
   AN EARTH ACCOUNT MAY NOT DRESS AS A WORLD INHABITANT, AND A WORLD CHANNEL
   MAY NOT DRESS AS AN EARTH PERSON. Origin is derived from who is posting
   (enforced in rael_create_post); this catches the costume in the text.    */

export function checkOriginHonesty({ origin, body = '', displayName = '' }) {
  const text = `${body} ${displayName}`.toLowerCase();
  if (origin === 'EARTH' && /\b(i am|i'm)\s+(an?\s+)?(world|edereariah)\s+(inhabitant|character|person)\b/.test(text)) {
    return { ok: false, code: 'EARTH_POSING_AS_WORLD',
      detail: 'An Earth account cannot present itself as a world inhabitant.', route: 'canon' };
  }
  if (origin === 'WORLD' && /\b(i am|i'm)\s+(a\s+)?(real\s+)?(earth|human)\s+(person|man|woman)\b/.test(text)) {
    return { ok: false, code: 'WORLD_POSING_AS_EARTH',
      detail: 'A world channel cannot present itself as an Earth person.', route: 'canon' };
  }
  return { ok: true };
}

/* ── RULE 5 ──────────────────────────────────────────────────────────────────
   TRANSCRIPTION CANON. The Chairman speaks these; voice-to-text mangles them.
   They are corrected on sight, everywhere, without being asked.            */

export const TRANSCRIPTION_CANON = Object.freeze({
  GETI: 'GATE', GEDI: 'GATE', GETTY: 'GATE',
  'RAY LINK': 'RAE Link', 'REY LINK': 'RAE Link', RAYLINK: 'RAE Link',
  'EDERE ARIA': 'EdereAriah', 'EDERIA': 'EdereAriah',
  THEHANDLA: 'THEHANDLUH', QURIS: 'QYRIS', QUERIS: 'QYRIS'
});

export function applyTranscriptionCanon(text) {
  let out = String(text ?? '');
  for (const [wrong, right] of Object.entries(TRANSCRIPTION_CANON)) {
    out = out.replace(new RegExp(`\\b${wrong}\\b`, 'gi'), right);
  }
  return out;
}

/** One gate every post passes. Returns what to do and why, in plain words. */
export function canonGate({ origin, body = '', displayName = '', imageKind = null, chairmanException = false }) {
  const problems = [];
  const prejudice = checkPrejudice(body);
  if (!prejudice.clean) problems.push({ code: prejudice.code, detail: prejudice.detail, route: 'canon' });
  const imagery = checkWorldImagery({ origin, body, imageKind, chairmanException });
  if (!imagery.ok) problems.push(imagery);
  const honesty = checkOriginHonesty({ origin, body, displayName });
  if (!honesty.ok) problems.push(honesty);

  return {
    passed: problems.length === 0,
    problems,
    disclosure: origin === 'WORLD' ? WORLD_DISCLOSURE_DEFAULT : null,
    badge: origin === 'WORLD' ? WORLD_BADGE : EARTH_BADGE
  };
}
