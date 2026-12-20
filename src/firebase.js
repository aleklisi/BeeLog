// Import the functions you need from the SDKs you need
import { initializeApp } from "firebase/app";
import { getAnalytics, isSupported, logEvent, setAnalyticsCollectionEnabled, setUserProperties } from "firebase/analytics";
import { getAuth, GoogleAuthProvider, signInWithPopup, signInWithEmailAndPassword, createUserWithEmailAndPassword, signOut, deleteUser, connectAuthEmulator } from "firebase/auth";
import { getFirestore, collection, doc, getDoc, setDoc, addDoc, updateDoc, deleteDoc, deleteField, arrayRemove, query, where, orderBy, limit, getDocs, getCountFromServer, onSnapshot, runTransaction, Timestamp, increment, writeBatch, connectFirestoreEmulator } from "firebase/firestore";

// Firebase environment selection: VITE_FIREBASE_ENV=dev (default) | prod
const isProd = import.meta.env.VITE_FIREBASE_ENV === 'prod';
const deploymentName = isProd ? 'prod' : 'dev';

// Your web app's Firebase configuration using Vite environment variables
const firebaseConfig = {
  apiKey: isProd
    ? import.meta.env.VITE_FIREBASE_API_KEY_PROD
    : import.meta.env.VITE_FIREBASE_API_KEY || "AIzaSyBPtzXqSclzeMaRvV7WZnewJdH16lKCj88",
  authDomain: isProd
    ? import.meta.env.VITE_FIREBASE_AUTH_DOMAIN_PROD
    : import.meta.env.VITE_FIREBASE_AUTH_DOMAIN || "beelog-4ec14.firebaseapp.com",
  projectId: isProd
    ? import.meta.env.VITE_FIREBASE_PROJECT_ID_PROD || "bee-log-prod"
    : import.meta.env.VITE_FIREBASE_PROJECT_ID || "beelog-4ec14",
  storageBucket: isProd
    ? import.meta.env.VITE_FIREBASE_STORAGE_BUCKET_PROD
    : import.meta.env.VITE_FIREBASE_STORAGE_BUCKET || "beelog-4ec14.firebasestorage.app",
  messagingSenderId: isProd
    ? import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID_PROD
    : import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID || "463631392264",
  appId: isProd
    ? import.meta.env.VITE_FIREBASE_APP_ID_PROD
    : import.meta.env.VITE_FIREBASE_APP_ID || "1:463631392264:web:fab829b78cd5b4bfe23bbd",
  measurementId: isProd
    ? import.meta.env.VITE_FIREBASE_MEASUREMENT_ID_PROD
    : import.meta.env.VITE_FIREBASE_MEASUREMENT_ID || "G-VR1CYQ0V4V"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);
const googleProvider = new GoogleAuthProvider();

// Google Identity Services client ID przycisku logowania (frontend/src/index.js).
// Kazdy projekt Firebase ma wlasny klient OAuth: dev uzywa fallbacku ponizej,
// prod wymaga VITE_GOOGLE_CLIENT_ID_PROD z konsoli projektu bee-log-prod.
const googleClientId = isProd
  ? import.meta.env.VITE_GOOGLE_CLIENT_ID_PROD
  : import.meta.env.VITE_GOOGLE_CLIENT_ID || "463631392264-t76kj0hsba8utbq52privcvhoh9m2qii.apps.googleusercontent.com";

// Opt-in emulator wiring for the opt-in load tests (`make load_test`).
// The application never connects to emulators unless the build explicitly
// requests it, so production behaviour is unchanged.
if (import.meta.env.VITE_USE_EMULATOR === "true") {
  const host = import.meta.env.VITE_FIREBASE_EMULATOR_HOST || "127.0.0.1";
  const firestorePort = Number(import.meta.env.VITE_FIREBASE_EMULATOR_FIRESTORE_PORT || 8080);
  const authPort = Number(import.meta.env.VITE_FIREBASE_EMULATOR_AUTH_PORT || 9099);
  connectFirestoreEmulator(db, host, firestorePort);
  connectAuthEmulator(auth, `http://${host}:${authPort}`, { disableWarnings: true });
}

export { 
  app, 
  auth, 
  db, 
  deploymentName,
  getAnalytics,
  isSupported,
  logEvent,
  setAnalyticsCollectionEnabled,
  setUserProperties,
  deleteUser,
  googleProvider,
  googleClientId,
  signInWithPopup, 
  signInWithEmailAndPassword, 
  createUserWithEmailAndPassword, 
  signOut,
  collection,
  doc,
  getDoc,
  setDoc,
  addDoc,
  updateDoc,
  deleteDoc,
  deleteField,
  arrayRemove,
  query,
  where,
  orderBy,
  limit,
  getDocs,
  getCountFromServer,
  onSnapshot,
  runTransaction,
  Timestamp,
  increment,
  writeBatch
};
