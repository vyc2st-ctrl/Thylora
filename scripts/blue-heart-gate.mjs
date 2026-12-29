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
 * Blue Heart letters also need: a world person who says who they are and hands over his part, a real story he told about
 * the two of them, and the equation in this order (custody 1053). HOW TO SAY IT: the symbols out loud, as you see them.
 * Then every sign by its real name. Then WHAT IT MEANS: the whole thing in plain words, sign for sign. A letter is SENDABLE only when the Chairman approved this exact text.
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

/** How a person says each sign out loud. A sign that is not here has to be given its sound before it can be used. */
const LOUD = { "=": "equals", "+": "plus", "−": "minus", "-": "minus", "×": "times", "÷": "divided by", ">": "is greater than", "<": "is less than", "≥": "is greater than or equal to", "≤": "is less than or equal to", "π": "pi", "∞": "infinity" };
const DIGIT = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"], SUB = "₀₁₂₃₄₅₆₇₈₉", SUP = "⁰¹²³⁴⁵⁶⁷⁸⁹";
export function sayAloud(equation, sounds = {}) {
  const missing = [], out = String(equation ?? "").trim().split(/\s+/).filter(Boolean).map((s) => {
    if (said(sounds[s])) return sounds[s];
    if (Object.hasOwn(LOUD, s)) return LOUD[s];
    const i = s.match(/^∫([₀-₉])([⁰¹²³⁴-⁹])$/u); if (i) return `the integral from ${DIGIT[SUB.indexOf(i[1])]} to ${DIGIT[SUP.indexOf(i[2])]} of`;
    const r = s.match(/^d([A-Za-z])\/d([A-Za-z])$/); if (r) return `d ${r[1]} over d ${r[2]}`;
    if (/^d[A-Za-z]$/.test(s)) return `d ${s[1]}`;
    if (/^[A-Za-z]$/.test(s)) return s;
    if (/^\d$/.test(s)) return DIGIT[+s];
    missing.push(s); return "";
  });
  return { missing, aloud: out.join(" ") };
}

const EARTH_TALK = [/this is how i love you/i, /(^|[.!?\n]\s*)love you\b/i, /words can.?t (express|describe)/i];

export function gate(letter) {
  const zeros = keyZeros(letter?.key), z = (part, why) => zeros.push({ part, why });
  const text = String(letter?.text ?? "");
  if (!said(text)) z("LETTER", "there is no letter");
  if (!said(letter?.carrier) || !text.includes(letter.carrier)) z("CARRIER", "nobody from our world is carrying it");
  const his = text.search(/this part is from/i);
  if (his < 0) z("CARRIER", "it does not say which part is from him");
  else if (said(letter?.carrier) && text.includes(letter.carrier) && !text.slice(0, his).includes(letter.carrier)) z("CARRIER", "the carrier hands it over before saying who they are");
  if (!(said(letter?.story?.found) && said(letter?.story?.source))) z("STORY", "no real story from him is under the equation");
  if (!said(letter?.equation) || !text.includes(letter.equation)) z("EQUATION", "the equation is not in the letter");
  else {
    const { missing, reading } = readEquation(letter.equation, letter.words);
    if (missing.length) z("READING", `no word for: ${missing.join(" ")}`);
    const sayAt = text.indexOf("HOW TO SAY IT:"), meanAt = text.indexOf("WHAT IT MEANS:"), aloud = sayAloud(letter.equation, letter.sounds);
    const spoken = text.match(/HOW TO SAY IT:\s*([^\n]+)/)?.[1];
    if (aloud.missing.length) z("SAY", `nobody can say: ${aloud.missing.join(" ")}`);
    else if (!spoken) z("SAY", "HOW TO SAY IT is missing");
    else if (flat(spoken) !== flat(aloud.aloud)) z("SAY", `out loud it is: ${aloud.aloud}`);
    if (sayAt >= 0 && meanAt >= 0 && meanAt < sayAt) z("SAY", "say it first, then what it means");
    if (/∫/.test(letter.equation) && !/integral sign/i.test(text)) z("SIGNS", "∫ is called the integral sign, and the letter never says so");
    const line = text.match(/WHAT IT MEANS:\s*([^\n]+)/)?.[1];
    if (!line) z("READING", "WHAT IT MEANS is missing");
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
