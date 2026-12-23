// Second, independent implementation of docs/crypto/rk1-tc1-formats.md, for
// checking the examples in test/fixtures/crypto_formats. It uses only Node's
// own crypto (OpenSSL) and shares no code with the app.
//
//   node tool/crypto_formats/reference.mjs          checks every example
//   node tool/crypto_formats/reference.mjs --write  writes rk1_v1.json, only if
//                                                   it does not exist yet
//
// Test keys only. Never feed it a real code or a real file.
import assert from 'node:assert/strict';
import { createCipheriv, createDecipheriv, createHash, hkdfSync } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';

const dir = new URL('../../test/fixtures/crypto_formats/', import.meta.url);
const load = (name) => JSON.parse(readFileSync(new URL(name, dir), 'utf8'));
const hex = (text) => Buffer.from(text, 'hex');
const sha256 = (...parts) => createHash('sha256').update(Buffer.concat(parts)).digest();
const hkdf = (ikm, salt, info, length) =>
  Buffer.from(hkdfSync('sha256', ikm, salt, info, length));

// Section 1: the text code.
const ALPHABET = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
const KINDS = { recovery: 'RK1', transfer: 'TC1' };
const base32 = (value, symbols) => {
  let out = '';
  for (let i = symbols - 1; i >= 0; i--) {
    out += ALPHABET[Number((value >> BigInt(5 * i)) & 31n)];
  }
  return out;
};
function encodeCode(kind, bytes) {
  assert.equal(bytes.length, 16);
  const data = base32(BigInt(`0x${bytes.toString('hex')}`) << 2n, 26);
  const digest = sha256(Buffer.from(`lifeos.human-code.v1.${kind}\0`), bytes);
  const check = base32(BigInt(digest.readUInt32BE(0) >>> 2), 6);
  return `${KINDS[kind]}-${(data + check).match(/.{4}/g).join('-')}`;
}

// Section 2: what RK1 and the older kit text derive.
function deriveKit(secret, scope, account, generation) {
  const salt = Buffer.from(`lifeos.option-c.v1\0${account}\0${generation}`);
  const out = (label) => hkdf(secret, salt, `${scope}.${label}.v1`, 32);
  return {
    generation,
    wrapping: out('wrap'),
    locator: out('locator'),
    confirmation: out('confirmation'),
  };
}
// The examples hold only the hash of the wrapping key, never the key.
const kitExample = (...args) => {
  const kit = deriveKit(...args);
  return {
    generation: kit.generation,
    wrappingSha256: sha256(kit.wrapping).toString('hex'),
    locatorHex: kit.locator.toString('hex'),
    confirmationHex: kit.confirmation.toString('hex'),
  };
};
const wrapAad = (account, w) =>
  JSON.stringify({
    protocol: 'lifeos.option-c.local.v1',
    accountBinding: account,
    sourceDeviceId: w.sourceDeviceId,
    recipientDeviceId: w.recipientDeviceId,
    generation: w.generation,
    keyVersion: w.keyVersion,
    sessionId: w.sessionId,
    recipientPublicKeyDigest: w.recipientPublicKeyDigest,
    expiresAt: w.expiresAt,
    proofKind: 'offlineKit',
  });
const wrapKey = (secret, scope, account, w) =>
  hkdf(
    deriveKit(secret, scope, account, w.generation).wrapping,
    `lifeos.option-c.protocol.v1\0${account}\0${w.generation}`,
    `root-wrap\0${w.sessionId}\0${w.recipientPublicKeyDigest}`,
    32,
  );
function seal(key, nonce, aad, plain) {
  const cipher = createCipheriv('aes-256-gcm', key, nonce);
  cipher.setAAD(aad);
  return [Buffer.concat([cipher.update(plain), cipher.final()]), cipher.getAuthTag()];
}
function open(key, nonce, aad, cipherText, tag) {
  const decipher = createDecipheriv('aes-256-gcm', key, nonce, { authTagLength: 16 });
  decipher.setAAD(aad);
  decipher.setAuthTag(tag);
  return Buffer.concat([decipher.update(cipherText), decipher.final()]);
}

// Section 3: the package that TC1 opens.
const CHUNK = 64 * 1024;
const u32 = (n) => {
  const b = Buffer.alloc(4);
  b.writeUInt32BE(n);
  return b;
};
const u64 = (n) => {
  const b = Buffer.alloc(8);
  b.writeBigUInt64BE(BigInt(n));
  return b;
};
const packageKeys = (code, salt) => [
  hkdf(code, salt, 'lifeos.transfer.v1.enc', 32),
  hkdf(code, salt, 'lifeos.transfer.v1.nonce', 4),
];
const chunkAad = (head, i, last) => Buffer.concat([sha256(head), u64(i), Buffer.from([last ? 1 : 0])]);

function writePackage({ header, code, files }) {
  const head = Buffer.from(
    JSON.stringify({
      app: header.app,
      appVersion: header.appVersion,
      createdAt: header.createdAt,
      dbSchema: header.dbSchema,
      fmt: header.fmt,
      salt: header.salt.toString('base64'),
    }),
  );
  const manifest = Buffer.from(
    JSON.stringify({
      files: files.map((f) => ({
        name: f.name,
        sha256: sha256(f.bytes).toString('hex'),
        size: f.bytes.length,
      })),
    }),
  );
  const body = Buffer.concat(files.map((f) => f.bytes));
  const chunks = [manifest];
  for (let i = 0; i < body.length; i += CHUNK) chunks.push(body.subarray(i, i + CHUNK));
  const [key, prefix] = packageKeys(code, header.salt);
  const out = [Buffer.from('LXT1'), u32(head.length), head];
  chunks.forEach((chunk, i) => {
    const nonce = Buffer.concat([prefix, u64(i)]);
    const [cipherText, tag] = seal(key, nonce, chunkAad(head, i, i === chunks.length - 1), chunk);
    out.push(u32(cipherText.length + 16), cipherText, tag);
  });
  return Buffer.concat(out);
}

function readPackage(bytes, code) {
  assert.equal(bytes.subarray(0, 4).toString(), 'LXT1');
  let at = 8 + bytes.readUInt32BE(4);
  const head = bytes.subarray(8, at);
  const header = JSON.parse(head.toString());
  const [key, prefix] = packageKeys(code, Buffer.from(header.salt, 'base64'));
  const plain = [];
  for (let i = 0; at < bytes.length; i++) {
    const end = at + 4 + bytes.readUInt32BE(at);
    const aad = chunkAad(head, i, end === bytes.length);
    const cipherText = bytes.subarray(at + 4, end - 16);
    plain.push(open(key, Buffer.concat([prefix, u64(i)]), aad, cipherText, bytes.subarray(end - 16, end)));
    at = end;
  }
  const body = Buffer.concat(plain.slice(1));
  let offset = 0;
  return JSON.parse(plain[0].toString()).files.map((f) => {
    const part = body.subarray(offset, offset + f.size);
    offset += f.size;
    assert.equal(sha256(part).toString('hex'), f.sha256);
    return { name: f.name, bytes: part };
  });
}

function buildRk1() {
  const account = 'test-only-account';
  const secret = hex('000102030405060708090a0b0c0d0e0f');
  const scope = 'lifeos.option-c.rk1';
  const w = {
    sourceDeviceId: 'test-only-device-a',
    recipientDeviceId: 'test-only-device-b',
    generation: 1,
    keyVersion: 1,
    sessionId: 'test-only-session',
    recipientPublicKeyDigest: 'test-only-digest',
    expiresAt: '2100-01-01T00:00:00.000Z',
  };
  const root = Buffer.from(Array.from({ length: 32 }, (_, i) => i));
  const nonce = hex('a0a1a2a3a4a5a6a7a8a9aaab');
  const [cipherText, mac] = seal(
    wrapKey(secret, scope, account, w),
    nonce,
    Buffer.from(wrapAad(account, w)),
    root,
  );
  return {
    _comment: 'TEST KEYS ONLY. Calculated by tool/crypto_formats/reference.mjs, not by the app.',
    codeBytesHex: secret.toString('hex'),
    code: encodeCode('recovery', secret),
    accountBinding: account,
    derived: [1, 2].map((g) => kitExample(secret, scope, account, g)),
    wrapper: {
      ...w,
      nonceHex: nonce.toString('hex'),
      cipherTextHex: cipherText.toString('hex'),
      macHex: mac.toString('hex'),
      rootKeyHex: root.toString('hex'),
    },
  };
}

function check() {
  const std = load('standards.json');
  for (const v of std.hkdfSha256) {
    const okm = hkdf(hex(v.ikm), hex(v.salt), hex(v.info), v.length);
    assert.equal(okm.toString('hex'), v.okm, v.source);
  }
  for (const v of std.aes256Gcm) {
    const [cipherText, tag] = seal(hex(v.K), hex(v.IV), hex(v.A), hex(v.P));
    assert.equal(cipherText.toString('hex') + tag.toString('hex'), v.C + v.T, v.source);
  }

  const human = JSON.parse(readFileSync(new URL('../human_code/vectors.json', dir), 'utf8'));
  for (const v of human.valid) assert.equal(encodeCode(v.kind, hex(v.bytesHex)), v.code);

  assert.deepEqual(load('rk1_v1.json'), buildRk1());

  const old = load('kit_written_by_1_6_1.json');
  const oldScope = 'lifeos.option-c';
  const secret = Buffer.from(old.kit.split('.')[2], 'base64url');
  const sum = sha256(Buffer.from('lifeos.option-c.recovery-kit.v1\0'), secret);
  assert.equal(old.kit, `lifeos-rk.v1.${secret.toString('base64url')}.${sum.toString('base64url')}`);
  assert.deepEqual(
    old.derived,
    [1, 2].map((g) => kitExample(secret, oldScope, old.accountBinding, g)),
  );
  const w = old.wrapper;
  assert.equal(wrapAad(old.accountBinding, w), w.aadUtf8);
  const root = open(
    wrapKey(secret, oldScope, old.accountBinding, w),
    hex(w.nonceHex),
    Buffer.from(w.aadUtf8),
    hex(w.cipherTextHex),
    hex(w.macHex),
  );
  assert.equal(root.toString('hex'), w.rootKeyHex);

  const pkg = load('tc1_package_v1.json');
  const code = hex(pkg.codeBytesHex);
  const header = { ...pkg.header, salt: hex(pkg.header.saltHex) };
  const small = pkg.files.map((f) => ({ name: f.name, bytes: hex(f.bytesHex) }));
  const bytes = Buffer.from(pkg.packageBase64, 'base64');
  assert.equal(encodeCode('transfer', code), pkg.code);
  assert.deepEqual(readPackage(bytes, code), small);
  assert.equal(writePackage({ header, code, files: small }).toString('hex'), bytes.toString('hex'));
  const large = pkg.large.files.map((f) => ({
    name: f.name,
    bytes: Buffer.from(Array.from({ length: f.size }, (_, i) => i % 251)),
  }));
  const largeBytes = writePackage({ header, code, files: large });
  assert.equal(sha256(largeBytes).toString('hex'), pkg.large.packageSha256);
  console.log('all examples agree with the second implementation');
}

if (process.argv.includes('--write')) {
  writeFileSync(new URL('rk1_v1.json', dir), `${JSON.stringify(buildRk1(), null, 2)}\n`, { flag: 'wx' });
}
check();
