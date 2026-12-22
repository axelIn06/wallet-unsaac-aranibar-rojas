import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import test, { after, before, beforeEach } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const PROJECT_ID = 'demo-wallet-unsaac';
const RULES_PATH = resolve(import.meta.dirname, '..', 'firestore.rules');

let testEnv;

function validMovement(uid, overrides = {}) {
  return {
    title: 'Menú universitario',
    category: 'Alimentación',
    amount: 12.5,
    type: 'expense',
    date: Timestamp.fromDate(new Date('2026-12-14T12:00:00Z')),
    deletedAt: null,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    createdBy: uid,
    ...overrides,
  };
}

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
});

after(async () => {
  await testEnv.cleanup();
});

test('usuario autenticado crea y lee su propio movimiento válido', async () => {
  const aliceDb = testEnv.authenticatedContext('alice').firestore();
  const ref = doc(aliceDb, 'users/alice/transactions/tx-1');

  await assertSucceeds(setDoc(ref, validMovement('alice')));
  await assertSucceeds(getDoc(ref));
});

test('usuario autenticado no puede leer ni editar movimientos de otro usuario', async () => {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const adminDb = ctx.firestore();
    await setDoc(doc(adminDb, 'users/alice/transactions/tx-1'), {
      title: 'Beca',
      category: 'Beca',
      amount: 500,
      type: 'income',
      date: Timestamp.fromDate(new Date('2026-12-10T10:00:00Z')),
      deletedAt: null,
      createdAt: Timestamp.fromDate(new Date('2026-12-10T10:00:00Z')),
      updatedAt: Timestamp.fromDate(new Date('2026-12-10T10:00:00Z')),
      createdBy: 'alice',
    });
  });

  const bobDb = testEnv.authenticatedContext('bob').firestore();
  const aliceRef = doc(bobDb, 'users/alice/transactions/tx-1');

  await assertFails(getDoc(aliceRef));
  await assertFails(updateDoc(aliceRef, { title: 'Alterado', updatedAt: serverTimestamp() }));
  await assertFails(deleteDoc(aliceRef));
});

test('acceso anónimo es rechazado en lectura y escritura', async () => {
  const anonDb = testEnv.unauthenticatedContext().firestore();
  const ref = doc(anonDb, 'users/alice/transactions/tx-anon');

  await assertFails(getDoc(ref));
  await assertFails(setDoc(ref, validMovement('alice')));
});

test('rechaza datos inválidos: monto <= 0, tipo desconocido o suplantación de createdBy', async () => {
  const aliceDb = testEnv.authenticatedContext('alice').firestore();

  await assertFails(
    setDoc(
      doc(aliceDb, 'users/alice/transactions/bad-amount'),
      validMovement('alice', { amount: -5 }),
    ),
  );
  await assertFails(
    setDoc(
      doc(aliceDb, 'users/alice/transactions/bad-type'),
      validMovement('alice', { type: 'transfer' }),
    ),
  );
  await assertFails(
    setDoc(
      doc(aliceDb, 'users/alice/transactions/bad-author'),
      validMovement('alice', { createdBy: 'bob' }),
    ),
  );
});
