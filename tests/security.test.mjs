import test from 'node:test';
import assert from 'node:assert/strict';
import { hashPassword, verifyPassword } from '../dist/common/security/password.js';
import { hashSessionToken, issueSessionToken } from '../dist/common/security/token.js';

test('password hashes are salted and verifiable', async () => {
  const password='Synthetic-Only Password 2026!';
  const first=await hashPassword(password), second=await hashPassword(password);
  assert.notEqual(first,second);
  assert.equal(await verifyPassword(password,first),true);
  assert.equal(await verifyPassword(`${password}x`,first),false);
});

test('session tokens are random and only deterministic hashes are persisted', () => {
  const first=issueSessionToken(), second=issueSessionToken();
  assert.notEqual(first.token,second.token);
  assert.equal(first.hash,hashSessionToken(first.token));
  assert.equal(first.hash.length,64);
});
