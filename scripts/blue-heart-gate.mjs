#!/usr/bin/env node
/**
 * THE KEY and BLUE HEART gate (custody 1051). Nothing leaves the house without the context of who it is going to.
 *
 *   OPEN = GATE x KEY           HOW IT READS: Open equals Gate times Key.
 *   KEY  = WHO x BETWEEN x FEEL x TIE x ALL
 * WHO it is for. BETWEEN: what the two last said to each other. FEEL: what that person is feeling, from their own words
 * or his. TIE: how this message connects to the last one. ALL (custody 1052): every place the record names them was
 * found with scripts/context-sweep.sql and read. Found 41 and read 40 is a zero. Each one names where it was read. One zero and nothing opens.
 *
 * Blue Heart letters also need: a world person carrying it, the equation, a reading that is the equation word for word,
 * a real story he told about the two of them, and every sign named. A letter is SENDABLE only when the Chairman approved this exact text.
 *
 * Use: node scripts/blue-heart-gate.mjs letter.json   (keep family letters out of this repository)
 */
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

const said = (v) => typeof v === "string" && v.trim() !== "";
const flat = (s) => String(s).toLowerCase().replace(/[.,]/g, "").replace(/\s+/g, " ").trim();
export const PARTS = { who: "WHO", between: "BETWEEN", feel: "FEEL", tie: "TIE" };
export const fingerprint = (text) => createHash("sha256").update(String(text)).digest("hex");

/** Everything the record holds about them: places found must equal places read. */
function allZero(all) {
  const { found, read, source } = all ?? {};
  if (!Number.isInteger(found) || found < 1 || !said(source)) return [{ part: "ALL", why: "nobody counted how many places name them" }];
  return read === found ? [] : [{ part: "ALL", why: `${found} places name them and ${Number.isInteger(read) ? read : 0} were read` }];
}

/** The Key: who, between, feel, tie. Each needs what was found and where it was read. */
export function keyZeros(key) {
  return Object.entries(PARTS).filter(([k]) => !(said(key?.[k]?.found) && said(key?.[k]?.source)))
    .map(([k, part]) => ({ part, why: said(key?.[k]?.found) ? "no record of where this was read" : "not read yet" }))
    .concat(allZero(key?.all));
}

/** Read an equation sign by sign. A sign with no word is a sign the reader cannot read. */
export function readEquation(equation, words) {
  const signs = String(equation ?? "").trim().split(/\s+/).filter(Boolean);
  return { missing: signs.filter((s) => !Object.hasOwn(words ?? {}, s) || !said(words[s])), reading: signs.map((s) => words?.[s] ?? "").join(" ") };
}

const EARTH_TALK = [/this is how i love you/i, /(^|[.!?\n]\s*)love you\b/i, /words can.?t (express|describe)/i];

export function gate(letter) {
  const zeros = keyZeros(letter?.key), z = (part, why) => zeros.push({ part, why });
  const text = String(letter?.text ?? "");
  if (!said(text)) z("LETTER", "there is no letter");
  if (!said(letter?.carrier) || !text.includes(letter.carrier)) z("CARRIER", "nobody from our world is carrying it");
  if (!/this part is from/i.test(text)) z("CARRIER", "it does not say which part is from him");
  if (!(said(letter?.story?.found) && said(letter?.story?.source))) z("STORY", "no real story from him is under the equation");
  if (!said(letter?.equation) || !text.includes(letter.equation)) z("EQUATION", "the equation is not in the letter");
  else {
    const { missing, reading } = readEquation(letter.equation, letter.words);
    if (missing.length) z("READING", `no word for: ${missing.join(" ")}`);
    const line = text.match(/HOW IT READS:\s*([^\n]+)/)?.[1];
    if (!line) z("READING", "HOW IT READS is missing");
    else if (flat(line) !== flat(reading)) z("READING", `it must read exactly: ${reading}`);
    for (const s of new Set(letter.equation.trim().split(/\s+/))) if (!said(letter.named?.[s]) || !text.includes(letter.named[s])) z("SIGNS", `the letter never says what ${s} is`);
  }
  for (const r of EARTH_TALK) if (r.test(text)) z("BLUE HEART", `Earth talk: ${text.match(r)[0].trim()}`);
  const open = zeros.length === 0;
  return { open, sendable: open && letter?.approved === fingerprint(text), fingerprint: fingerprint(text), zeros };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (!process.argv[2]) { console.error("Give me a letter: node scripts/blue-heart-gate.mjs letter.json"); process.exit(2); }
  const r = gate(JSON.parse(readFileSync(process.argv[2], "utf8")));
  console.log(r.open ? "OPEN. The Key is in it and it reads the way it is written." : "HOLD.");
  for (const x of r.zeros) console.log(`  ZERO in ${x.part}: ${x.why}`);
  console.log(r.sendable ? "The Chairman approved this exact text." : "Not approved to send.");
  process.exit(r.open ? 0 : 1);
}
