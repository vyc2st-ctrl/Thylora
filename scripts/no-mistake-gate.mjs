#!/usr/bin/env node
/**
 * NO MISTAKE GATE (custody 1050). The zero is the gap: find it before the Chairman does.
 *
 *   PASS = KEY x COVER x E x S x D x M x C
 * HOW IT READS: PASS equals KEY times COVER times E times S times D times M times C.
 *   KEY    the context of who it is for was read first (custody 1051, scripts/blue-heart-gate.mjs)
 *   COVER  everything asked for came back (2 games out of 14 is a zero)
 *   E a real event  S its source  D its date  M the math shown and right  C a second person checked it
 * Each part is 1 or 0. One 0 holds the whole thing, and the gate says WHICH zero and on WHAT.
 *
 * Use: node scripts/no-mistake-gate.mjs packet.json
 * packet: { key:{who,between,feel,tie: each {found,source}}, doer, asked:[names], maxAgeHours?, now?, items:[{name,value,event,source,date,math?:{parts:[..],op:"sum"|"product"},checkedBy:[..]}] }
 */
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
import { keyZeros } from "./blue-heart-gate.mjs";

const said = (v) => typeof v === "string" && v.trim() !== "";
const same = (a, b) => said(a) && said(b) && a.trim().toLowerCase() === b.trim().toLowerCase();

function mathZero(item) {
  if (typeof item.value !== "number") return null; // words carry no arithmetic
  const m = item.math;
  if (!Number.isFinite(item.value)) return "the number is not a number";
  if (!m || !Array.isArray(m.parts) || !m.parts.length || !m.parts.every(Number.isFinite)) return "the math is not shown";
  if (m.op !== "sum" && m.op !== "product") return "the math does not say add or multiply";
  const got = m.op === "sum" ? m.parts.reduce((a, b) => a + b, 0) : m.parts.reduce((a, b) => a * b, 1);
  return Math.abs(got - item.value) <= 0.005 ? null : `the math gives ${Number(got.toFixed(4))}, not ${item.value}`;
}

export function gate(packet) {
  const zeros = [];
  const zero = (part, on, why) => zeros.push({ part, on, why });
  const items = Array.isArray(packet?.items) ? packet.items : [];
  const asked = Array.isArray(packet?.asked) ? packet.asked : [];
  const now = packet?.now ? Date.parse(packet.now) : Date.now();
  for (const k of keyZeros(packet?.key)) zero("KEY", k.part, k.why);
  if (!said(packet?.doer)) zero("C", "packet", "nobody signed as the doer");
  if (!asked.length) zero("COVER", "packet", "nobody wrote down what was asked for");
  for (const name of asked) if (!items.some((i) => same(i?.name, name))) zero("COVER", name, "asked for and missing");
  for (const i of items) {
    const on = said(i?.name) ? i.name : "unnamed item";
    if (!said(i?.event)) zero("E", on, "no real event behind it");
    if (!said(i?.source)) zero("S", on, "no source");
    const at = said(i?.date) ? Date.parse(i.date) : NaN;
    if (Number.isNaN(at)) zero("D", on, "no date");
    else if (at > now) zero("D", on, "dated after now");
    else if (packet.maxAgeHours !== undefined && !(now - at <= packet.maxAgeHours * 36e5)) zero("D", on, "too old for this job");
    const m = i ? mathZero(i) : "nothing here";
    if (m) zero("M", on, m);
    if (!(Array.isArray(i?.checkedBy) && i.checkedBy.some((c) => said(c) && !same(c, packet?.doer)))) zero("C", on, "no second person checked it");
  }
  return { pass: zeros.length === 0, covered: `${asked.filter((n) => items.some((i) => same(i?.name, n))).length} of ${asked.length}`, zeros };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (!process.argv[2]) { console.error("Give me a packet: node scripts/no-mistake-gate.mjs packet.json"); process.exit(2); }
  const r = gate(JSON.parse(readFileSync(process.argv[2], "utf8")));
  console.log(r.pass ? `PASS. ${r.covered} came back and nothing is zero.` : `HOLD. ${r.covered} came back.`);
  for (const z of r.zeros) console.log(`  ZERO in ${z.part}: ${z.on}, ${z.why}`);
  process.exit(r.pass ? 0 : 1);
}
