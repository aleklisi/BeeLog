// Compatibility barrel module. Entry-path modules import from firebaseCore.js,
// firebaseAuth.js, firebaseFirestore.js, and firebaseAnalytics.js directly so
// Firestore and Analytics stay out of the initial entry and auth chunks.
export { app, deploymentName, firebaseConfig, googleClientId, isProd } from "./firebaseCore.js";
export {
  auth,
  deleteUser,
  GoogleAuthProvider,
  onAuthStateChanged,
  signInWithCredential,
  signInWithEmailAndPassword,
  signOut
} from "./firebaseAuth.js";
export {
  addDoc,
  arrayRemove,
  collection,
  db,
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
} from "./firebaseFirestore.js";
export {
  getAnalytics,
  isSupported,
  logEvent,
  setAnalyticsCollectionEnabled,
  setUserProperties
} from "./firebaseAnalytics.js";
