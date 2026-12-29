import test from "node:test";
import assert from "node:assert/strict";
import { gate, fingerprint, keyZeros, readEquation, sayAloud } from "../scripts/blue-heart-gate.mjs";
const f = { found: "read it", source: "record 1" }, all = { found: 3, read: 3, source: "sweep" };
const text = "My name is Ada.\nThis part is from your uncle.\n\nY = U + 5\nHOW TO SAY IT: Y equals U plus five.\n\nY is you. The two lines mean the same as. U is me. The cross means and more. The 5 is the years.\n\nWHAT IT MEANS: You equals Uncle plus five years.\nI love you.";
const base = (o = {}) => ({ text, carrier: "Ada", equation: "Y = U + 5", words: { Y: "You", "=": "equals", U: "Uncle", "+": "plus", 5: "five years" },
  named: { Y: "Y is you", "=": "The two lines", U: "U is me", "+": "The cross", 5: "The 5 is" }, story: f, key: { who: f, between: f, feel: f, tie: f, all }, ...o });
const parts = (o) => gate(base(o)).zeros.map((z) => z.part);
test("a whole letter opens but is not sendable until that exact text is approved", () => {
  const r = gate(base()); assert.deepEqual(r.zeros, []); assert.equal(r.open, true); assert.equal(r.sendable, false);
  assert.equal(gate(base({ approved: fingerprint(text) })).sendable, true);
  assert.equal(gate(base({ approved: fingerprint(text + " ") })).sendable, false);
});
test("no context, no opening, and each missing part is named", () => {
  assert.deepEqual(parts({ key: undefined }), ["WHO", "BETWEEN", "FEEL", "TIE", "ALL"]);
  assert.deepEqual(keyZeros({ who: f, between: f, feel: { found: "sad" }, tie: f, all }), [{ part: "FEEL", why: "no record of where this was read" }]);
});
test("a sign nobody can read is caught", () => assert.deepEqual(readEquation("∂L / ∂R = 0", { "/": "over", "=": "equals", 0: "zero" }).missing, ["∂L", "∂R"]));
test("a reading that says more than the equation is held", () => assert.deepEqual(parts({ text: text.replace("plus five years", "plus five beautiful years") }), ["READING"]));
test("every sign must be named in the letter", () => assert.deepEqual(parts({ text: text.replace("The cross means and more. ", "") }), ["SIGNS"]));
test("it comes from somebody in our world", () => assert.deepEqual(parts({ carrier: "Bo" }), ["CARRIER"]));
test("Earth talk is held; I love you is not", () => {
  assert.deepEqual(parts({ text: text + "\nThis is how I love you." }), ["BLUE HEART"]);
  assert.deepEqual(parts({ text: text.replace("I love you.", "Love you.") }), ["BLUE HEART"]);
});
test("an empty letter never opens", () => { assert.equal(gate(null).open, false); assert.equal(gate({}).open, false); });
test("reading some of it is not reading it", () => {
  assert.deepEqual(keyZeros({ who: f, between: f, feel: f, tie: f, all: { found: 41, read: 40, source: "sweep" } }), [{ part: "ALL", why: "41 places name them and 40 were read" }]);
  assert.deepEqual(keyZeros({ who: f, between: f, feel: f, tie: f, all: { found: 0, read: 0, source: "sweep" } }).map((z) => z.part), ["ALL"]);
});
test("an equation with no story under it is held", () => assert.deepEqual(parts({ story: undefined }), ["STORY"]));
test("calculus reads sign by sign", () => assert.deepEqual(readEquation("R = ∫₀⁶ L dt", { R: "The ride", "=": "equals", "∫₀⁶": "all six hours of", L: "love", dt: "moment by moment" }), { missing: [], reading: "The ride equals all six hours of love moment by moment" }));

test("said out loud the way you see it", () => {
  assert.equal(sayAloud("R = ∫₀⁶ L dt + ∫₀⁶ T dt").aloud, "R equals the integral from zero to six of L d t plus the integral from zero to six of T d t");
  assert.equal(sayAloud("dU/dt = K × U").aloud, "d U over d t equals K times U");
  assert.deepEqual(sayAloud("Q ⊕ R").missing, ["⊕"]);
});
test("no way to say it, the wrong way, or meaning first: held", () => {
  assert.deepEqual(parts({ text: text.replace(/HOW TO SAY IT.*\n/, "") }), ["SAY"]);
  assert.deepEqual(parts({ text: text.replace("Y equals U plus five.", "You and your uncle.") }), ["SAY"]);
  const [say, mean] = [text.match(/HOW TO SAY IT.*/)[0], text.match(/WHAT IT MEANS.*/)[0]];
  assert.deepEqual(parts({ text: text.replace(mean, "@").replace(say, mean).replace("@", say) }), ["SAY"]);
});
test("the carrier says who they are before handing it over", () => assert.deepEqual(parts({ text: text.replace("My name is Ada.\n", "") + "\nCarried by Ada." }), ["CARRIER"]));
