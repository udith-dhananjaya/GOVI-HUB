// Run with the Firebase CLI:
// firebase emulators:exec --only firestore --project demo-govihub "node --test test/firestore_product_images.mjs"
import assert from 'node:assert/strict';
import { test } from 'node:test';

const host = process.env.FIRESTORE_EMULATOR_HOST;
assert.match(host ?? '', /^(localhost|127\.0\.0\.1):\d+$/);
const project = 'demo-govihub';
const database = `projects/${project}/databases/(default)`;
const root = `http://${host}/v1/${database}/documents`;
const maxBytes = 150 * 1024;
const first = 'a'.repeat(20);
const second = 'b'.repeat(20);

function headers(uid) {
  const json = (data) => Buffer.from(JSON.stringify(data)).toString('base64url');
  const now = Math.floor(Date.now() / 1000);
  const claims = {
    sub: uid, user_id: uid, iat: now, exp: now + 3600, aud: project,
    iss: `https://securetoken.google.com/${project}`,
    firebase: { sign_in_provider: 'custom' },
  };
  const token = uid === 'owner' ? 'owner' : `${json({ alg: 'none', typ: 'JWT' })}.${json(claims)}.`;
  return {
    'content-type': 'application/json',
    ...(uid == null ? {} : { authorization: `Bearer ${token}` }),
  };
}

function write(path, fields, timestamps = [], mask) {
  const fieldsByName = Object.fromEntries(
    Object.entries(fields).map(([name, value]) => {
      if (Buffer.isBuffer(value)) return [name, { bytesValue: value.toString('base64') }];
      if (value instanceof Date) return [name, { timestampValue: value.toISOString() }];
      if (typeof value === 'number') return [name, { integerValue: String(value) }];
      if (typeof value === 'boolean') return [name, { booleanValue: value }];
      return [name, { stringValue: value }];
    }),
  );
  return {
    update: { name: `${database}/documents/${path}`, fields: fieldsByName },
    ...(mask ? { updateMask: { fieldPaths: mask } } : {}),
    updateTransforms: timestamps.map((fieldPath) => ({
      fieldPath, setToServerValue: 'REQUEST_TIME',
    })),
  };
}

async function commit(uid, writes, allowed = true) {
  const result = await fetch(`${root}:commit`, {
    method: 'POST', headers: headers(uid), body: JSON.stringify({ writes }),
  });
  assert.equal(result.status, allowed ? 200 : 403, await result.text());
}

async function read(uid, id, status) {
  const result = await fetch(`${root}/productImages/${id}`, { headers: headers(uid) });
  const data = await result.json();
  assert.equal(result.status, status, JSON.stringify(data).slice(0, 300));
  return data.fields;
}

const listing = {
  ownerUid: 'farmer', name: 'Mangoes', category: 'fruits', unit: 'kg',
  priceCents: 15000, quantityMilli: 3000, district: 'Matara',
  location: 'Weligama', description: 'Picked today', available: true, archived: false,
};

function photoWrite(id, version, size = 20, extras = {}) {
  return write(`productImages/${id}`, {
    productId: id, ownerUid: 'farmer', imageVersion: version,
    imageData: Buffer.alloc(size), contentType: 'image/jpeg', imageSize: size,
    captureSource: 'camera', capturedAt: new Date(), ...extras,
  }, ['uploadedAt', 'updatedAt']);
}

function createProduct(id, version, extras = {}) {
  return write(`products/${id}`, {
    ...listing, ...(version ? { imageVersion: version } : {}), ...extras,
  }, ['createdAt', 'updatedAt']);
}

function updateProduct(id, fields, mask = Object.keys(fields)) {
  return write(`products/${id}`, fields, ['updatedAt'], mask);
}

test('photo writes require a farmer, a matching product and a bounded Blob', async () => {
  await commit('owner', [
    write('users/farmer', { role: 'farmer' }),
    write('users/other', { role: 'farmer' }),
    write('users/customer', { role: 'customer' }),
    createProduct('legacy'),
  ]);
  await commit('farmer', [createProduct('mangoes')], false);
  await commit('farmer', [photoWrite('mangoes', first)], false);
  await commit('farmer', [createProduct('mangoes', first), photoWrite('mangoes', first, maxBytes + 1)], false);
  await commit('farmer', [createProduct('mangoes', first), photoWrite('mangoes', first, 20, { imageSize: 19 })], false);
  await commit('farmer', [createProduct('mangoes', first), photoWrite('mangoes', first, 20, { imageData: 'encoded' })], false);
  await commit('farmer', [createProduct('mangoes', first), photoWrite('mangoes', second)], false);
  await commit('customer', [
    createProduct('mangoes', first, { ownerUid: 'customer' }),
    photoWrite('mangoes', first, 20, { ownerUid: 'customer' }),
  ], false);
  await commit('farmer', [
    createProduct('mangoes', first),
    photoWrite('mangoes', first, maxBytes),
  ]);
  const visible = await read('customer', 'mangoes', 200);
  assert.equal(Number(visible.imageSize.integerValue), maxBytes);
  await read(null, 'mangoes', 403);

  await commit('farmer', [updateProduct('legacy', { priceCents: 15500 })]);
  await commit('farmer', [updateProduct('legacy', { imageUrl: 'https://example.com/edited.jpg' })], false);
  await commit('farmer', [updateProduct('mangoes', { priceCents: 15500 })]);
  assert.equal((await read('customer', 'mangoes', 200)).imageVersion.stringValue, first);

  const replacement = [
    updateProduct('mangoes', { imageVersion: second }),
    photoWrite('mangoes', second),
  ];
  await commit('other', replacement, false);
  await commit('farmer', [replacement[0]], false);
  await commit('farmer', [replacement[1]], false);
  await commit('farmer', replacement);
  assert.equal((await read('customer', 'mangoes', 200)).imageVersion.stringValue, second);

  const archive = updateProduct('mangoes', { archived: true, available: false },
    ['archived', 'available', 'imageVersion']);
  const deletePhoto = { delete: `${database}/documents/productImages/mangoes` };
  await commit('farmer', [deletePhoto], false);
  await commit('other', [archive, deletePhoto], false);
  await commit('farmer', [archive], false);
  await commit('farmer', [archive, deletePhoto]);
  await read('customer', 'mangoes', 403);
});

test('official market prices allow profiled readers and deny client writes', async () => {
  const path = 'marketPrices/latest';
  await commit('owner', [
    write('users/price-farmer', { role: 'farmer' }),
    write('users/price-customer', { role: 'customer' }),
    write(path, { schema: 1 }),
  ]);
  for (const [uid, status] of [['price-farmer', 200], ['price-customer', 200],
    ['unprofiled', 403], [null, 403]]) {
    const response = await fetch(`${root}/${path}`, { headers: headers(uid) });
    assert.equal(response.status, status, await response.text());
  }
  for (const uid of ['price-farmer', 'price-customer']) {
    await commit(uid, [write(path, { schema: 2 })], false);
    await commit(uid, [{ delete: `${database}/documents/${path}` }], false);
    const response = await fetch(`${root}/marketPrices`, { headers: headers(uid) });
    assert.equal(response.status, 403, await response.text());
  }
});
