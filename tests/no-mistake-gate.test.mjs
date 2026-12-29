import test from "node:test";
import assert from "node:assert/strict";
import { gate } from "../scripts/no-mistake-gate.mjs";
const f = { found: "read it", source: "record 1" }, key = { who: f, between: f, feel: f, tie: f, all: { found: 2, read: 2, source: "sweep" } };
const now = "2026-12-29T15:00:00Z";
const item = (o = {}) => ({ name: "Game 1", value: 10, event: "played", source: "box score", date: "2026-12-29T12:00:00Z", math: { op: "sum", parts: [4, 6] }, checkedBy: ["Priya"], ...o });
const run = (items, o = {}) => gate({ key, doer: "Rook", asked: ["Game 1"], now, items, ...o });
const parts = (r) => r.zeros.map((z) => z.part);
test("everything present passes", () => assert.deepEqual(run([item()]), { pass: true, covered: "1 of 1", zeros: [] }));
test("two games back out of three asked is held and names the missing one", () => {
  const r = run([item(), item({ name: "Game 2" })], { asked: ["Game 1", "Game 2", "Game 3"] });
  assert.equal(r.covered, "2 of 3"); assert.deepEqual(r.zeros, [{ part: "COVER", on: "Game 3", why: "asked for and missing" }]);
});
test("each missing part is named", () => {
  assert.deepEqual(parts(run([item({ event: " " })])), ["E"]);
  assert.deepEqual(parts(run([item({ source: undefined })])), ["S"]);
  assert.deepEqual(parts(run([item({ date: "soon" })])), ["D"]);
  assert.deepEqual(parts(run([item({ math: undefined })])), ["M"]);
  assert.deepEqual(parts(run([item({ checkedBy: [] })])), ["C"]);
});
test("wrong arithmetic is caught", () => assert.match(run([item({ value: 11 })]).zeros[0].why, /gives 10, not 11/));
test("a doer cannot check itself, whatever the capitals", () => assert.deepEqual(parts(run([item({ checkedBy: [" ROOK "] })])), ["C"]));
test("old and future dates are held", () => {
  assert.deepEqual(parts(run([item({ date: "2026-12-20" })], { maxAgeHours: 24 })), ["D"]);
  assert.deepEqual(parts(run([item({ date: "2027-01-01" })])), ["D"]);
});
test("nothing written down never passes", () => { assert.equal(gate({}).pass, false); assert.equal(gate(null).pass, false); assert.equal(run([null]).pass, false); });
test("not-a-number is held", () => assert.deepEqual(parts(run([item({ value: NaN })])), ["M"]));
test("the Key comes first: no context holds a perfect packet", () => assert.deepEqual(run([item()], { key: { ...key, tie: undefined } }).zeros, [{ part: "KEY", on: "TIE", why: "not read yet" }]));
