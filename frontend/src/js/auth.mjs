import { app as firebaseApp, googleClientId } from '../../../src/firebaseCore.js';
import {
    auth,
    deleteUser,
    GoogleAuthProvider,
    onAuthStateChanged,
    signInWithCredential,
    signInWithEmailAndPassword,
    signOut
} from '../../../src/firebaseAuth.js';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { releaseAllSubscriptions } from './subscriptions.mjs';

if (import.meta.env.VITE_USE_EMULATOR === "true") {
    window.__beelogEmulatorSignIn = (email, password) => signInWithEmailAndPassword(auth, email, password);
}

let firestorePromise = null;
function loadFirestore() {
    if (!firestorePromise) firestorePromise = import('../../../src/firebaseFirestore.js');
    return firestorePromise;
}

let app;
let runResets = () => {};

let isFirebaseAuthenticated = Boolean(auth.currentUser);
let authReady = false;
let gsiScriptLoading = false;
let authReadyTimeoutId = null;
const AUTH_READY_TIMEOUT_MS = 5000;

function ensureGsiScriptLoaded() {
    if (!authReady || isFirebaseAuthenticated) return;
    if (window.google?.accounts?.id || gsiScriptLoading) return;
    const existing = document.querySelector('script[src="https://accounts.google.com/gsi/client"]');
    if (existing) {
        gsiScriptLoading = true;
        existing.addEventListener('load', () => {
            gsiScriptLoading = false;
            renderGoogleSignInButton();
        }, { once: true });
        return;
    }
    gsiScriptLoading = true;
    const script = document.createElement('script');
    script.src = 'https://accounts.google.com/gsi/client';
    script.async = true;
    script.defer = true;
    script.addEventListener('load', () => {
        gsiScriptLoading = false;
        renderGoogleSignInButton();
    }, { once: true });
    script.addEventListener('error', () => {
        gsiScriptLoading = false;
    }, { once: true });
    document.head.appendChild(script);
}

function renderGoogleSignInButton() {
    if (!authReady || isFirebaseAuthenticated) return;
    const container = document.getElementById('google-signin-button');
    if (!container) return;
    if (!window.google?.accounts?.id) {
        ensureGsiScriptLoaded();
        return;
    }
    if (container.dataset.googleButtonRendered === 'true' && container.childElementCount > 0) return;

    window.google.accounts.id.initialize({
        client_id: googleClientId,
        callback: async ({ credential }) => {
            try {
                const firebaseCredential = GoogleAuthProvider.credential(credential);
                await signInWithCredential(auth, firebaseCredential);
            } catch (error) {
                app?.ports?.operationError?.send(error.message);
            }
        }
    });
    window.google.accounts.id.renderButton(container, {
        type: 'standard',
        theme: 'filled_blue',
        size: 'large',
        text: 'signin_with',
        shape: 'rectangular',
        logo_alignment: 'left',
        locale: savedLanguage === 'en' ? 'en' : 'pl'
    });
    container.dataset.googleButtonRendered = 'true';
}

new MutationObserver(renderGoogleSignInButton).observe(document.body, {
    childList: true,
    subtree: true
});

export const savedDarkMode = localStorage.getItem('beelog_darkMode') === 'true';
export const savedLanguage = localStorage.getItem('beelog_language') === 'en' ? 'en' : 'pl';

export function applyDarkMode(enabled) {
    document.documentElement.classList.toggle('dark', Boolean(enabled));
}

applyDarkMode(savedDarkMode);

let savedConsent = null;
try {
    const rawConsent = localStorage.getItem('beelog_consent');
    if (rawConsent) savedConsent = JSON.parse(rawConsent);
} catch (e) {}
export const consentDecided = savedConsent !== null && typeof savedConsent === 'object';
export const consentAnalytics = savedConsent ? Boolean(savedConsent.analytics) : false;

let analyticsModule = null;
let analyticsInstance = null;
let analyticsInitPromise = null;
let analyticsIdleHandle = null;
let analyticsIdleKind = null;
let analyticsRafId = null;
let latestAnalyticsConsent = consentAnalytics;
let latestUserProperties = {
    app_language: savedLanguage,
    uses_queen_rearing: 'false',
    uses_mating_hives: 'false',
    uses_commercial_hives: 'false'
};
const MAX_PENDING_ANALYTICS_EVENTS = 100;
const pendingAnalyticsEvents = [];
const analyticsEventsLog = [];
let analyticsLastUserProperties = null;
window.__beelogAnalyticsEvents = analyticsEventsLog;
window.__beelogAnalyticsUserProperties = () => analyticsLastUserProperties;
window.__beelogAnalyticsState = {
    initialized: false,
    collectionEnabled: false
};

function updateAnalyticsStateGlobal() {
    window.__beelogAnalyticsState = {
        initialized: Boolean(analyticsInstance),
        collectionEnabled: Boolean(analyticsInstance && latestAnalyticsConsent)
    };
}

function cancelScheduledAnalyticsInit() {
    if (analyticsRafId !== null && typeof window.cancelAnimationFrame === 'function') {
        window.cancelAnimationFrame(analyticsRafId);
    }
    analyticsRafId = null;
    if (analyticsIdleHandle !== null) {
        if (analyticsIdleKind === 'idle' && typeof window.cancelIdleCallback === 'function') {
            window.cancelIdleCallback(analyticsIdleHandle);
        } else {
            window.clearTimeout(analyticsIdleHandle);
        }
    }
    analyticsIdleHandle = null;
    analyticsIdleKind = null;
}

function flushAnalyticsUserProperties() {
    if (!latestAnalyticsConsent || !analyticsInstance || !analyticsModule) return;
    try {
        analyticsModule.setUserProperties(analyticsInstance, latestUserProperties);
        analyticsLastUserProperties = { ...latestUserProperties };
    } catch (e) {}
}

function sendAnalyticsEventNow(eventName, safeParams) {
    if (!latestAnalyticsConsent || !analyticsInstance || !analyticsModule) return;
    try {
        analyticsModule.logEvent(analyticsInstance, eventName, safeParams);
        analyticsEventsLog.push({ eventName, params: safeParams });
    } catch (e) {}
}

function flushPendingAnalyticsEvents() {
    if (!latestAnalyticsConsent || !analyticsInstance || !analyticsModule) return;
    const queued = pendingAnalyticsEvents.splice(0, pendingAnalyticsEvents.length);
    for (const item of queued) {
        sendAnalyticsEventNow(item.eventName, item.params);
    }
}

function trackAnalyticsEvent(eventName, params) {
    if (!latestAnalyticsConsent) return;
    const safeParams = params && typeof params === 'object' ? { ...params } : {};
    if (!analyticsInstance || !analyticsModule) {
        if (pendingAnalyticsEvents.length >= MAX_PENDING_ANALYTICS_EVENTS) {
            pendingAnalyticsEvents.shift();
        }
        pendingAnalyticsEvents.push({ eventName, params: safeParams });
        return;
    }
    sendAnalyticsEventNow(eventName, safeParams);
}

function setAnalyticsUserProperties(props) {
    if (!props || typeof props !== 'object') return;
    latestUserProperties = { ...latestUserProperties, ...props };
    if (!latestAnalyticsConsent || !analyticsInstance || !analyticsModule) return;
    flushAnalyticsUserProperties();
}

async function initializeAnalyticsIfAllowed() {
    cancelScheduledAnalyticsInit();
    if (!latestAnalyticsConsent) {
        pendingAnalyticsEvents.length = 0;
        updateAnalyticsStateGlobal();
        return null;
    }
    if (!analyticsInstance) {
        if (!analyticsInitPromise) {
            analyticsInitPromise = import('../../../src/firebaseAnalytics.js')
                .then(async (mod) => {
                    if (!latestAnalyticsConsent) {
                        pendingAnalyticsEvents.length = 0;
                        return null;
                    }
                    const supported = await mod.isSupported();
                    if (!supported || !latestAnalyticsConsent) {
                        if (!latestAnalyticsConsent) pendingAnalyticsEvents.length = 0;
                        return null;
                    }
                    analyticsModule = mod;
                    return mod.getAnalytics(firebaseApp);
                })
                .catch(() => null)
                .then((instance) => {
                    if (!instance) analyticsInitPromise = null;
                    return instance;
                });
        }
        analyticsInstance = await analyticsInitPromise;
    }
    if (analyticsInstance && analyticsModule) {
        try {
            analyticsModule.setAnalyticsCollectionEnabled(analyticsInstance, latestAnalyticsConsent);
        } catch (e) {}
        if (latestAnalyticsConsent) {
            flushAnalyticsUserProperties();
            flushPendingAnalyticsEvents();
        } else {
            pendingAnalyticsEvents.length = 0;
        }
    }
    updateAnalyticsStateGlobal();
    return analyticsInstance;
}

function scheduleAnalyticsInit() {
    if (analyticsInstance || analyticsIdleHandle !== null || analyticsRafId !== null) return;
    if (!latestAnalyticsConsent) return;
    const runIdle = () => {
        analyticsRafId = null;
        if (!latestAnalyticsConsent) {
            pendingAnalyticsEvents.length = 0;
            updateAnalyticsStateGlobal();
            return;
        }
        if (typeof window.requestIdleCallback === 'function') {
            analyticsIdleKind = 'idle';
            analyticsIdleHandle = window.requestIdleCallback(() => {
                analyticsIdleHandle = null;
                analyticsIdleKind = null;
                initializeAnalyticsIfAllowed();
            }, { timeout: 2000 });
        } else {
            analyticsIdleKind = 'timeout';
            analyticsIdleHandle = window.setTimeout(() => {
                analyticsIdleHandle = null;
                analyticsIdleKind = null;
                initializeAnalyticsIfAllowed();
            }, 50);
        }
    };
    if (typeof window.requestAnimationFrame === 'function') {
        analyticsRafId = window.requestAnimationFrame(runIdle);
    } else {
        runIdle();
    }
}

async function syncAnalyticsConsent(enabled, { immediate = false } = {}) {
    const shouldEnable = Boolean(enabled);
    latestAnalyticsConsent = shouldEnable;
    if (!shouldEnable) {
        cancelScheduledAnalyticsInit();
        pendingAnalyticsEvents.length = 0;
        if (analyticsInstance && analyticsModule) {
            try {
                analyticsModule.setAnalyticsCollectionEnabled(analyticsInstance, false);
            } catch (e) {}
        }
        updateAnalyticsStateGlobal();
        return;
    }
    if (analyticsInstance && analyticsModule) {
        try {
            analyticsModule.setAnalyticsCollectionEnabled(analyticsInstance, true);
        } catch (e) {}
        flushAnalyticsUserProperties();
        flushPendingAnalyticsEvents();
        updateAnalyticsStateGlobal();
        return;
    }
    if (immediate) {
        await initializeAnalyticsIfAllowed();
    } else {
        scheduleAnalyticsInit();
        updateAnalyticsStateGlobal();
    }
}

if (consentAnalytics) {
    scheduleAnalyticsInit();
}

function clearAuthReadyTimeout() {
    if (authReadyTimeoutId !== null) {
        window.clearTimeout(authReadyTimeoutId);
        authReadyTimeoutId = null;
    }
}

export function register(ctx) {
    app = ctx.app;
    if (typeof ctx.runResets === 'function') runResets = ctx.runResets;

    if (window.__E2E__ && app.ports?.authStateChanged?.send) {
        const originalAuthSend = app.ports.authStateChanged.send.bind(app.ports.authStateChanged);
        app.ports.authStateChanged.send = (payload) => {
            if (payload && payload.uid) {
                window.__E2E_AUTH_SEEN__ = true;
            }
            return originalAuthSend(payload);
        };
    }

    if (app.ports && app.ports.jsSaveConsent) {
        app.ports.jsSaveConsent.subscribe(consent => {
            const analyticsEnabled = Boolean(consent.analytics);
            localStorage.setItem('beelog_consent', JSON.stringify({
                necessary: true,
                analytics: analyticsEnabled,
                decidedAt: new Date().toISOString()
            }));
            syncAnalyticsConsent(analyticsEnabled, { immediate: true });
        });
    }

    if (app.ports && app.ports.jsTrackAnalyticsEvent) {
        app.ports.jsTrackAnalyticsEvent.subscribe(({ eventName, params }) => {
            trackAnalyticsEvent(eventName, params);
        });
    }

    if (app.ports && app.ports.jsSetAnalyticsUserProperties) {
        app.ports.jsSetAnalyticsUserProperties.subscribe(props => {
            setAnalyticsUserProperties({
                app_language: props.appLanguage === 'en' ? 'en' : 'pl',
                uses_queen_rearing: String(props.usesQueenRearing),
                uses_mating_hives: String(props.usesMatingHives),
                uses_commercial_hives: String(props.usesCommercialHives)
            });
        });
    }

    function normalizeEmail(email) {
        return String(email || '').trim().toLowerCase();
    }

    async function resolveRealAccess(user) {
        const email = user.email || '';
        const { db, doc, getDoc } = await loadFirestore();
        let configSnap;
        try {
            configSnap = await getDoc(doc(db, 'config', 'accessControl'));
        } catch (error) {
            return { status: 'config-error', email, adminEmail: '' };
        }
        if (!configSnap.exists()) {
            return { status: 'config-error', email, adminEmail: '' };
        }
        const config = configSnap.data() || {};
        const adminEmail = typeof config.admin === 'string' ? config.admin.trim() : '';
        if (typeof config.enabled !== 'boolean') {
            return { status: 'config-error', email, adminEmail };
        }
        if (config.enabled === false) {
            return { status: 'allowed', email, adminEmail };
        }
        const normalizedEmail = normalizeEmail(email);
        if (!normalizedEmail) {
            return { status: 'denied', email, adminEmail };
        }
        try {
            const allowedSnap = await getDoc(doc(db, 'allowedEmails', normalizedEmail));
            return allowedSnap.exists()
                ? { status: 'allowed', email, adminEmail }
                : { status: 'denied', email, adminEmail };
        } catch (error) {
            return { status: 'config-error', email, adminEmail };
        }
    }

    function resolveE2EAccess(email, allowlist) {
        const adminEmail = typeof allowlist?.admin === 'string' ? allowlist.admin.trim() : '';
        if (!allowlist) return { status: 'allowed', email, adminEmail };
        if (allowlist.missing === true || allowlist.configError === true) {
            return { status: 'config-error', email, adminEmail };
        }
        if (typeof allowlist.enabled !== 'boolean') {
            return { status: 'config-error', email, adminEmail };
        }
        if (allowlist.enabled === false) {
            return { status: 'allowed', email, adminEmail };
        }
        const emails = Array.isArray(allowlist.emails) ? allowlist.emails.map(normalizeEmail) : [];
        return emails.includes(normalizeEmail(email))
            ? { status: 'allowed', email, adminEmail }
            : { status: 'denied', email, adminEmail };
    }

    function deliverAccessDecision(result, uid) {
        clearAuthReadyTimeout();
        authReady = true;
        if (result.status === 'allowed') {
            isFirebaseAuthenticated = true;
            document.getElementById('google-signin-button')?.replaceChildren();
            if (window.__E2E__) {
                window.__E2E_AUTH_SEEN__ = true;
            }
            app.ports.authStateChanged.send({
                uid,
                email: result.email || ''
            });
            return;
        }
        isFirebaseAuthenticated = false;
        releaseAllSubscriptions();
        runResets();
        const payload = { email: result.email || '', adminEmail: result.adminEmail || '' };
        if (result.status === 'denied') {
            app.ports.accessDenied.send(payload);
        } else {
            app.ports.accessConfigError.send(payload);
        }
    }

    function fallbackToLoggedOut() {
        clearAuthReadyTimeout();
        if (authReady) return;
        authReady = true;
        isFirebaseAuthenticated = false;
        if (window.__E2E__ && window.__E2E_AUTH_SEEN__) return;
        releaseAllSubscriptions();
        runResets();
        app.ports.authStateChanged.send({ uid: '', email: '' });
        requestAnimationFrame(renderGoogleSignInButton);
    }

    let accessCheckToken = 0;

    authReadyTimeoutId = window.setTimeout(fallbackToLoggedOut, AUTH_READY_TIMEOUT_MS);

    if (typeof auth.authStateReady === 'function') {
        auth.authStateReady().catch(() => {
            fallbackToLoggedOut();
        });
    }

    // Auth state observer
    onAuthStateChanged(auth, (user) => {
        clearAuthReadyTimeout();
        const token = ++accessCheckToken;
        if (user) {
            isFirebaseAuthenticated = true;
            document.getElementById('google-signin-button')?.replaceChildren();
        }
        if (window.__E2E__) {
            if (!window.__E2E_AUTH_SEEN__) {
                let handledSavedAuth = false;
                try {
                    const savedAuth = JSON.parse(localStorage.getItem('__E2E_AUTH__') || 'null');
                    if (savedAuth && savedAuth.uid) {
                        handledSavedAuth = true;
                        const result = resolveE2EAccess(savedAuth.email || '', getE2EState().allowlist);
                        deliverAccessDecision(result, savedAuth.uid);
                    }
                } catch (e) {}
                if (!handledSavedAuth) {
                    authReady = true;
                    isFirebaseAuthenticated = false;
                    app.ports.authStateChanged.send({ uid: '', email: '' });
                    requestAnimationFrame(renderGoogleSignInButton);
                }
            } else {
                authReady = true;
            }
            return;
        }
        if (user) {
            resolveRealAccess(user).then((result) => {
                if (token !== accessCheckToken) return;
                if (auth.currentUser?.uid !== user.uid) return;
                deliverAccessDecision(result, user.uid);
            }).catch(() => {
                if (token !== accessCheckToken) return;
                authReady = true;
                isFirebaseAuthenticated = false;
                releaseAllSubscriptions();
                runResets();
                app.ports.accessConfigError.send({ email: user.email || '', adminEmail: '' });
            });
        } else {
            authReady = true;
            isFirebaseAuthenticated = false;
            releaseAllSubscriptions();
            runResets();
            app.ports.authStateChanged.send({
                uid: "",
                email: ""
            });
            requestAnimationFrame(renderGoogleSignInButton);
        }
    });

    // Outgoing port handlers from Elm
    app.ports.jsLogout.subscribe(async () => {
        if (window.__E2E__) {
            window.__E2E_AUTH_SEEN__ = false;
            try { localStorage.removeItem('__E2E_AUTH__'); } catch (e) {}
        }
        authReady = true;
        isFirebaseAuthenticated = false;
        releaseAllSubscriptions();
        runResets();
        if (firestorePromise) {
            try {
                const { clearOfflinePersistence } = await loadFirestore();
                await clearOfflinePersistence?.();
            } catch (e) {}
        }
        try {
            await signOut(auth);
        } catch (error) {
            app.ports.operationError.send(error.message);
        } finally {
            requestAnimationFrame(renderGoogleSignInButton);
        }
    });

    app.ports.jsDeleteAccount.subscribe(async (confirmation) => {
        if (window.__E2E__) {
            const isEnglish = localStorage.getItem('beelog_language') === 'en';
            if (confirmation !== 'Tak, usuwam konto!') {
                app.ports.accountDeletionResult.send({
                    success: false,
                    error: isEnglish ? 'The confirmation phrase is incorrect.' : 'Wpisana fraza jest nieprawidłowa.'
                });
                return;
            }
            const state = getE2EState();
            const current = window.__E2E_CURRENT_USER__ || null;
            const deletingUid = current?.uid || auth.currentUser?.uid || '';
            const slug = state.publicProfileSlugs?.[deletingUid];
            state.publicProfiles = (state.publicProfiles || []).filter(profile => profile.slug !== slug);
            if (state.publicProfileSlugs) delete state.publicProfileSlugs[deletingUid];
            if (deletingUid) {
                state.apiaries = (state.apiaries || []).filter(apiary => {
                    if (deletingUid && apiary.adminId === deletingUid) return false;
                    return true;
                });
                if (state.hives && deletingUid) {
                    Object.keys(state.hives).forEach(apiaryId => {
                        if (!state.apiaries.some(apiary => apiary.id === apiaryId)) delete state.hives[apiaryId];
                    });
                }
            }
            if ((state.apiaries || []).length === 0) {
                localStorage.removeItem('__E2E_STATE__');
            } else {
                saveE2EState(state);
            }
            window.__E2E_CURRENT_USER__ = null;
            app.ports.accountDeletionResult.send({ success: true, error: '' });
            return;
        }
        try {
            if (confirmation !== 'Tak, usuwam konto!') {
                throw Object.assign(new Error('Invalid confirmation phrase.'), { code: 'invalid-confirmation' });
            }
            const user = auth.currentUser;
            if (!user) throw new Error('No authenticated user.');
            releaseAllSubscriptions();
            const { db, collection, doc, getDoc, updateDoc, deleteDoc, deleteField, query, where, getDocs } = await loadFirestore();

            const removeCollection = async (collectionRef) => {
                const snapshot = await getDocs(collectionRef);
                await Promise.all(snapshot.docs.map((item) => deleteDoc(item.ref)));
            };

            const uid = user.uid;
            const userRef = doc(db, 'users', uid);
            const userSnapshot = await getDoc(userRef);
            const publicProfileSlug = userSnapshot.data()?.publicProfileSlug;
            if (publicProfileSlug) {
                await deleteDoc(doc(db, 'publicProfiles', publicProfileSlug));
                await updateDoc(userRef, { publicProfileSlug: deleteField() });
            }
            const apiaries = await getDocs(query(collection(db, 'pasieczyska'), where('adminId', '==', uid)));
            for (const apiary of apiaries.docs) {
                const hives = await getDocs(query(collection(db, 'hives'), where('apiaryId', '==', apiary.id)));
                for (const hive of hives.docs) {
                    await removeCollection(collection(db, 'hives', hive.id, 'notes'));
                    await deleteDoc(hive.ref);
                }
                await deleteDoc(apiary.ref);
            }

            for (const name of ['breederQueens', 'starterColonies', 'finisherColonies', 'breedingFrames', 'rearingBatches']) {
                await removeCollection(query(collection(db, name), where('userId', '==', uid)));
                await removeCollection(collection(db, 'users', uid, name));
            }
            await removeCollection(collection(db, 'users', uid, 'rearingSequences'));
            await deleteDoc(doc(db, 'users', uid));
            await deleteUser(user);
            try {
                const { clearOfflinePersistence } = await loadFirestore();
                await clearOfflinePersistence?.();
            } catch (e) {}
            app.ports.accountDeletionResult.send({ success: true, error: '' });
        } catch (error) {
            const isEnglish = localStorage.getItem('beelog_language') === 'en';
            const message = error.code === 'invalid-confirmation'
                ? (isEnglish ? 'The confirmation phrase is incorrect.' : 'Wpisana fraza jest nieprawidłowa.')
                : (error.code === 'auth/requires-recent-login'
                    ? (isEnglish ? 'Please sign in again, then retry account deletion.' : 'Zaloguj się ponownie, a następnie spróbuj usunąć konto jeszcze raz.')
                    : (isEnglish ? 'Account deletion failed. You can retry.' : 'Nie udało się usunąć konta. Możesz spróbować ponownie.'));
            app.ports.accountDeletionResult.send({ success: false, error: message });
        }
    });
}
