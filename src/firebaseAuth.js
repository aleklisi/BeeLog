import {
  browserLocalPersistence,
  browserSessionPersistence,
  connectAuthEmulator,
  deleteUser,
  GoogleAuthProvider,
  indexedDBLocalPersistence,
  initializeAuth,
  onAuthStateChanged,
  signInWithCredential,
  signInWithEmailAndPassword,
  signOut
} from "firebase/auth";
import { app } from "./firebaseCore.js";

// Initialize Auth WITHOUT browserPopupRedirectResolver so mobile browsers
// do not eagerly load __/auth/iframe.js and relyingparty/getProjectConfig.
// If popup/redirect sign-in is ever added in the future, explicitly pass
// browserPopupRedirectResolver here.
export const auth = initializeAuth(app, {
  persistence: [
    indexedDBLocalPersistence,
    browserLocalPersistence,
    browserSessionPersistence
  ]
});

if (import.meta.env.VITE_USE_EMULATOR === "true") {
  const host = import.meta.env.VITE_FIREBASE_EMULATOR_HOST || "127.0.0.1";
  const authPort = Number(import.meta.env.VITE_FIREBASE_EMULATOR_AUTH_PORT || 9099);
  connectAuthEmulator(auth, `http://${host}:${authPort}`, { disableWarnings: true });
}

export {
  deleteUser,
  GoogleAuthProvider,
  onAuthStateChanged,
  signInWithCredential,
  signInWithEmailAndPassword,
  signOut
};
