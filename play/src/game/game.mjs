export const R_MI = 3958.8, rad = Math.PI / 180;
export const miles = (a, b) => { const p = (b[0] - a[0]) * rad / 2, q = (b[1] - a[1]) * rad / 2, h = Math.sin(p) ** 2 + Math.cos(a[0] * rad) * Math.cos(b[0] * rad) * Math.sin(q) ** 2; return 2 * R_MI * Math.asin(Math.sqrt(h)); };
export const between = (a, b, k) => { const v = ([la, lo]) => [Math.cos(la * rad) * Math.cos(lo * rad), Math.cos(la * rad) * Math.sin(lo * rad), Math.sin(la * rad)], A = v(a), B = v(b), w = miles(a, b) / R_MI; if (w < 1e-9) return a; const s = Math.sin((1 - k) * w) / Math.sin(w), t = Math.sin(k * w) / Math.sin(w), P = A.map((x, i) => s * x + t * B[i]); return [Math.atan2(P[2], Math.hypot(P[0], P[1])) / rad, Math.atan2(P[1], P[0]) / rad]; };
export const say = ([la, lo]) => `${Math.abs(la).toFixed(2)}° ${la < 0 ? "S" : "N"}, ${Math.abs(lo).toFixed(2)}° ${lo < 0 ? "W" : "E"}`;
export const points = (off, drops) => Math.max(0, Math.round(1000 - off * 2) - (drops - 1) * 100);
export const ok = (p) => Array.isArray(p) && p.length === 2 && p.every(Number.isFinite) && Math.abs(p[0]) <= 90 && Math.abs(p[1]) <= 180;
export const pack = (t) => btoa(encodeURIComponent(JSON.stringify([t.from, t.to, t.mph, t.words])));
export const unpack = (c) => { try { const [from, to, mph, words] = JSON.parse(decodeURIComponent(atob(String(c).trim()))); return ok(from) && ok(to) && mph >= 20 && mph <= 700 && Array.isArray(words) && words.length && words.every((w) => typeof w === "string") && miles(from, to) >= 100 ? { from, to, mph, words } : null; } catch { return null; } };
export const right = (typed, words) => { const t = String(typed).toLowerCase(); return words.some((w) => w.trim() && t.includes(w.trim().toLowerCase())); };
