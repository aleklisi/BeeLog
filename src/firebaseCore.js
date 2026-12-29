import { initializeApp } from "firebase/app";

// Firebase environment selection: VITE_FIREBASE_ENV=dev (default) | prod
export const isProd = import.meta.env.VITE_FIREBASE_ENV === 'prod';
export const deploymentName = isProd ? 'prod' : 'dev';

export const firebaseConfig = {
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

export const app = initializeApp(firebaseConfig);

// Google Identity Services client ID przycisku logowania (frontend/src/js/auth.mjs).
// Kazdy projekt Firebase ma wlasny klient OAuth: dev uzywa fallbacku ponizej,
// prod wymaga VITE_GOOGLE_CLIENT_ID_PROD z konsoli projektu bee-log-prod.
export const googleClientId = isProd
  ? import.meta.env.VITE_GOOGLE_CLIENT_ID_PROD
  : import.meta.env.VITE_GOOGLE_CLIENT_ID || "463631392264-t76kj0hsba8utbq52privcvhoh9m2qii.apps.googleusercontent.com";
