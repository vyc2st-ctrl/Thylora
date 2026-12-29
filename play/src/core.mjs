/** The Eight: one wheel, eight people, eight different pieces. Any seven can find the one who is missing. */
/**
 * A wheel is seven cuts out of 199 places, so there are N of them. Each of the ten million serials owns its own block of
 * numbers, and multiplying by a prime moves every number to a different wheel. No two serials can share one.
 */
const choose = (n, k) => { let r = 1n; for (let i = 1n; i <= BigInt(k); i++) r = (r * (BigInt(n) - i + 1n)) / i; return r; };
export const SERIALS = 10_000_000;
const N = choose(199, 7), BLOCK = N / BigInt(SERIALS), PRIME = 1000000007n;
function cuts(rank) { const out = []; let x = rank, n = 0; for (let k = 7; k > 0; k--) for (;;) { n++; const c = choose(199 - n, k - 1); if (x < c) { out.push(n); break; } x -= c; } return out; }
/** Eight different whole-number angles, each at least 20 degrees, that close one full turn. */
export function cutWheel(serial) {
  const s = Number(serial);
  if (!Number.isInteger(s) || s < 0 || s >= SERIALS) throw new RangeError("A wheel number is seven digits.");
  for (let t = 0n; t < BLOCK; t++) {
    let p = 0; const a = [...cuts(((BigInt(s) * BLOCK + t) * PRIME) % N), 200].map((c) => { const d = 20 + c - p; p = c; return d; });
    if (new Set(a).size === 8) return a;
  }
  throw new Error("No wheel in this block.");
}
export const missing = (seven) => 360 - seven.reduce((s, x) => s + x, 0);
/** Around the outside of a wheel, and how many turns a road takes. */
export const around = (d) => Math.PI * d;
export const turns = (road, d) => road / around(d);
/** Two jobs one after the other, or side by side. */
export const gap = (a, b) => ({ after: a + b, together: Math.max(a, b), saved: a + b - Math.max(a, b) });
