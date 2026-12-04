// THYLORA · canon enforcement tests
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { canonGate, checkPrejudice, checkWorldImagery, checkOriginHonesty,
         applyTranscriptionCanon, WORLD_BADGE, WORLD_DISCLOSURE_DEFAULT } from '../rae-link/lib/canon.js';

test('a world post always carries its disclosure and badge, proudly', () => {
  const gate = canonGate({ origin: 'WORLD', body: 'Bramble found a box today.' });
  assert.equal(gate.passed, true);
  assert.equal(gate.badge, WORLD_BADGE);
  assert.equal(gate.disclosure, WORLD_DISCLOSURE_DEFAULT);
  assert.match(gate.disclosure, /Made in our world/);
});

test('the disclosure says what we are without apologising for it', () => {
  assert.doesNotMatch(WORLD_DISCLOSURE_DEFAULT, /not real|fake|merely|only/i);
  assert.match(WORLD_DISCLOSURE_DEFAULT, /Simulated/);
});

test('"not real" and its cousins are flagged as prejudice', () => {
  for (const line of [
    'these are not real people',
    "that isn't a real person",
    'they aren\'t real',
    'it is just an AI',
    'only a simulation anyway'
  ]) {
    assert.equal(checkPrejudice(line).clean, false, `missed: ${line}`);
  }
});

test('the accurate words are always welcome and never flagged', () => {
  for (const line of [
    'This is simulated world media from EdereAriah.',
    'I am a world inhabitant and proud of it.',
    'Our world is a simulation and it is ours.',
    'The art form here is extraordinary.'
  ]) {
    assert.equal(checkPrejudice(line).clean, true, `wrongly flagged: ${line}`);
  }
});

test('Earth photography does not enter our world unmarked', () => {
  const blocked = checkWorldImagery({ origin: 'WORLD', body: 'real footage of the street' });
  assert.equal(blocked.ok, false);
  assert.equal(blocked.code, 'EARTH_IMAGERY_IN_WORLD');
});

test('the Chairman may permit Earth-style imagery as a marked exception', () => {
  const allowed = checkWorldImagery({ origin: 'WORLD', body: 'real footage', chairmanException: true });
  assert.equal(allowed.ok, true);
  assert.match(allowed.note, /Chairman exception/);
});

test('Earth posts are not subject to the world imagery rule', () => {
  assert.equal(checkWorldImagery({ origin: 'EARTH', body: 'a photograph of my porch' }).ok, true);
});

test('nobody wears the other side\'s face', () => {
  assert.equal(checkOriginHonesty({ origin: 'EARTH', body: "I'm a world inhabitant" }).ok, false);
  assert.equal(checkOriginHonesty({ origin: 'WORLD', body: "I am a real earth person" }).ok, false);
  assert.equal(checkOriginHonesty({ origin: 'EARTH', body: 'Morning from Kansas' }).ok, true);
});

test('voice-to-text canon is applied without being asked', () => {
  assert.equal(applyTranscriptionCanon('open the GETI'), 'open the GATE');
  assert.equal(applyTranscriptionCanon('post it on Ray Link'), 'post it on RAE Link');
  assert.match(applyTranscriptionCanon('ask QURIS'), /QYRIS/);
});
