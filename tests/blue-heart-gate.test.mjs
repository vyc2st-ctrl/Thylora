import test from "node:test";
import assert from "node:assert/strict";
import { gate, fingerprint, keyZeros, readEquation } from "../scripts/blue-heart-gate.mjs";
const f = { found: "read it", source: "record 1" };
const text = "My name is Ada.\nThis part is from your uncle.\n\nY = U + 5\nHOW IT READS: You equals Uncle plus five years.\n\nY is you. The two lines mean the same as. U is me. The cross means and more. The 5 is the years.\nI love you.";
const base = (o = {}) => ({ text, carrier: "Ada", equation: "Y = U + 5", words: { Y: "You", "=": "equals", U: "Uncle", "+": "plus", 5: "five years" },
  named: { Y: "Y is you", "=": "The two lines", U: "U is me", "+": "The cross", 5: "The 5 is" }, key: { who: f, between: f, feel: f, tie: f }, ...o });
const parts = (o) => gate(base(o)).zeros.map((z) => z.part);
test("a whole letter opens but is not sendable until that exact text is approved", () => {
  const r = gate(base()); assert.deepEqual(r.zeros, []); assert.equal(r.open, true); assert.equal(r.sendable, false);
  assert.equal(gate(base({ approved: fingerprint(text) })).sendable, true);
  assert.equal(gate(base({ approved: fingerprint(text + " ") })).sendable, false);
});
test("no context, no opening, and each missing part is named", () => {
  assert.deepEqual(parts({ key: undefined }), ["WHO", "BETWEEN", "FEEL", "TIE"]);
  assert.deepEqual(keyZeros({ who: f, between: f, feel: { found: "sad" }, tie: f }), [{ part: "FEEL", why: "no record of where this was read" }]);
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
