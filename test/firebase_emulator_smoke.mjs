import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const projectId = 'demo-ashkir-restaurants';
const productId = `menu-smoke-${randomUUID()}`;
const databaseRoot =
  `http://127.0.0.1:8080/v1/projects/${projectId}/databases/(default)/documents`;

async function expectOk(response, action) {
  if (!response.ok) {
    throw new Error(`${action} failed (${response.status}): ${await response.text()}`);
  }
  return response;
}

try {
  const product = `${databaseRoot}/products?documentId=${productId}`;
  await expectOk(
    await fetch(product, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: 'Emulator Test Meal' },
          price: { doubleValue: 12.5 },
          description: { stringValue: 'Isolated emulator test' },
          category: { stringValue: 'Pizza' },
          image: { stringValue: 'https://example.test/menu-meal.jpg' },
        },
      }),
    }),
    'Firestore create',
  );

  const itemUrl = `${databaseRoot}/products/${productId}`;
  const updated = await fetch(
    `${itemUrl}?updateMask.fieldPaths=name&updateMask.fieldPaths=price`,
    {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fields: {
          name: { stringValue: 'Updated Emulator Meal' },
          price: { doubleValue: 15 },
        },
      }),
    },
  );
  await expectOk(updated, 'Firestore update');
  const item = await (await expectOk(await fetch(itemUrl), 'Firestore read')).json();
  assert.equal(item.fields.name.stringValue, 'Updated Emulator Meal');
  assert.equal(item.fields.price.doubleValue, 15);

  await expectOk(await fetch(itemUrl, { method: 'DELETE' }), 'Firestore delete');
  console.log('Isolated Firestore emulator CRUD checks passed.');
} catch (error) {
  await fetch(`${databaseRoot}/products/${productId}`, { method: 'DELETE' });
  throw error;
}
