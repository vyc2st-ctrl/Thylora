import test from "node:test";
import assert from "node:assert/strict";
import { cutWheel, missing, around, turns, gap } from "../play/src/core.mjs";
test("every wheel is eight different pieces that close, and any seven find the eighth", () => {
  for (let i = 0; i < 2000; i++) {
    const a = cutWheel(i * 4999);
    assert.equal(new Set(a).size, 8); assert.equal(a.reduce((x, y) => x + y), 360); assert.ok(Math.min(...a) >= 20);
    for (let g = 0; g < 8; g++) assert.equal(missing(a.filter((_, j) => j !== g)), a[g]);
  }
});
test("a wheel's number always makes the same wheel", () => assert.deepEqual(cutWheel("0000042"), cutWheel("0000042")));
test("wheel and bottle", () => { assert.ok(Math.abs(turns(around(3), 3) - 1) < 1e-12); assert.deepEqual(gap(4, 3), { after: 7, together: 4, saved: 3 }); });
test("no two wheel numbers share a wheel", () => {
  const seen = new Set(); for (let i = 0; i < 20000; i++) seen.add(cutWheel(i * 499).join());
  assert.equal(seen.size, 20000); assert.throws(() => cutWheel(10000000)); assert.throws(() => cutWheel("x"));
});
