import {
  addDoc,
  arrayRemove,
  clearIndexedDbPersistence,
  collection,
  connectFirestoreEmulator,
  deleteDoc,
  deleteField,
  doc,
  getCountFromServer,
  getDoc,
  getDocs,
  increment,
  initializeFirestore,
  limit,
  memoryLocalCache,
  onSnapshot,
  orderBy,
  persistentLocalCache,
  persistentMultipleTabManager,
  query,
  runTransaction,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch
} from "firebase/firestore";
import { app } from "./firebaseCore.js";

export function createFirestoreInstance(firebaseApp, deps = {}) {
  const {
    init = initializeFirestore,
    persistentCache = persistentLocalCache,
    multiTabManager = persistentMultipleTabManager,
    memoryCache = memoryLocalCache,
    useEmulator = import.meta.env.VITE_USE_EMULATOR === "true",
    isE2E = typeof window !== "undefined" && Boolean(window.__E2E__),
    logger = console
  } = deps;

  if (useEmulator || isE2E) {
    return {
      db: init(firebaseApp, { localCache: memoryCache() }),
      persistenceMode: "memory"
    };
  }

  try {
    const db = init(firebaseApp, {
      localCache: persistentCache({ tabManager: multiTabManager() })
    });
    return { db, persistenceMode: "persistent" };
  } catch (error) {
    logger?.warn?.(
      "BeeLog Firestore persistent cache unavailable; falling back to memoryLocalCache:",
      error?.message || error
    );
    return {
      db: init(firebaseApp, { localCache: memoryCache() }),
      persistenceMode: "memory"
    };
  }
}

const firestoreInit = createFirestoreInstance(app);
export const db = firestoreInit.db;
export const persistenceMode = firestoreInit.persistenceMode;

if (import.meta.env.VITE_USE_EMULATOR === "true") {
  const host = import.meta.env.VITE_FIREBASE_EMULATOR_HOST || "127.0.0.1";
  const firestorePort = Number(import.meta.env.VITE_FIREBASE_EMULATOR_FIRESTORE_PORT || 8080);
  connectFirestoreEmulator(db, host, firestorePort);
}

export async function clearOfflinePersistence() {
  if (persistenceMode !== "persistent") return { cleared: false, reason: "memory-cache" };
  try {
    await clearIndexedDbPersistence(db);
    return { cleared: true, reason: null };
  } catch (error) {
    // Clearing IndexedDB while tabs/listeners are active rejects with failed-precondition;
    // sign-out must still complete cleanly.
    return { cleared: false, reason: error?.code || error?.message || "unknown" };
  }
}

export {
  addDoc,
  arrayRemove,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getCountFromServer,
  getDoc,
  getDocs,
  increment,
  limit,
  onSnapshot,
  orderBy,
  query,
  runTransaction,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch
};
