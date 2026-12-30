import test from 'node:test';import assert from 'node:assert/strict';
import * as h from '../play/src/house/house.mjs';import{PARTS}from'../play/src/house/parts.mjs';
test('everybody gets out with one door stuck or one room on fire',()=>{const e=h.everybody();assert.deepEqual(e.fail,[]);assert.equal(e.S,1);assert.equal(e.tries,363)});
test('two doors onto the same ring is one way out',()=>{const d=h.DOORS.find(d=>d.id==='Still Room, north door');const was=d.b;d.b='ring';assert.equal(h.everybody().S,0);d.b=was;assert.equal(h.everybody().S,1)});
test('the trucks carry every piece, and none is over',()=>{const L=h.loads();assert.equal(L.reduce((a,t)=>a+t.p.length,0),h.TOTAL.n);assert.ok(L.every(t=>t.lb<=h.LOAD));assert.ok(Math.abs(L.reduce((a,t)=>a+t.lb,0)-h.TOTAL.lb)<.01)});
test('the pieces add up to the floor',()=>{const f=h.PIECES.filter(p=>/loor/.test(p.n)).reduce((a,p)=>a+p.c*p.sf,0);assert.ok(Math.abs(f-h.TOTAL.sf)<1e-6)});
test('the survey ends where it started',()=>assert.ok(h.closes()<1e-9));
test('every price has a source, and the total is the sum',()=>{for(const c of h.COST){assert.match(c.src,/^https:/);assert.ok(c.lo<=c.hi)}assert.deepEqual(h.SUM,[h.COST.reduce((a,c)=>a+c.lo,0),h.COST.reduce((a,c)=>a+c.hi,0)])});
test('every part has one person, what is missing and a question',()=>{for(const p of Object.values(PARTS))for(const k of['who','job','say','made','miss','ask'])assert.ok(p[k])});
