import { Elm } from './Main.elm';
import './styles.css';
import 'leaflet/dist/leaflet.css';
import L from 'leaflet';
import { app as firebaseApp, auth, db, googleClientId, getAnalytics, isSupported, logEvent, setAnalyticsCollectionEnabled, setUserProperties, signInWithEmailAndPassword, createUserWithEmailAndPassword, signOut, deleteUser, collection, doc, getDoc, setDoc, addDoc, updateDoc, deleteDoc, deleteField, query, where, orderBy, limit, getDocs, getCountFromServer, onSnapshot, runTransaction, Timestamp, increment } from '../../src/firebase.js';
import { summaryFromDocument, hasSummaryCounters, deltaForChange, deltaForMove, deltaToIncrements, emptySummary } from './firestore/apiaryCounters.mjs';
import { GoogleAuthProvider, onAuthStateChanged, signInWithCredential } from 'firebase/auth';
import { marked } from 'marked';
import DOMPurify from 'dompurify';

let isFirebaseAuthenticated = Boolean(auth.currentUser);

function renderGoogleSignInButton() {
    const container = document.getElementById('google-signin-button');
    if (!container || isFirebaseAuthenticated || !window.google?.accounts?.id) return;
    if (container.dataset.googleButtonRendered === 'true' && container.childElementCount > 0) return;

    window.google.accounts.id.initialize({
        client_id: googleClientId,
        callback: async ({ credential }) => {
            try {
                const firebaseCredential = GoogleAuthProvider.credential(credential);
                await signInWithCredential(auth, firebaseCredential);
            } catch (error) {
                app.ports.operationError.send(error.message);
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

new MutationObserver(renderGoogleSignInButton).observe(document.getElementById('app'), {
    childList: true,
    subtree: true
});
renderGoogleSignInButton();
document.querySelector('script[src="https://accounts.google.com/gsi/client"]')?.addEventListener('load', renderGoogleSignInButton);

function getE2EState() {
    let state = { apiaries: [], hives: {}, notes: {}, queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} } };
    if (window.__E2E__) {
        const saved = localStorage.getItem('__E2E_STATE__');
        if (saved) {
            try {
                state = JSON.parse(saved);
                state.queenRearing = { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {}, ...(state.queenRearing || {}) };
            } catch (e) {}
        }
    }
    return state;
}

function saveE2EState(state) {
    if (window.__E2E__) {
        localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    }
}

// ---------------------------------------------------------------------------
// List pagination, listener lifecycle and opt-in measurement helpers
// ---------------------------------------------------------------------------

const configuredPageSize = Number(localStorage.getItem('beelog_listPageSize'));
const listPageSize = Number.isFinite(configuredPageSize) && configuredPageSize >= 50 && configuredPageSize <= 100
    ? Math.floor(configuredPageSize)
    : 50;

// The load-test harness sets this flag (through addInitScript) before the app
// boots. It only enables read/write accounting and a debug sign-in hook.
const loadTestMode = localStorage.getItem('beelog_loadTest') === 'true';
// Baseline comparison keeps the historical "load every child document up
// front" behaviour, so the same harness can measure before/after numbers.
const legacyLoadTestMode = loadTestMode && localStorage.getItem('beelog_loadTestLegacy') === 'true';

const loadTestMetrics = {
    reads: 0,
    writes: 0,
    listLoads: []
};
window.__beelogLoadTestMetrics = loadTestMetrics;

function trackReads(count) {
    if (loadTestMode && Number.isFinite(count)) loadTestMetrics.reads += count;
}

function trackWrite(count = 1) {
    if (loadTestMode) loadTestMetrics.writes += count;
}

function beginListLoad(key) {
    if (!loadTestMode) return null;
    const entry = { key, startedAt: performance.now(), reads: loadTestMetrics.reads, finishedAt: null };
    loadTestMetrics.listLoads.push(entry);
    return entry;
}

function finishListLoad(entry, itemCount) {
    if (!entry) return;
    entry.finishedAt = performance.now();
    entry.durationMs = Math.round((entry.finishedAt - entry.startedAt) * 100) / 100;
    entry.reads = loadTestMetrics.reads - entry.reads;
    entry.items = itemCount;
}

// Map of queryKey -> unsubscribe. Keeping one entry per logical query avoids
// duplicate listeners, and view changes release everything that is not needed.
const activeSubscriptions = new Map();
// Map of queryKey -> query signature (kind/apiary/limit). Re-subscribing an
// unchanged query delivers an initial snapshot from the local cache, which
// can predate an in-flight write and revert the optimistic model update in
// Elm, so unchanged queries keep their existing listener instead.
const activeSubscriptionSignatures = new Map();
let activeViewKeys = [];

function releaseSubscription(key) {
    const unsubscribe = activeSubscriptions.get(key);
    if (unsubscribe) {
        activeSubscriptions.delete(key);
        try { unsubscribe(); } catch (e) {}
    }
    activeSubscriptionSignatures.delete(key);
}

function releaseAllSubscriptions() {
    Array.from(activeSubscriptions.keys()).forEach(releaseSubscription);
}

function setActiveViewKeys(keys) {
    activeViewKeys = Array.isArray(keys) ? keys : [];
    Array.from(activeSubscriptions.keys()).forEach((key) => {
        if (!activeViewKeys.includes(key)) releaseSubscription(key);
    });
}

function subscribe(key, start, handler) {
    if (activeSubscriptions.has(key)) return;
    const unsubscribe = start(handler);
    if (typeof unsubscribe === 'function') {
        activeSubscriptions.set(key, unsubscribe);
    }
}

// Optimistic writes sent to Firestore whose transaction has not committed
// yet. A child-list snapshot delivered while such a write is in flight may
// still carry the pre-write document (e.g. the initial snapshot after a
// pagination change recreates the listener), which would revert the
// optimistic update in Elm. Overlaying the pending fields on mapped
// snapshot items keeps every view consistent until the post-commit
// snapshot arrives; clearing on failure lets the next snapshot restore the
// last confirmed server state.
const pendingChildWrites = new Map();

function beginPendingChildWrite(childId, fields) {
    if (!childId || !fields) return;
    const existing = pendingChildWrites.get(childId) || {};
    pendingChildWrites.set(childId, { ...existing, ...fields });
}

function endPendingChildWrite(childId) {
    pendingChildWrites.delete(childId);
}

function applyPendingChildWrites(items) {
    if (pendingChildWrites.size === 0) return items;
    return items.map((item) => {
        const pending = pendingChildWrites.get(item.id);
        if (!pending) return item;
        const merged = { ...item };
        Object.keys(pending).forEach((key) => {
            const dotIndex = key.indexOf(".");
            if (dotIndex > 0) {
                const head = key.slice(0, dotIndex);
                const rest = key.slice(dotIndex + 1);
                merged[head] = { ...(merged[head] || {}), [rest]: pending[key] };
            } else {
                merged[key] = pending[key];
            }
        });
        return merged;
    });
}

function currentUid() {
    return auth.currentUser ? auth.currentUser.uid : "";
}

// ---------------------------------------------------------------------------
// Denormalized child ownership and transactional counters
// ---------------------------------------------------------------------------

function statsUpdate(deltas) {
    const result = {};
    Object.keys(deltas || {}).forEach((apiaryId) => {
        const delta = deltas[apiaryId];
        if (!delta) return;
        const increments = deltaToIncrements(delta);
        if (Object.keys(increments).length === 0) return;
        const update = { updatedAt: Timestamp.now(), summaryVersion: 1 };
        Object.keys(increments).forEach((path) => {
            update[path] = increment(increments[path]);
        });
        result[apiaryId] = update;
    });
    return result;
}

async function createApiaryChild(apiaryId, buildFields) {
    return runTransaction(db, async (transaction) => {
        const apiaryRef = doc(db, "pasieczyska", apiaryId);
        const apiarySnap = await transaction.get(apiaryRef);
        if (!apiarySnap.exists()) throw new Error("Apiary not found");
        const apiary = apiarySnap.data();
        const apiaryType = apiary.apiaryType || "towarowe";
        const isMating = apiaryType === "trutowisko";
        const childRef = doc(collection(db, "hives"));
        const fields = buildFields({
            id: childRef.id,
            apiaryId: apiaryId,
            adminId: apiary.adminId || currentUid(),
            order: isMating ? (apiary.ulikCount || 0) : (apiary.hiveCount || 0)
        });
        transaction.set(childRef, fields);
        const update = statsUpdate({ [apiaryId]: deltaForChange(apiaryType, null, fields) })[apiaryId];
        if (update) transaction.update(apiaryRef, update);
        trackWrite(2);
        return { id: childRef.id, fields };
    });
}

async function deleteApiaryChild(childId) {
    return runTransaction(db, async (transaction) => {
        const childRef = doc(db, "hives", childId);
        const childSnap = await transaction.get(childRef);
        if (!childSnap.exists()) return;
        const before = childSnap.data();
        const apiaryId = before.apiaryId;
        if (!apiaryId) {
            transaction.delete(childRef);
            trackWrite(1);
            return;
        }
        const apiaryRef = doc(db, "pasieczyska", apiaryId);
        const apiarySnap = await transaction.get(apiaryRef);
        const apiaryType = apiarySnap.exists() ? (apiarySnap.data().apiaryType || "towarowe") : "towarowe";
        transaction.delete(childRef);
        if (apiarySnap.exists()) {
            const update = statsUpdate({ [apiaryId]: deltaForChange(apiaryType, before, null) })[apiaryId];
            if (update) transaction.update(apiaryRef, update);
        }
        trackWrite(2);
    });
}

async function updateApiaryChild(childId, fields) {
    return runTransaction(db, async (transaction) => {
        const childRef = doc(db, "hives", childId);
        const childSnap = await transaction.get(childRef);
        if (!childSnap.exists()) return;
        const before = childSnap.data();
        const sourceApiaryId = before.apiaryId;
        const targetApiaryId = fields.apiaryId || sourceApiaryId;
        if (!sourceApiaryId) {
            transaction.update(childRef, fields);
            trackWrite(1);
            return;
        }
        const sourceRef = doc(db, "pasieczyska", sourceApiaryId);
        const sourceSnap = await transaction.get(sourceRef);
        const sourceType = sourceSnap.exists() ? (sourceSnap.data().apiaryType || "towarowe") : "towarowe";
        const after = { ...before, ...fields };
        transaction.update(childRef, fields);
        if (targetApiaryId === sourceApiaryId) {
            const update = statsUpdate({ [sourceApiaryId]: deltaForChange(sourceType, before, after) })[sourceApiaryId];
            if (update) transaction.update(sourceRef, update);
        } else {
            const targetRef = doc(db, "pasieczyska", targetApiaryId);
            const targetSnap = await transaction.get(targetRef);
            const targetType = targetSnap.exists() ? (targetSnap.data().apiaryType || "towarowe") : sourceType;
            const delta = deltaForMove(sourceType, targetType, before);
            const sourceUpdate = statsUpdate({ [sourceApiaryId]: delta.source })[sourceApiaryId];
            const targetUpdate = statsUpdate({ [targetApiaryId]: delta.target })[targetApiaryId];
            if (sourceUpdate) transaction.update(sourceRef, sourceUpdate);
            if (targetUpdate && targetSnap.exists()) transaction.update(targetRef, targetUpdate);
        }
        trackWrite(2);
    });
}

async function recomputeApiaryCounters(apiaryId) {
    const apiarySnap = await getDoc(doc(db, "pasieczyska", apiaryId));
    trackReads(1);
    if (!apiarySnap.exists()) throw new Error("Apiary not found");
    const apiaryType = apiarySnap.data().apiaryType || "towarowe";
    const baseUrl = window.location.href.split('#')[0];
    const children = await fetchChildrenForApiary(apiaryId, apiaryType, baseUrl);
    const summary = summarizeChildren(apiaryType, children.uliki, children.hives);
    await updateDoc(doc(db, "pasieczyska", apiaryId), {
        hiveCount: summary.hiveCount,
        ulikCount: summary.ulikCount,
        ulikStateCounts: summary.ulikStateCounts,
        frameTypeCounts: summary.frameTypeCounts,
        summaryVersion: 1,
        updatedAt: Timestamp.now()
    });
    trackWrite(1);
    return summary;
}

// Full history lives in the `history` subcollection; the document keeps a
// bounded buffer for list and detail reads. Only entries that have not been
// seen before are written, keyed deterministically so retries are idempotent.
const writtenHistoryKeys = new Map();

function historyKey(entry) {
    const raw = [entry.timestamp, entry.prevState, entry.state, entry.description, entry.number].join("|");
    let hash = 0;
    for (let i = 0; i < raw.length; i++) hash = ((hash << 5) - hash + raw.charCodeAt(i)) | 0;
    return "h-" + Math.abs(hash).toString(36);
}

function takeNewHistoryEntries(hiveId, history) {
    if (!Array.isArray(history)) return [];
    const keys = history.map(historyKey);
    const seen = writtenHistoryKeys.get(hiveId);
    if (!seen) {
        writtenHistoryKeys.set(hiveId, new Set(keys));
        return history.slice(0, 1);
    }
    const fresh = history.filter((entry, index) => !seen.has(keys[index]));
    keys.forEach(key => seen.add(key));
    return fresh;
}

async function persistHistory(hiveId, history) {
    const fresh = takeNewHistoryEntries(hiveId, history);
    await Promise.all(fresh.map(entry => setDoc(doc(db, "hives", hiveId, "history", historyKey(entry)), {
        ...entry,
        recordedAt: Timestamp.now()
    }, { merge: true })));
    trackWrite(fresh.length);
}

async function measureWriteLatency() {
    const uid = currentUid();
    const snapshot = await getDocs(query(collection(db, "hives"), where("adminId", "==", uid), limit(1)));
    trackReads(snapshot.size);
    if (snapshot.empty) return null;
    const started = performance.now();
    await updateDoc(snapshot.docs[0].ref, { loadTestWriteAt: Timestamp.now() });
    trackWrite(1);
    return Math.round((performance.now() - started) * 100) / 100;
}

window.__beelogReleaseListeners = releaseAllSubscriptions;
window.__beelogRecomputeApiaryCounters = recomputeApiaryCounters;

if (import.meta.env.VITE_USE_EMULATOR === "true") {
    window.__beelogEmulatorSignIn = (email, password) => signInWithEmailAndPassword(auth, email, password);
    window.__beelogLoadTest = {
        metrics: () => loadTestMetrics,
        measureWrite: measureWriteLatency,
        recompute: recomputeApiaryCounters
    };
}



const savedDarkMode = localStorage.getItem('beelog_darkMode') === 'true';
const savedLanguage = localStorage.getItem('beelog_language') === 'en' ? 'en' : 'pl';

function applyDarkMode(enabled) {
    document.documentElement.classList.toggle('dark', Boolean(enabled));
}

applyDarkMode(savedDarkMode);

let savedConsent = null;
try {
    const rawConsent = localStorage.getItem('beelog_consent');
    if (rawConsent) savedConsent = JSON.parse(rawConsent);
} catch (e) {}
const consentDecided = savedConsent !== null && typeof savedConsent === 'object';
const consentAnalytics = savedConsent ? Boolean(savedConsent.analytics) : false;

let analyticsInstance = null;
let analyticsInitPromise = null;
let latestAnalyticsConsent = consentAnalytics;
let latestUserProperties = {
    app_language: savedLanguage,
    uses_queen_rearing: 'false',
    uses_mating_hives: 'false',
    uses_commercial_hives: 'false'
};
const analyticsEventsLog = [];
let analyticsLastUserProperties = null;
window.__beelogAnalyticsEvents = analyticsEventsLog;
window.__beelogAnalyticsUserProperties = () => analyticsLastUserProperties;

function trackAnalyticsEvent(eventName, params) {
    if (!latestAnalyticsConsent || !analyticsInstance) return;
    try {
        const safeParams = params && typeof params === 'object' ? { ...params } : {};
        logEvent(analyticsInstance, eventName, safeParams);
        analyticsEventsLog.push({ eventName, params: safeParams });
    } catch (e) {}
}

function setAnalyticsUserProperties(props) {
    if (!props || typeof props !== 'object') return;
    latestUserProperties = { ...latestUserProperties, ...props };
    if (!latestAnalyticsConsent || !analyticsInstance) return;
    try {
        setUserProperties(analyticsInstance, latestUserProperties);
        analyticsLastUserProperties = { ...latestUserProperties };
    } catch (e) {}
}

async function syncAnalyticsConsent(enabled) {
    const shouldEnable = Boolean(enabled);
    latestAnalyticsConsent = shouldEnable;
    if (shouldEnable) {
        if (!analyticsInstance) {
            if (!analyticsInitPromise) {
                analyticsInitPromise = isSupported()
                    .then(supported => (supported ? getAnalytics(firebaseApp) : null))
                    .catch(() => null);
            }
            analyticsInstance = await analyticsInitPromise;
        }
        if (analyticsInstance) {
            try {
                setAnalyticsCollectionEnabled(analyticsInstance, latestAnalyticsConsent);
            } catch (e) {}
            setAnalyticsUserProperties(latestUserProperties);
        }
    } else if (analyticsInstance) {
        try {
            setAnalyticsCollectionEnabled(analyticsInstance, false);
        } catch (e) {}
    }
    window.__beelogAnalyticsState = {
        initialized: Boolean(analyticsInstance),
        collectionEnabled: Boolean(analyticsInstance && latestAnalyticsConsent)
    };
}

syncAnalyticsConsent(consentAnalytics);

const app = Elm.Main.init({
    node: document.getElementById('app'),
    flags: {
        darkMode: savedDarkMode,
        language: savedLanguage,
        baseUrl: window.location.href.split('#')[0],
        consentDecided: consentDecided,
        consentAnalytics: consentAnalytics
    }
});
window.app = app;
app.ports.jsSetActiveView?.subscribe((keys) => setActiveViewKeys(keys));
renderGoogleSignInButton();

const profileErrorText = error => {
    if (error?.code === 'permission-denied') return savedLanguage === 'en' ? 'This profile is not available.' : 'Ten profil jest niedostępny.';
    return savedLanguage === 'en' ? 'Could not load or save the profile. Check your connection and retry.' : 'Nie udało się pobrać ani zapisać profilu. Sprawdź połączenie i spróbuj ponownie.';
};

const sendProfileResult = (port, profile, error = null) => {
    port?.send(error ? { error: profileErrorText(error) } : { profile });
};

const profileFromSnapshot = snapshot => snapshot.exists() ? { slug: snapshot.id, ...snapshot.data() } : null;

const applyPublicMarkdown = html => {
    window.__publicProfileMarkdownHtml = html;
    requestAnimationFrame(() => {
        document.querySelectorAll('.public-profile-markdown, .public-profile-preview-markdown').forEach(node => {
            if (node.innerHTML !== html) node.innerHTML = html;
        });
    });
};

const clearPublicMarkdown = () => applyPublicMarkdown('');

app.ports.jsRenderPublicMarkdown?.subscribe(markdown => {
    const rawHtml = marked.parse(String(markdown || ''), { async: false, gfm: true, breaks: false, pedantic: false });
    const cleanHtml = DOMPurify.sanitize(rawHtml, {
        ALLOWED_TAGS: ['p', 'br', 'strong', 'em', 'ul', 'ol', 'li', 'blockquote', 'code', 'pre', 'h1', 'h2', 'h3', 'h4', 'a'],
        ALLOWED_ATTR: ['href', 'title']
    });
    const template = document.createElement('template');
    template.innerHTML = cleanHtml;
    template.content.querySelectorAll('a').forEach(anchor => {
        const href = anchor.getAttribute('href') || '';
        try {
            const parsed = new URL(href, window.location.origin);
            if (!['http:', 'https:', 'mailto:', 'tel:'].includes(parsed.protocol)) anchor.removeAttribute('href');
        } catch (_) {
            anchor.removeAttribute('href');
        }
        anchor.setAttribute('target', '_blank');
        anchor.setAttribute('rel', 'noopener noreferrer');
    });
    applyPublicMarkdown(template.innerHTML);
});

const publicMarkdownRoot = document.getElementById('app');
if (publicMarkdownRoot) {
    new MutationObserver(() => {
        const html = window.__publicProfileMarkdownHtml;
        if (typeof html !== 'string') return;
        document.querySelectorAll('.public-profile-markdown, .public-profile-preview-markdown').forEach(node => {
            if (node.innerHTML !== html) node.innerHTML = html;
        });
    }).observe(publicMarkdownRoot, { childList: true, subtree: true });
}

app.ports.jsLoadPublicProfile?.subscribe(async slug => {
    clearPublicMarkdown();
    try {
        if (window.__E2E__) {
            const profile = (getE2EState().publicProfiles || []).find(item => item.slug === slug && item.published) || null;
            sendProfileResult(app.ports.publicProfileReceived, profile);
            return;
        }
        const snapshot = await getDoc(doc(db, 'publicProfiles', slug));
        sendProfileResult(app.ports.publicProfileReceived, snapshot.exists() && snapshot.data().published ? profileFromSnapshot(snapshot) : null);
    } catch (error) {
        sendProfileResult(app.ports.publicProfileReceived, null, error);
    }
});

app.ports.jsLoadOwnerPublicProfile?.subscribe(async uid => {
    clearPublicMarkdown();
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const slug = state.publicProfileSlugs?.[uid];
            const profile = slug ? (state.publicProfiles || []).find(item => item.slug === slug) || null : null;
            sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
            return;
        }
        const userRef = doc(db, 'users', uid);
        const userSnapshot = await getDoc(userRef);
        const slug = userSnapshot.data()?.publicProfileSlug;
        if (!slug) {
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            return;
        }
        const profileRef = doc(db, 'publicProfiles', slug);
        const profileSnapshot = await getDoc(profileRef);
        if (!profileSnapshot.exists()) {
            await updateDoc(userRef, { publicProfileSlug: deleteField() });
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            return;
        }
        sendProfileResult(app.ports.ownerPublicProfileReceived, profileFromSnapshot(profileSnapshot));
    } catch (error) {
        sendProfileResult(app.ports.ownerPublicProfileReceived, null, error);
    }
});

app.ports.jsLoadPublicDirectory?.subscribe(async () => {
    try {
        if (window.__E2E__) {
            const profiles = (getE2EState().publicProfiles || []).filter(profile => profile.published).sort((a, b) => Number(b.updatedAt || 0) - Number(a.updatedAt || 0)).slice(0, 100);
            app.ports.publicDirectoryReceived.send({ profiles });
            return;
        }
        const request = query(collection(db, 'publicProfiles'), where('published', '==', true), orderBy('updatedAt', 'desc'), limit(100));
        const snapshot = await getDocs(request);
        app.ports.publicDirectoryReceived.send({ profiles: snapshot.docs.map(profileFromSnapshot) });
    } catch (error) {
        app.ports.publicDirectoryReceived.send({ error: profileErrorText(error) });
    }
});

// ---------------------------------------------------------------------------
// Apiary map: address geocoding (Nominatim/OpenStreetMap) + Leaflet markers.
// Addresses are geocoded client-side, one request per second, cached in
// localStorage, and rendered progressively as results arrive.
// ---------------------------------------------------------------------------

const GEOCODE_CACHE_KEY = 'beelog_geocode_cache_v1';
const GEOCODE_SUCCESS_TTL_MS = 30 * 24 * 60 * 60 * 1000;
const GEOCODE_FAILURE_TTL_MS = 24 * 60 * 60 * 1000;
const GEOCODE_MIN_INTERVAL_MS = 1100;
const GEOCODE_TIMEOUT_MS = 10000;
const NOMINATIM_ENDPOINT = 'https://nominatim.openstreetmap.org/search';

let apiaryMapInstance = null;
let apiaryMarkerLayer = null;
let apiaryMapGeneration = 0;
let lastGeocodeStartedAt = 0;
let lastMarkerCount = -1;
let pendingMapLocations = null;

function normalizeGeocodeAddress(value) {
    return String(value || '').trim().replace(/\s+/g, ' ').toLowerCase();
}

function loadGeocodeCache() {
    try {
        const raw = localStorage.getItem(GEOCODE_CACHE_KEY);
        if (!raw) return {};
        const parsed = JSON.parse(raw);
        if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return {};
        return parsed;
    } catch (error) {
        try { localStorage.removeItem(GEOCODE_CACHE_KEY); } catch (ignored) {}
        return {};
    }
}

function saveGeocodeCache(cache) {
    try {
        localStorage.setItem(GEOCODE_CACHE_KEY, JSON.stringify(cache));
    } catch (error) {
        // Storage may be unavailable (private mode) or full; the map keeps working without it.
    }
}

function readGeocodeCacheEntry(cache, key) {
    const entry = cache[key];
    if (!entry || typeof entry !== 'object') return null;
    const ttl = entry.found ? GEOCODE_SUCCESS_TTL_MS : GEOCODE_FAILURE_TTL_MS;
    if (typeof entry.cachedAt !== 'number' || Date.now() - entry.cachedAt > ttl) return null;
    if (entry.found && (!Number.isFinite(entry.lat) || !Number.isFinite(entry.lng))) return null;
    return { found: Boolean(entry.found), lat: entry.lat, lng: entry.lng };
}

function writeGeocodeCacheEntry(cache, key, result) {
    cache[key] = { found: result.found, lat: result.lat, lng: result.lng, cachedAt: Date.now() };
    saveGeocodeCache(cache);
}

function e2eCoordinateForAddress(address) {
    let hash = 0;
    for (let index = 0; index < address.length; index += 1) {
        hash = (hash * 31 + address.charCodeAt(index)) >>> 0;
    }
    const lat = 49 + (hash % 600) / 100;
    const lng = 15 + (Math.floor(hash / 600) % 800) / 100;
    return { lat, lng };
}

async function fetchGeocodeCoordinate(address) {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), GEOCODE_TIMEOUT_MS);
    try {
        const url = `${NOMINATIM_ENDPOINT}?format=jsonv2&limit=1&q=${encodeURIComponent(address)}`;
        const response = await fetch(url, { signal: controller.signal, headers: { Accept: 'application/json' } });
        if (!response.ok) throw new Error(`Nominatim request failed with status ${response.status}`);
        const data = await response.json();
        const match = Array.isArray(data) ? data[0] : null;
        if (!match) return null;
        const lat = Number(match.lat);
        const lng = Number(match.lon);
        if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
        return { lat, lng };
    } finally {
        clearTimeout(timeout);
    }
}

function startApiaryGeocoding(candidates) {
    const generation = (apiaryMapGeneration += 1);
    const safeCandidates = Array.isArray(candidates)
        ? candidates.filter(candidate => normalizeGeocodeAddress(candidate.addressText) !== '')
        : [];
    const cache = loadGeocodeCache();
    const results = new Map();
    const queue = [];
    const queued = new Set();

    const emitSnapshot = () => {
        if (generation !== apiaryMapGeneration) return;
        const locations = [];
        let failed = 0;
        safeCandidates.forEach(candidate => {
            const key = normalizeGeocodeAddress(candidate.addressText);
            if (!results.has(key)) return;
            const result = results.get(key);
            if (result) {
                locations.push({
                    slug: candidate.slug,
                    displayName: candidate.displayName,
                    addressText: candidate.addressText,
                    lat: result.lat,
                    lng: result.lng
                });
            } else {
                failed += 1;
            }
        });
        const pending = Math.max(0, safeCandidates.length - locations.length - failed);
        app.ports.apiaryMapLocationsReceived.send({ locations, pending, failed });
    };

    safeCandidates.forEach(candidate => {
        const key = normalizeGeocodeAddress(candidate.addressText);
        if (results.has(key) || queued.has(key)) return;
        const cached = readGeocodeCacheEntry(cache, key);
        if (cached) {
            results.set(key, cached.found ? { lat: cached.lat, lng: cached.lng } : null);
        } else {
            queue.push(key);
            queued.add(key);
        }
    });

    emitSnapshot();

    const runQueue = async () => {
        for (const key of queue) {
            if (generation !== apiaryMapGeneration) return;
            if (window.__E2E__) {
                const coordinate = e2eCoordinateForAddress(key);
                results.set(key, coordinate);
                writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng });
                emitSnapshot();
                continue;
            }
            const wait = Math.max(0, lastGeocodeStartedAt + GEOCODE_MIN_INTERVAL_MS - Date.now());
            if (wait > 0) await new Promise(resolve => setTimeout(resolve, wait));
            if (generation !== apiaryMapGeneration) return;
            lastGeocodeStartedAt = Date.now();
            let coordinate = null;
            try {
                coordinate = await fetchGeocodeCoordinate(key);
            } catch (error) {
                coordinate = null;
            }
            if (generation !== apiaryMapGeneration) return;
            if (coordinate) {
                results.set(key, coordinate);
                writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng });
            } else {
                results.set(key, null);
                writeGeocodeCacheEntry(cache, key, { found: false });
            }
            emitSnapshot();
        }
    };

    runQueue();
}

function waitForMapElement(attempts = 120) {
    return new Promise(resolve => {
        const tick = remaining => {
            const element = document.getElementById('public-directory-map');
            if (element) return resolve(element);
            if (remaining <= 0) return resolve(null);
            requestAnimationFrame(() => tick(remaining - 1));
        };
        tick(attempts);
    });
}

function createApiaryMarkerIcon() {
    const marker = document.createElement('span');
    marker.className = 'apiary-map-marker';
    marker.setAttribute('aria-hidden', 'true');
    marker.textContent = '🐝';
    return L.divIcon({ className: 'apiary-map-div-icon', html: marker, iconSize: [28, 28], iconAnchor: [14, 14], popupAnchor: [0, -14] });
}

function createApiaryPopup(location) {
    const wrapper = document.createElement('div');
    wrapper.className = 'apiary-map-popup';
    const title = document.createElement('strong');
    title.textContent = location.displayName;
    wrapper.appendChild(title);
    if (location.addressText) {
        const address = document.createElement('div');
        address.textContent = location.addressText;
        wrapper.appendChild(address);
    }
    const link = document.createElement('a');
    link.href = `/${location.slug}`;
    link.dataset.publicPath = `/${location.slug}`;
    link.textContent = savedLanguage === 'en' ? 'View profile' : 'Zobacz profil';
    wrapper.appendChild(link);
    return wrapper;
}

function updateApiaryMarkers(locations) {
    const safeLocations = Array.isArray(locations)
        ? locations.filter(location => Number.isFinite(location.lat) && Number.isFinite(location.lng))
        : [];
    if (!apiaryMapInstance || !apiaryMarkerLayer) {
        pendingMapLocations = locations;
        return;
    }
    apiaryMarkerLayer.clearLayers();
    const bounds = [];
    const markerReport = [];
    safeLocations.forEach(location => {
        const point = [location.lat, location.lng];
        const marker = L.marker(point, { icon: createApiaryMarkerIcon(), title: location.displayName, alt: location.displayName, keyboard: true });
        marker.bindPopup(createApiaryPopup(location));
        marker.addTo(apiaryMarkerLayer);
        const element = marker.getElement();
        if (element) element.dataset.testid = 'public-directory-map-mark';
        bounds.push(point);
        markerReport.push({ slug: location.slug, lat: location.lat, lng: location.lng });
    });
    window.__E2E_MAP__ = { markers: markerReport };
    if (bounds.length > 0 && bounds.length !== lastMarkerCount) {
        apiaryMapInstance.fitBounds(L.latLngBounds(bounds), { padding: [24, 24], maxZoom: 12 });
    }
    lastMarkerCount = safeLocations.length;
    pendingMapLocations = null;
}

app.ports.jsGeocodeApiaryAddresses?.subscribe(candidates => {
    startApiaryGeocoding(candidates);
});

app.ports.jsInitApiaryMap?.subscribe(async () => {
    const container = await waitForMapElement();
    if (!container) return;
    if (apiaryMapInstance && apiaryMapInstance.getContainer() === container) return;
    if (apiaryMapInstance) {
        apiaryMapInstance.remove();
        apiaryMapInstance = null;
    }
    lastMarkerCount = -1;
    apiaryMapInstance = L.map(container, { scrollWheelZoom: false, worldCopyJump: true }).setView([52.1, 19.4], 6);
    if (!window.__E2E__) {
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        }).addTo(apiaryMapInstance);
    }
    apiaryMarkerLayer = L.layerGroup().addTo(apiaryMapInstance);
    if (pendingMapLocations) {
        const locations = pendingMapLocations;
        pendingMapLocations = null;
        updateApiaryMarkers(locations);
    }
});

app.ports.jsUpdateApiaryMap?.subscribe(locations => {
    updateApiaryMarkers(locations);
});

app.ports.jsClearApiaryMap?.subscribe(() => {
    apiaryMapGeneration += 1;
    if (apiaryMapInstance) {
        apiaryMapInstance.remove();
        apiaryMapInstance = null;
    }
    apiaryMarkerLayer = null;
    lastMarkerCount = -1;
    pendingMapLocations = null;
    window.__E2E_MAP__ = { markers: [] };
});

app.ports.jsSavePublicProfile?.subscribe(async payload => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            state.publicProfiles ||= [];
            state.publicProfileSlugs ||= {};
            const collision = state.publicProfiles.some(profile => profile.slug === payload.slug && profile.slug !== payload.oldSlug);
            if (collision) throw Object.assign(new Error('Slug already exists'), { code: 'already-exists' });
            const profile = {
                slug: payload.slug, displayName: payload.displayName, descriptionMarkdown: payload.descriptionMarkdown,
                photoDataUrl: payload.photoDataUrl, addressText: payload.addressText, phone: payload.phone,
                published: payload.published, updatedAt: Date.now()
            };
            state.publicProfiles = state.publicProfiles.filter(item => item.slug !== payload.oldSlug && item.slug !== payload.slug).concat(profile);
            state.publicProfileSlugs[payload.uid] = payload.slug;
            saveE2EState(state);
            sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile saved.' : 'Zapisano profil publiczny.');
            return;
        }
        const userRef = doc(db, 'users', payload.uid);
        const newProfileRef = doc(db, 'publicProfiles', payload.slug);
        const oldProfileRef = payload.oldSlug ? doc(db, 'publicProfiles', payload.oldSlug) : null;
        const profile = {
            slug: payload.slug, displayName: payload.displayName, descriptionMarkdown: payload.descriptionMarkdown,
            ...(payload.photoDataUrl ? { photoDataUrl: payload.photoDataUrl } : {}),
            ...(payload.addressText ? { addressText: payload.addressText } : {}),
            ...(payload.phone ? { phone: payload.phone } : {}),
            published: Boolean(payload.published), updatedAt: Timestamp.now()
        };
        await runTransaction(db, async transaction => {
            const [userSnapshot, newSnapshot, oldSnapshot] = await Promise.all([
                transaction.get(userRef), transaction.get(newProfileRef), oldProfileRef && payload.oldSlug !== payload.slug ? transaction.get(oldProfileRef) : Promise.resolve(null)
            ]);
            const currentSlug = userSnapshot.data()?.publicProfileSlug || '';
            if (currentSlug !== payload.oldSlug) throw new Error('Profile ownership changed. Reload Settings and retry.');
            if (newSnapshot.exists() && payload.slug !== currentSlug) throw Object.assign(new Error('Slug already exists'), { code: 'already-exists' });
            if (payload.oldSlug && payload.oldSlug !== payload.slug && (!oldSnapshot?.exists() || currentSlug !== payload.oldSlug)) throw new Error('The previous profile could not be verified.');
            transaction.set(newProfileRef, profile);
            transaction.set(userRef, { publicProfileSlug: payload.slug }, { merge: true });
            if (oldProfileRef && payload.oldSlug !== payload.slug) transaction.delete(oldProfileRef);
        });
        sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile saved.' : 'Zapisano profil publiczny.');
    } catch (error) {
        app.ports.ownerPublicProfileReceived.send({ error: error.code === 'already-exists' ? (savedLanguage === 'en' ? 'That public address is already in use.' : 'Ten adres publiczny jest już zajęty.') : profileErrorText(error) });
    }
});

app.ports.jsDeletePublicProfile?.subscribe(async ({ uid, slug }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            state.publicProfiles = (state.publicProfiles || []).filter(profile => profile.slug !== slug);
            if (state.publicProfileSlugs?.[uid] === slug) delete state.publicProfileSlugs[uid];
            saveE2EState(state);
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile deleted.' : 'Usunięto profil publiczny.');
            return;
        }
        const userRef = doc(db, 'users', uid);
        const profileRef = doc(db, 'publicProfiles', slug);
        await runTransaction(db, async transaction => {
            const userSnapshot = await transaction.get(userRef);
            if (userSnapshot.data()?.publicProfileSlug !== slug) throw new Error('Profile ownership changed.');
            transaction.delete(profileRef);
            transaction.update(userRef, { publicProfileSlug: deleteField() });
        });
        sendProfileResult(app.ports.ownerPublicProfileReceived, null);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile deleted.' : 'Usunięto profil publiczny.');
    } catch (error) {
        app.ports.ownerPublicProfileReceived.send({ error: profileErrorText(error) });
    }
});

app.ports.jsCopyPublicProfileLink?.subscribe(async slug => {
    const url = `${window.location.origin}/${encodeURIComponent(slug)}`;
    try {
        await navigator.clipboard.writeText(url);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Copied to clipboard.' : 'Skopiowano do schowka.');
    } catch (_) {
        prompt(savedLanguage === 'en' ? 'Copy this link:' : 'Skopiuj ten link:', url);
    }
});

document.addEventListener('change', async event => {
    const input = event.target;
    if (!input.matches?.('.public-profile-photo-input') || !input.files?.[0]) return;
    try {
        const image = new Image();
        const source = await new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = () => resolve(reader.result);
            reader.onerror = reject;
            reader.readAsDataURL(input.files[0]);
        });
        image.src = source;
        await new Promise((resolve, reject) => { image.onload = resolve; image.onerror = reject; });
        let scale = Math.min(1, 1200 / Math.max(image.naturalWidth, image.naturalHeight));
        let quality = 0.82;
        let output = null;
        for (let attempt = 0; attempt < 12; attempt += 1) {
            const canvas = document.createElement('canvas');
            canvas.width = Math.max(1, Math.round(image.naturalWidth * scale));
            canvas.height = Math.max(1, Math.round(image.naturalHeight * scale));
            canvas.getContext('2d').drawImage(image, 0, 0, canvas.width, canvas.height);
            output = await new Promise(resolve => canvas.toBlob(resolve, 'image/jpeg', quality));
            if (output && output.size <= 400 * 1024) break;
            if (quality > 0.5) quality -= 0.08;
            else { quality = 0.82; scale *= 0.85; }
        }
        if (!output || output.size > 400 * 1024) throw new Error(savedLanguage === 'en' ? 'The compressed image exceeds 400 KB. Choose a smaller photo.' : 'Skompresowane zdjęcie przekracza 400 KB. Wybierz mniejszy plik.');
        const dataUrl = await new Promise((resolve, reject) => {
            const reader = new FileReader(); reader.onload = () => resolve(reader.result); reader.onerror = reject; reader.readAsDataURL(output);
        });
        app.ports.publicProfilePhotoReceived.send({ dataUrl });
    } catch (error) {
        app.ports.publicProfilePhotoReceived.send({ error: error.message || (savedLanguage === 'en' ? 'Could not process this image.' : 'Nie udało się przetworzyć tego zdjęcia.') });
    } finally {
        input.value = '';
    }
});

app.ports.jsDownloadCsv?.subscribe(({ fileName, content }) => {
    const blob = new Blob([content], { type: 'text/csv;charset=utf-8' });
    const objectUrl = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = objectUrl;
    link.download = fileName;
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();
    link.remove();
    window.setTimeout(() => URL.revokeObjectURL(objectUrl), 0);
});

window.addEventListener('hashchange', () => {
    if (app.ports && app.ports.hashChanged) {
        app.ports.hashChanged.send(window.location.hash || '');
    }
});

if (app.ports?.webNfcSupportReceived) {
    app.ports.webNfcSupportReceived.send('NDEFReader' in window);
}
if (app.ports?.jsWriteNfc) {
    app.ports.jsWriteNfc.subscribe(async value => {
        const setNfcOperation = operation => app.ports.nfcOperationReceived?.send(operation);
        setNfcOperation('writing');
        try {
            if (!('NDEFReader' in window)) throw new Error('unsupported');
            await new NDEFReader().write({ records: [{ recordType: 'url', data: String(value || '').trim() }] });
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'NFC tag written.' : 'Zapisano tag NFC.');
        } catch (_) {
            app.ports.operationError.send(savedLanguage === 'en' ? 'Could not write the NFC tag.' : 'Nie udało się zapisać tagu NFC.');
        } finally {
            setNfcOperation('');
        }
    });
}

if (app.ports && app.ports.jsSaveConsent) {
    app.ports.jsSaveConsent.subscribe(consent => {
        const analyticsEnabled = Boolean(consent.analytics);
        localStorage.setItem('beelog_consent', JSON.stringify({
            necessary: true,
            analytics: analyticsEnabled,
            decidedAt: new Date().toISOString()
        }));
        syncAnalyticsConsent(analyticsEnabled);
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

let activeOrderDrag = null;
let activeOrderTarget = null;
let activeOrderList = null;
const orderCardFromTarget = target => target?.closest?.('[data-order-collection][data-order-id]');
const orderDropTarget = (card, clientY) => {
    const bounds = card.getBoundingClientRect();
    const cards = [...card.parentElement.children].filter(child => child.matches?.('[data-order-collection][data-order-id]'));
    return {
        targetId: card.dataset.orderId,
        after: cards[cards.length - 1] === card || clientY >= bounds.top + bounds.height / 2
    };
};
document.addEventListener('dragstart', event => {
    const card = orderCardFromTarget(event.target);
    if (!card) return;
    activeOrderDrag = {
        collection: card.dataset.orderCollection,
        apiaryId: card.dataset.orderApiaryId || '',
        draggedId: card.dataset.orderId
    };
    activeOrderTarget = null;
    activeOrderList = card.parentElement;
    if (event.dataTransfer) {
        event.dataTransfer.effectAllowed = 'move';
        event.dataTransfer.setData('text/plain', activeOrderDrag.draggedId);
    }
}, true);
document.addEventListener('dragover', event => {
    const hit = document.elementFromPoint(event.clientX, event.clientY);
    let card = orderCardFromTarget(hit) || orderCardFromTarget(event.target);
    if (!card && activeOrderList) {
        const bounds = activeOrderList.getBoundingClientRect();
        const cards = [...activeOrderList.children].filter(child => child.matches?.('[data-order-collection][data-order-id]'));
        if (cards.length && event.clientX >= bounds.left && event.clientX <= bounds.right && event.clientY >= bounds.top && event.clientY <= bounds.bottom) {
            card = cards[cards.length - 1];
            activeOrderTarget = { targetId: card.dataset.orderId, after: true };
            event.preventDefault();
            return;
        }
    }
    if (!card) return;
    event.preventDefault();
    activeOrderTarget = orderDropTarget(card, event.clientY);
}, true);
document.addEventListener('drop', event => {
    let card = orderCardFromTarget(document.elementFromPoint(event.clientX, event.clientY)) || orderCardFromTarget(event.target);
    if (!activeOrderDrag || !app.ports.orderDropReceived) return;
    if (!card && activeOrderList) {
        const bounds = activeOrderList.getBoundingClientRect();
        const cards = [...activeOrderList.children].filter(child => child.matches?.('[data-order-collection][data-order-id]'));
        if (cards.length && event.clientX >= bounds.left && event.clientX <= bounds.right && event.clientY >= bounds.top && event.clientY <= bounds.bottom) {
            card = cards[cards.length - 1];
            activeOrderTarget = { targetId: card.dataset.orderId, after: true };
        }
    }
    const target = card ? orderDropTarget(card, event.clientY) : activeOrderTarget;
    if (!target) return;
    event.preventDefault();
    app.ports.orderDropReceived.send({
        ...activeOrderDrag,
        ...target
    });
}, true);
document.addEventListener('dragend', () => {
    activeOrderDrag = null;
    activeOrderTarget = null;
    activeOrderList = null;
}, true);

// Korpus reordering follows the same native HTML drag-and-drop flow as lists.
let activeKorpusDrag = false;
const korpusDropTarget = (hit, clientY) => {
    const zone = hit?.closest('[data-korpus-drop]');
    const card = hit?.closest('[data-korpus-card]');
    if (zone) {
        const [apiaryId, hiveId, korpusId] = zone.dataset.korpusDrop.split('|');
        return { apiaryId, hiveId, korpusId, after: zone.dataset.korpusDrop.endsWith('|after') };
    }
    if (card) {
        const [apiaryId, hiveId, korpusId] = card.dataset.korpusCard.split('|');
        return { apiaryId, hiveId, korpusId, after: clientY > card.getBoundingClientRect().top + card.getBoundingClientRect().height / 2 };
    }
    return null;
};
document.addEventListener('dragstart', event => {
    if (!event.target.closest?.('[data-korpus-drag-handle]')) return;
    activeKorpusDrag = true;
    if (event.dataTransfer) {
        event.dataTransfer.effectAllowed = 'move';
        event.dataTransfer.setData('text/plain', event.target.closest('[data-korpus-drag-handle]').dataset.korpusDragHandle);
    }
}, true);
document.addEventListener('dragover', event => {
    if (!activeKorpusDrag || !korpusDropTarget(document.elementFromPoint(event.clientX, event.clientY), event.clientY)) return;
    event.preventDefault();
    if (event.dataTransfer) event.dataTransfer.dropEffect = 'move';
}, true);
document.addEventListener('drop', event => {
    if (!activeKorpusDrag) return;
    event.preventDefault();
    app.ports.korpusDropReceived.send(korpusDropTarget(document.elementFromPoint(event.clientX, event.clientY), event.clientY) || {});
}, true);
document.addEventListener('dragend', event => {
    if (!event.target.closest?.('[data-korpus-drag-handle]')) return;
    activeKorpusDrag = false;
}, true);

function sendQueenRearingState(data) {
    if (app.ports.queenRearingReceived) {
        const rearingBatches = (data.rearingBatches || []).map(batch => ({ ...batch, deadlineEpoch: computeBatchDeadline(batch) }));
        app.ports.queenRearingReceived.send({ ...data, rearingBatches });
    }
}

function localDateTimeToDate(localDateTime, timeZone) {
    const match = /^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?$/.exec(localDateTime || '');
    if (!match) throw new Error('Enter a valid graft date.');
    const [, year, month, day, hour, minute] = match.map(Number);
    const wanted = Date.UTC(year, month - 1, day, hour || 0, minute || 0);
    let result = wanted;
    for (let i = 0; i < 4; i += 1) {
        const parts = new Intl.DateTimeFormat('en-CA', { timeZone, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date(result));
        const values = Object.fromEntries(parts.map(part => [part.type, part.value]));
        const represented = Date.UTC(Number(values.year), Number(values.month) - 1, Number(values.day), Number(values.hour), Number(values.minute));
        const adjustment = wanted - represented;
        result += adjustment;
        if (adjustment === 0) break;
    }
    return new Date(result);
}

function dateToLocalDateTime(date, timeZone) {
    const parts = new Intl.DateTimeFormat('en-CA', { timeZone: timeZone || 'UTC', year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(date);
    const values = Object.fromEntries(parts.map(part => [part.type, part.value]));
    return `${values.year}-${values.month}-${values.day}T${values.hour}:${values.minute}`;
}

function normalizeRearingBatch(batch) {
    const zone = batch.timeZone || 'UTC';
    const normalized = { ...batch };
    for (const key of ['graftedAt', 'starterTransferAt', 'isolationAt', 'emergenceAt']) {
        if (normalized[key] && typeof normalized[key].toDate === 'function') normalized[key] = dateToLocalDateTime(normalized[key].toDate(), zone).slice(0, 10);
    }
    return normalized;
}

function computeBatchDeadline(batch) {
    const field = batch.status === 'W_STARTERZE' ? 'starterTransferAt' : batch.status === 'W_FINISHERZE' ? 'isolationAt' : batch.status === 'W_CIEPLARCE' ? 'emergenceAt' : null;
    if (!field || !batch[field]) return null;
    const date = typeof batch[field].toDate === 'function'
        ? batch[field].toDate()
        : localDateTimeToDate(batch[field], batch.timeZone || 'UTC');
    return Number.isFinite(date.getTime()) ? date.getTime() : null;
}

const todayNow = new Date();
const padTwo = (n) => String(n).padStart(2, '0');
const todayStr = `${todayNow.getFullYear()}-${padTwo(todayNow.getMonth() + 1)}-${padTwo(todayNow.getDate())}`;
if (app.ports.todayReceived) {
    app.ports.todayReceived.send(todayStr);
}
if (app.ports.currentEpochReceived) {
    app.ports.currentEpochReceived.send(Date.now());
    window.setInterval(() => app.ports.currentEpochReceived.send(Date.now()), 60000);
}

// Auth state observer
onAuthStateChanged(auth, (user) => {
    isFirebaseAuthenticated = Boolean(user);
    if (user) {
        document.getElementById('google-signin-button')?.replaceChildren();
    }
    if (window.__E2E__) return;
    if (user) {
        app.ports.authStateChanged.send({
            uid: user.uid,
            email: user.email || ""
        });
    } else {
        releaseAllSubscriptions();
        queenRearingUnsubscribers.forEach(unsubscribe => unsubscribe());
        queenRearingUnsubscribers = [];
        queenRearingUid = null;
        queenRearingLoad = null;
        queenRearingCache = null;
        app.ports.authStateChanged.send({
            uid: "",
            email: ""
        });
    }
});

// Outgoing port handlers from Elm
app.ports.jsLogout.subscribe(async () => {
    releaseAllSubscriptions();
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
            const deletingUid = auth.currentUser?.uid || '';
            const slug = state.publicProfileSlugs?.[deletingUid];
            state.publicProfiles = (state.publicProfiles || []).filter(profile => profile.slug !== slug);
            if (state.publicProfileSlugs) delete state.publicProfileSlugs[deletingUid];
            localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
            localStorage.removeItem('__E2E_STATE__');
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

app.ports.jsLoadUserSettings.subscribe(async ({ uid, email }) => {
    let currentDarkMode = localStorage.getItem('beelog_darkMode') === 'true';
    let currentLanguage = localStorage.getItem('beelog_language') === 'en' ? 'en' : 'pl';
    const defaultFrameTypes = ["Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant"];
    const defaultUlikTypes = ["Mini plus", "Odkład wielkopolski", "Apidea"];
    const defaultBreedLines = ["car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka"];
    const defaultHatchingToMatingDays = 12;
    const defaultMaxUlikHistoryLimit = 40;
    const defaultEnableTrutowiska = true;
    const defaultEnablePasieczyskaTowarowe = true;
    const defaultEnableQueenRearing = false;
    const defaultGraftCount = 24;
    const defaultStarterDurationDays = 1;
    const defaultIsolationDay = 10;
    const defaultEmergenceDay = 12;
    if (window.__E2E__) {
        const state = getE2EState();
        const settings = state.userSettings || {
            frameTypes: defaultFrameTypes,
            ulikTypes: defaultUlikTypes,
            breedLines: defaultBreedLines,
            darkMode: currentDarkMode,
            language: currentLanguage,
            hatchingToMatingDays: defaultHatchingToMatingDays,
            maxUlikHistoryLimit: defaultMaxUlikHistoryLimit,
            enableTrutowiska: defaultEnableTrutowiska,
            enablePasieczyskaTowarowe: defaultEnablePasieczyskaTowarowe
            , enableQueenRearing: defaultEnableQueenRearing
            , enableBreedingEvaluation: false
            , enableVarroaMonitoring: false
            , defaultGraftCount, starterDurationDays: defaultStarterDurationDays
            , isolationDay: defaultIsolationDay, emergenceDay: defaultEmergenceDay
            , trelloApiKey: ''
            , trelloToken: ''
            , trelloBoardUrl: ''
            , trelloBoardId: ''
            , trelloListId: ''
            , trelloListStarterId: ''
            , trelloListFinisherId: ''
            , trelloListIncubatorId: ''
            , trelloListCompletedId: ''
        };
        localStorage.setItem('beelog_darkMode', settings.darkMode ? 'true' : 'false');
        applyDarkMode(settings.darkMode);
        localStorage.setItem('beelog_language', settings.language === 'en' ? 'en' : 'pl');
        app.ports.userSettingsReceived.send(settings);
        return;
    }
    try {
        const docRef = doc(db, "users", uid);
        const docSnap = await getDoc(docRef);
        let frameTypesVal = defaultFrameTypes;
        let ulikTypesVal = defaultUlikTypes;
        let breedLinesVal = defaultBreedLines;
        let hatchingToMatingDaysVal = defaultHatchingToMatingDays;
        let maxUlikHistoryLimitVal = defaultMaxUlikHistoryLimit;
        let enableTrutowiskaVal = defaultEnableTrutowiska;
        let enablePasieczyskaTowaroweVal = defaultEnablePasieczyskaTowarowe;
        let enableQueenRearingVal = defaultEnableQueenRearing;
        let enableBreedingEvaluationVal = false;
        let enableVarroaMonitoringVal = false;
        let defaultGraftCountVal = defaultGraftCount;
        let starterDurationDaysVal = defaultStarterDurationDays;
        let isolationDayVal = defaultIsolationDay;
        let emergenceDayVal = defaultEmergenceDay;
        let languageVal = currentLanguage;
        let trelloApiKeyVal = '';
        let trelloTokenVal = '';
        let trelloBoardUrlVal = '';
        let trelloBoardIdVal = '';
        let trelloListIdVal = '';
        let trelloListStarterIdVal = '';
        let trelloListFinisherIdVal = '';
        let trelloListIncubatorIdVal = '';
        let trelloListCompletedIdVal = '';
        const emailToSave = email || (auth.currentUser ? auth.currentUser.email : "");
        if (docSnap.exists()) {
            const data = docSnap.data();
            if (data.frameTypes) frameTypesVal = data.frameTypes;
            if (data.ulikTypes) ulikTypesVal = data.ulikTypes;
            if (data.breedLines) breedLinesVal = data.breedLines;
            if (data.hatchingToMatingDays !== undefined) hatchingToMatingDaysVal = data.hatchingToMatingDays;
            if (data.maxUlikHistoryLimit !== undefined) maxUlikHistoryLimitVal = data.maxUlikHistoryLimit;
            if (data.enableTrutowiska !== undefined) enableTrutowiskaVal = data.enableTrutowiska;
            if (data.enablePasieczyskaTowarowe !== undefined) enablePasieczyskaTowaroweVal = data.enablePasieczyskaTowarowe;
            if (data.enableQueenRearing !== undefined) enableQueenRearingVal = data.enableQueenRearing;
            if (data.enableBreedingEvaluation !== undefined) enableBreedingEvaluationVal = data.enableBreedingEvaluation;
            if (data.enableVarroaMonitoring !== undefined) enableVarroaMonitoringVal = data.enableVarroaMonitoring === true || data.enableVarroaMonitoring === 'true';
            if (data.defaultGraftCount !== undefined) defaultGraftCountVal = data.defaultGraftCount;
            if (data.starterDurationDays !== undefined) starterDurationDaysVal = data.starterDurationDays;
            if (data.isolationDay !== undefined) isolationDayVal = data.isolationDay;
            if (data.emergenceDay !== undefined) emergenceDayVal = data.emergenceDay;
            if (data.language === 'en' || data.language === 'pl') languageVal = data.language;
            if (typeof data.trelloApiKey === 'string') trelloApiKeyVal = data.trelloApiKey;
            if (typeof data.trelloToken === 'string') trelloTokenVal = data.trelloToken;
            if (typeof data.trelloBoardUrl === 'string') trelloBoardUrlVal = data.trelloBoardUrl;
            if (typeof data.trelloBoardId === 'string') trelloBoardIdVal = data.trelloBoardId;
            if (typeof data.trelloListId === 'string') trelloListIdVal = data.trelloListId;
            if (typeof data.trelloListStarterId === 'string') trelloListStarterIdVal = data.trelloListStarterId;
            if (typeof data.trelloListFinisherId === 'string') trelloListFinisherIdVal = data.trelloListFinisherId;
            if (typeof data.trelloListIncubatorId === 'string') trelloListIncubatorIdVal = data.trelloListIncubatorId;
            if (typeof data.trelloListCompletedId === 'string') trelloListCompletedIdVal = data.trelloListCompletedId;
            const missingQueenDefaults = {};
            if (data.enableQueenRearing === undefined) missingQueenDefaults.enableQueenRearing = defaultEnableQueenRearing;
            if (data.defaultGraftCount === undefined) missingQueenDefaults.defaultGraftCount = defaultGraftCount;
            if (data.starterDurationDays === undefined) missingQueenDefaults.starterDurationDays = defaultStarterDurationDays;
            if (data.isolationDay === undefined) missingQueenDefaults.isolationDay = defaultIsolationDay;
            if (data.emergenceDay === undefined) missingQueenDefaults.emergenceDay = defaultEmergenceDay;
            if (Object.keys(missingQueenDefaults).length) await setDoc(docRef, missingQueenDefaults, { merge: true });
            if (data.language === undefined) await setDoc(docRef, { language: languageVal }, { merge: true });
            if (data.darkMode !== undefined) {
                currentDarkMode = data.darkMode;
            } else {
                await setDoc(docRef, { darkMode: currentDarkMode, email: emailToSave }, { merge: true });
            }
            if (emailToSave && data.email !== emailToSave) {
                await setDoc(docRef, { email: emailToSave }, { merge: true });
            }
        } else {
            await setDoc(docRef, { email: emailToSave, frameTypes: frameTypesVal, ulikTypes: ulikTypesVal, breedLines: breedLinesVal, darkMode: currentDarkMode, language: languageVal, hatchingToMatingDays: hatchingToMatingDaysVal, maxUlikHistoryLimit: maxUlikHistoryLimitVal, enableTrutowiska: enableTrutowiskaVal, enablePasieczyskaTowarowe: enablePasieczyskaTowaroweVal, enableQueenRearing: defaultEnableQueenRearing, enableBreedingEvaluation: false, defaultGraftCount, starterDurationDays: defaultStarterDurationDays, isolationDay: defaultIsolationDay, emergenceDay: defaultEmergenceDay });
        }
        localStorage.setItem('beelog_darkMode', currentDarkMode ? 'true' : 'false');
        applyDarkMode(currentDarkMode);
        localStorage.setItem('beelog_language', languageVal);
        app.ports.userSettingsReceived.send({ frameTypes: frameTypesVal, ulikTypes: ulikTypesVal, breedLines: breedLinesVal, darkMode: currentDarkMode, language: languageVal, hatchingToMatingDays: hatchingToMatingDaysVal, maxUlikHistoryLimit: maxUlikHistoryLimitVal, enableTrutowiska: enableTrutowiskaVal, enablePasieczyskaTowarowe: enablePasieczyskaTowaroweVal, enableQueenRearing: enableQueenRearingVal, enableBreedingEvaluation: enableBreedingEvaluationVal, enableVarroaMonitoring: enableVarroaMonitoringVal, defaultGraftCount: defaultGraftCountVal, starterDurationDays: starterDurationDaysVal, isolationDay: isolationDayVal, emergenceDay: emergenceDayVal, trelloApiKey: trelloApiKeyVal, trelloToken: trelloTokenVal, trelloBoardUrl: trelloBoardUrlVal, trelloBoardId: trelloBoardIdVal, trelloListId: trelloListIdVal, trelloListStarterId: trelloListStarterIdVal, trelloListFinisherId: trelloListFinisherIdVal, trelloListIncubatorId: trelloListIncubatorIdVal, trelloListCompletedId: trelloListCompletedIdVal });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsSaveUserSettings.subscribe(async ({ uid, email, frameTypes, ulikTypes, breedLines, darkMode, language, hatchingToMatingDays, maxUlikHistoryLimit, enableTrutowiska, enablePasieczyskaTowarowe, enableQueenRearing, enableBreedingEvaluation, enableVarroaMonitoring, defaultGraftCount, starterDurationDays, isolationDay, emergenceDay, trelloApiKey, trelloToken, trelloBoardUrl, trelloBoardId, trelloListId, trelloListStarterId, trelloListFinisherId, trelloListIncubatorId, trelloListCompletedId }) => {
    if (darkMode !== undefined) {
        localStorage.setItem('beelog_darkMode', darkMode ? 'true' : 'false');
        applyDarkMode(darkMode);
    }
    if (language !== undefined) localStorage.setItem('beelog_language', language === 'en' ? 'en' : 'pl');
    const defaultFrameTypes = ["Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant"];
    const defaultUlikTypes = ["Mini plus", "Odkład wielkopolski", "Apidea"];
    const defaultBreedLines = ["car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka"];
    const defaultHatchingToMatingDays = 12;
    const defaultMaxUlikHistoryLimit = 40;
    const defaultEnableTrutowiska = true;
    const defaultEnablePasieczyskaTowarowe = true;
    if (window.__E2E__) {
        const state = getE2EState();
        state.userSettings = {
            frameTypes: frameTypes !== undefined ? frameTypes : (state.userSettings ? state.userSettings.frameTypes : defaultFrameTypes),
            ulikTypes: ulikTypes !== undefined ? ulikTypes : (state.userSettings ? state.userSettings.ulikTypes : defaultUlikTypes),
            breedLines: breedLines !== undefined ? breedLines : (state.userSettings ? state.userSettings.breedLines : defaultBreedLines),
            darkMode: darkMode !== undefined ? darkMode : (state.userSettings ? state.userSettings.darkMode : false),
            language: language !== undefined ? language : (state.userSettings ? (state.userSettings.language || 'pl') : 'pl'),
            hatchingToMatingDays: hatchingToMatingDays !== undefined ? hatchingToMatingDays : (state.userSettings ? state.userSettings.hatchingToMatingDays : defaultHatchingToMatingDays),
            maxUlikHistoryLimit: maxUlikHistoryLimit !== undefined ? maxUlikHistoryLimit : (state.userSettings ? state.userSettings.maxUlikHistoryLimit : defaultMaxUlikHistoryLimit),
            enableTrutowiska: enableTrutowiska !== undefined ? enableTrutowiska : (state.userSettings ? state.userSettings.enableTrutowiska : defaultEnableTrutowiska),
            enablePasieczyskaTowarowe: enablePasieczyskaTowarowe !== undefined ? enablePasieczyskaTowarowe : (state.userSettings ? state.userSettings.enablePasieczyskaTowarowe : defaultEnablePasieczyskaTowarowe)
            , enableQueenRearing: enableQueenRearing !== undefined ? enableQueenRearing : (state.userSettings ? state.userSettings.enableQueenRearing : false)
            , enableBreedingEvaluation: enableBreedingEvaluation !== undefined ? enableBreedingEvaluation : (state.userSettings ? state.userSettings.enableBreedingEvaluation : false)
            , enableVarroaMonitoring: enableVarroaMonitoring !== undefined ? enableVarroaMonitoring : (state.userSettings ? state.userSettings.enableVarroaMonitoring : false)
            , defaultGraftCount: defaultGraftCount ?? (state.userSettings?.defaultGraftCount ?? 24)
            , starterDurationDays: starterDurationDays ?? (state.userSettings?.starterDurationDays ?? 1)
            , isolationDay: isolationDay ?? (state.userSettings?.isolationDay ?? 10)
            , emergenceDay: emergenceDay ?? (state.userSettings?.emergenceDay ?? 12)
            , trelloApiKey: trelloApiKey !== undefined ? trelloApiKey : (state.userSettings?.trelloApiKey ?? '')
            , trelloToken: trelloToken !== undefined ? trelloToken : (state.userSettings?.trelloToken ?? '')
            , trelloBoardUrl: trelloBoardUrl !== undefined ? trelloBoardUrl : (state.userSettings?.trelloBoardUrl ?? '')
            , trelloBoardId: trelloBoardId !== undefined ? trelloBoardId : (state.userSettings?.trelloBoardId ?? '')
            , trelloListId: trelloListId !== undefined ? trelloListId : (state.userSettings?.trelloListId ?? '')
            , trelloListStarterId: trelloListStarterId !== undefined ? trelloListStarterId : (state.userSettings?.trelloListStarterId ?? '')
            , trelloListFinisherId: trelloListFinisherId !== undefined ? trelloListFinisherId : (state.userSettings?.trelloListFinisherId ?? '')
            , trelloListIncubatorId: trelloListIncubatorId !== undefined ? trelloListIncubatorId : (state.userSettings?.trelloListIncubatorId ?? '')
            , trelloListCompletedId: trelloListCompletedId !== undefined ? trelloListCompletedId : (state.userSettings?.trelloListCompletedId ?? '')
        };
        saveE2EState(state);
        return;
    }
    try {
        const docRef = doc(db, "users", uid);
        const dataToSave = {};
        const emailToSave = email || (auth.currentUser ? auth.currentUser.email : "");
        if (emailToSave) dataToSave.email = emailToSave;
        if (frameTypes !== undefined) dataToSave.frameTypes = frameTypes;
        if (ulikTypes !== undefined) dataToSave.ulikTypes = ulikTypes;
        if (breedLines !== undefined) dataToSave.breedLines = breedLines;
        if (darkMode !== undefined) dataToSave.darkMode = darkMode;
        if (language !== undefined) dataToSave.language = language === 'en' ? 'en' : 'pl';
        if (hatchingToMatingDays !== undefined) dataToSave.hatchingToMatingDays = hatchingToMatingDays;
        if (maxUlikHistoryLimit !== undefined) dataToSave.maxUlikHistoryLimit = maxUlikHistoryLimit;
        if (enableTrutowiska !== undefined) dataToSave.enableTrutowiska = enableTrutowiska;
        if (enablePasieczyskaTowarowe !== undefined) dataToSave.enablePasieczyskaTowarowe = enablePasieczyskaTowarowe;
        if (enableQueenRearing !== undefined) dataToSave.enableQueenRearing = enableQueenRearing;
        if (enableBreedingEvaluation !== undefined) dataToSave.enableBreedingEvaluation = enableBreedingEvaluation;
        if (enableVarroaMonitoring !== undefined) dataToSave.enableVarroaMonitoring = enableVarroaMonitoring;
        if (defaultGraftCount !== undefined) dataToSave.defaultGraftCount = defaultGraftCount;
        if (starterDurationDays !== undefined) dataToSave.starterDurationDays = starterDurationDays;
        if (isolationDay !== undefined) dataToSave.isolationDay = isolationDay;
        if (emergenceDay !== undefined) dataToSave.emergenceDay = emergenceDay;
        if (trelloApiKey !== undefined) dataToSave.trelloApiKey = trelloApiKey;
        if (trelloToken !== undefined) dataToSave.trelloToken = trelloToken;
        if (trelloBoardUrl !== undefined) dataToSave.trelloBoardUrl = trelloBoardUrl;
        if (trelloBoardId !== undefined) dataToSave.trelloBoardId = trelloBoardId;
        if (trelloListId !== undefined) dataToSave.trelloListId = trelloListId;
        if (trelloListStarterId !== undefined) dataToSave.trelloListStarterId = trelloListStarterId;
        if (trelloListFinisherId !== undefined) dataToSave.trelloListFinisherId = trelloListFinisherId;
        if (trelloListIncubatorId !== undefined) dataToSave.trelloListIncubatorId = trelloListIncubatorId;
        if (trelloListCompletedId !== undefined) dataToSave.trelloListCompletedId = trelloListCompletedId;
        await setDoc(docRef, dataToSave, { merge: true });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

const queenCollections = ['breederQueens', 'starterColonies', 'finisherColonies', 'breedingFrames', 'rearingBatches'];
const queenResourceKinds = ['breederQueens', 'starterColonies', 'finisherColonies', 'breedingFrames'];
const activeBatchStatuses = ['W_STARTERZE', 'W_FINISHERZE', 'W_CIEPLARCE'];
const newLocalId = () => `qr-${Date.now()}-${Math.random().toString(36).slice(2, 9)}`;
let queenRearingUid = null;
let queenRearingLoad = null;
let queenRearingUnsubscribers = [];
let queenRearingCache = null;

function normalizeBreedingFrame(record) {
    const baseUrl = window.location.href.split('#')[0];
    const nfcTagId = (record.nfcTagId && String(record.nfcTagId).trim()) || record.id;
    const nfcLink = (record.nfcLink && String(record.nfcLink).trim()) || `${baseUrl}#breeding-frame/${record.id}`;
    return { ...record, nfcTagId, nfcLink };
}

async function migrateLegacyQueenCollection(uid, name) {
    const legacy = await getDocs(collection(db, 'users', uid, name));
    for (const item of legacy.docs) {
        const target = doc(db, name, item.id);
        const current = await getDoc(target);
        if (!current.exists()) {
            await setDoc(target, { ...item.data(), id: item.id, userId: uid });
        } else if (current.data().userId !== uid) {
            throw new Error(`Cannot migrate ${name}/${item.id}: document ID is already owned by another user.`);
        }
        await deleteDoc(item.ref);
    }
}

async function reloadQueenRearing(uid) {
    if (queenRearingUid === uid) return queenRearingLoad;
    queenRearingUnsubscribers.forEach(unsubscribe => unsubscribe());
    queenRearingUnsubscribers = [];
    queenRearingUid = uid;
    queenRearingCache = Object.fromEntries(queenCollections.map(name => [name, []]));
    const loadedCollections = new Set();
    queenRearingLoad = (async () => {
        // Legacy data is migrated once when the user's queen-rearing view is first loaded.
        await Promise.all(queenCollections.map(name => migrateLegacyQueenCollection(uid, name)));
        queenCollections.forEach(name => {
            const q = query(collection(db, name), where('userId', '==', uid));
            const unsubscribe = onSnapshot(q, snapshot => {
                queenRearingCache[name] = snapshot.docs.map(item => {
                    const record = { id: item.id, ...item.data() };
                    if (name === 'rearingBatches') return normalizeRearingBatch(record);
                    if (name === 'breedingFrames') return normalizeBreedingFrame(record);
                    return record;
                });
                loadedCollections.add(name);
                if (loadedCollections.size === queenCollections.length) {
                    sendQueenRearingState(queenRearingCache);
                }
            }, error => app.ports.operationError.send(error.message));
            queenRearingUnsubscribers.push(unsubscribe);
        });
    })();
    return queenRearingLoad;
}

app.ports.jsLoadQueenRearing?.subscribe(async (uid) => {
    if (window.__E2E__) {
        const state = getE2EState();
        sendQueenRearingState(state.queenRearing);
        return;
    }
    try {
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsCreateQueenResource?.subscribe(async ({ uid, kind, fields }) => {
    if (!queenResourceKinds.includes(kind)) return;
    const id = newLocalId();
    const record = kind === 'breedingFrames'
        ? normalizeBreedingFrame({ ...fields, id })
        : { ...fields, id };
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            if (kind === 'breedingFrames') {
                const frames = state.queenRearing.breedingFrames || [];
                const num = String(record.number || '').trim().toLowerCase();
                const tag = String(record.nfcTagId || '').trim().toLowerCase();
                if (!num) throw new Error('Enter a breeding frame number.');
                if (frames.some(f => String(f.number || '').trim().toLowerCase() === num)) throw new Error('A breeding frame with this number already exists.');
                if (!Number.isInteger(record.larvaeCount) || record.larvaeCount < 1) throw new Error('Enter a positive larvae count.');
                if (frames.some(f => String(f.nfcTagId || '').trim().toLowerCase() === tag)) throw new Error('This NFC tag code is already assigned to another breeding frame.');
            }
            state.queenRearing[kind] = [...(state.queenRearing[kind] || []), record];
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await setDoc(doc(db, kind, id), { ...record, userId: uid });
        await reloadQueenRearing(uid);
        app.ports.successMessageReceived.send('Queen-rearing resource saved.');
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateQueenResource?.subscribe(async ({ uid, kind, id, fields }) => {
    if (!queenResourceKinds.includes(kind)) return;
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            if (kind === 'breedingFrames') {
                const frames = state.queenRearing.breedingFrames || [];
                const num = String(fields.number || '').trim().toLowerCase();
                const tag = String(fields.nfcTagId || '').trim().toLowerCase();
                if (!num) throw new Error('Enter a breeding frame number.');
                if (frames.some(f => f.id !== id && String(f.number || '').trim().toLowerCase() === num)) throw new Error('A breeding frame with this number already exists.');
                if (!Number.isInteger(fields.larvaeCount) || fields.larvaeCount < 1) throw new Error('Enter a positive larvae count.');
                if (!tag) throw new Error('Enter an NFC tag code.');
                if (frames.some(f => f.id !== id && String(f.nfcTagId || '').trim().toLowerCase() === tag)) throw new Error('This NFC tag code is already assigned to another breeding frame.');
            }
            state.queenRearing[kind] = (state.queenRearing[kind] || []).map(item => item.id === id ? { ...item, ...fields } : item);
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await updateDoc(doc(db, kind, id), fields);
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsDeleteQueenResource?.subscribe(async ({ uid, kind, id }) => {
    if (!queenResourceKinds.includes(kind)) return;
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const resource = (state.queenRearing[kind] || []).find(item => item.id === id);
            if (resource?.activeBatchId) throw new Error('This colony is reserved by an active batch.');
            if (kind === 'breederQueens' && state.queenRearing.rearingBatches.some(batch => batch.breederQueenId === id)) throw new Error('A breeder queen referenced by a batch cannot be deleted. Retire it instead.');
            if (kind === 'breedingFrames' && state.queenRearing.rearingBatches.some(batch => batch.breedingFrameId === id && activeBatchStatuses.includes(batch.status))) throw new Error('A breeding frame assigned to an active batch cannot be deleted.');
            state.queenRearing[kind] = (state.queenRearing[kind] || []).filter(item => item.id !== id);
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const resourceRef = doc(db, kind, id);
            const resourceQuery = kind === 'breederQueens'
                ? query(collection(db, 'rearingBatches'), where('userId', '==', uid), where('breederQueenId', '==', id))
                : (kind === 'breedingFrames'
                    ? query(collection(db, 'rearingBatches'), where('userId', '==', uid), where('breedingFrameId', '==', id))
                    : null);
            const [resource, batches] = await Promise.all([transaction.get(resourceRef), resourceQuery ? transaction.get(resourceQuery) : Promise.resolve(null)]);
            if (!resource.exists()) return;
            if (resource.data().activeBatchId) throw new Error('This colony is reserved by an active batch.');
            if (kind === 'breederQueens' && batches && !batches.empty) throw new Error('A breeder queen referenced by a batch cannot be deleted. Retire it instead.');
            if (kind === 'breedingFrames' && batches && batches.docs.some(b => activeBatchStatuses.includes(b.data().status))) throw new Error('A breeding frame assigned to an active batch cannot be deleted.');
            transaction.delete(resourceRef);
        });
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsCreatePlannedRearingBatch?.subscribe(async ({ uid, year, fields }) => {
    const batchId = newLocalId();
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const nextNumber = (state.queenRearing.sequences[year] || 0) + 1;
            state.queenRearing.sequences[year] = nextNumber;
            state.queenRearing.rearingBatches.push({ ...fields, id: batchId, number: `${year}/${nextNumber}`, status: 'ZAPLANOWANA' });
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const sequenceRef = doc(db, 'users', uid, 'rearingSequences', year);
            const sequence = await transaction.get(sequenceRef);
            const previousNumber = sequence.exists() ? sequence.data().lastNumber || 0 : 0;
            const nextNumber = previousNumber + 1;
            const batchRef = doc(db, 'rearingBatches', batchId);
            transaction.set(sequenceRef, { lastNumber: nextNumber });
            transaction.set(batchRef, { ...fields, id: batchId, userId: uid, number: `${year}/${nextNumber}`, status: 'ZAPLANOWANA' });
        });
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

function periodsConflict(p1, p2) {
    return p1.startDate < p2.endDate && p2.startDate < p1.endDate;
}

function resolveMilestoneDateStr(savedDate, offsetDays, graftDate) {
    if (savedDate && typeof savedDate === 'string' && savedDate.trim().length >= 10) {
        return savedDate.trim().slice(0, 10);
    }
    const d = new Date(graftDate + 'T00:00:00Z');
    d.setUTCDate(d.getUTCDate() + (offsetDays || 0));
    const pad = n => String(n).padStart(2, '0');
    return `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}`;
}

function isColonyAvailableInBatches(colonyId, isStarter, excludeBatchId, candidatePeriod, batches) {
    if (!candidatePeriod || !candidatePeriod.startDate || !candidatePeriod.endDate) return true;
    for (const b of (batches || [])) {
        if (b.id === excludeBatchId) continue;
        const status = b.status;
        const isReserving = isStarter
            ? (status === 'ZAPLANOWANA' || status === 'W_STARTERZE')
            : (status === 'ZAPLANOWANA' || status === 'W_STARTERZE' || status === 'W_FINISHERZE');
        if (!isReserving) continue;
        const bColonyId = isStarter ? b.starterColonyId : b.finisherColonyId;
        if (bColonyId !== colonyId) continue;
        const rawGraft = b.graftedAt?.toDate ? b.graftedAt.toDate().toISOString().slice(0, 10) : (b.graftedAt || '');
        const graftDate = rawGraft.slice(0, 10);
        if (!graftDate || graftDate.length < 10) continue;
        const rawTransfer = b.starterTransferAt?.toDate ? b.starterTransferAt.toDate().toISOString().slice(0, 10) : b.starterTransferAt;
        const rawIsolation = b.isolationAt?.toDate ? b.isolationAt.toDate().toISOString().slice(0, 10) : b.isolationAt;
        let start, end;
        if (isStarter) {
            start = graftDate;
            end = resolveMilestoneDateStr(rawTransfer, b.starterDurationDays || 1, graftDate);
        } else {
            start = resolveMilestoneDateStr(rawTransfer, b.starterDurationDays || 1, graftDate);
            end = resolveMilestoneDateStr(rawIsolation, b.isolationDay || 10, graftDate);
        }
        if (periodsConflict(candidatePeriod, { startDate: start, endDate: end })) {
            return false;
        }
    }
    return true;
}

app.ports.jsStartRearingBatch?.subscribe(async ({ uid, batchId, starterId, breederQueenId, breedingFrameId, graftCount, graftedAt, timeZone, starterDurationDays, isolationDay, emergenceDay, schedule }) => {
    try {
        const candidateStart = graftedAt.slice(0, 10);
        const candidateEnd = (schedule.starterTransferAt || resolveMilestoneDateStr(null, starterDurationDays, candidateStart)).slice(0, 10);
        const candidatePeriod = { startDate: candidateStart, endDate: candidateEnd };

        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === batchId);
            const starter = state.queenRearing.starterColonies.find(item => item.id === starterId);
            const queen = state.queenRearing.breederQueens.find(item => item.id === breederQueenId && item.active !== false);
            const frame = (state.queenRearing.breedingFrames || []).find(item => item.id === breedingFrameId);
            if (!batch || batch.status !== 'ZAPLANOWANA') throw new Error('Only a planned batch can be started.');
            if (!starter || (starter.activeBatchId && starter.activeBatchId !== batchId)) throw new Error('The selected starter is already reserved.');
            if (!isColonyAvailableInBatches(starterId, true, batchId, candidatePeriod, state.queenRearing.rearingBatches)) {
                throw new Error('The selected starter is already reserved.');
            }
            if (!queen) throw new Error('Select an active breeder queen.');
            if (!frame) throw new Error('Choose a breeding frame with an NFC tag.');
            if (!Number.isInteger(graftCount) || graftCount < 1) throw new Error('Enter a positive whole graft count.');
            Object.assign(batch, { status: 'W_STARTERZE', breederQueenId, breedingFrameId, graftCount, starterColonyId: starterId, graftedAt, timeZone, starterDurationDays, isolationDay, emergenceDay, ...schedule });
            Object.assign(starter, { availability: 'ZAJETY', activeBatchId: batchId });
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            await syncTrelloBatchListOnTransition(uid, batch);
            return;
        }
        const graftDate = localDateTimeToDate(graftedAt, timeZone);
        const timestamps = Object.fromEntries(Object.entries(schedule).map(([key, value]) => [key, Timestamp.fromDate(localDateTimeToDate(value, timeZone))]));
        await runTransaction(db, async (transaction) => {
            const batchRef = doc(db, 'rearingBatches', batchId);
            const starterRef = doc(db, 'starterColonies', starterId);
            const breederRef = doc(db, 'breederQueens', breederQueenId);
            const frameRef = doc(db, 'breedingFrames', breedingFrameId);
            const [batch, starter, breeder, frame] = await Promise.all([transaction.get(batchRef), transaction.get(starterRef), transaction.get(breederRef), transaction.get(frameRef)]);
            if (!batch.exists() || batch.data().status !== 'ZAPLANOWANA') throw new Error('Only a planned batch can be started.');
            if (!starter.exists() || (starter.data().activeBatchId && starter.data().activeBatchId !== batchId)) throw new Error('The selected starter is already reserved.');
            if (!isColonyAvailableInBatches(starterId, true, batchId, candidatePeriod, queenRearingCache.rearingBatches)) {
                throw new Error('The selected starter is already reserved.');
            }
            if (!breeder.exists() || breeder.data().active === false) throw new Error('Select an active breeder queen.');
            if (!frame.exists()) throw new Error('Choose a breeding frame with an NFC tag.');
            if (!Number.isInteger(graftCount) || graftCount < 1) throw new Error('Enter a positive whole graft count.');
            transaction.update(batchRef, { status: 'W_STARTERZE', breederQueenId, breedingFrameId, graftCount, starterColonyId: starterId, graftedAt: Timestamp.fromDate(graftDate), timeZone, starterDurationDays, isolationDay, emergenceDay, ...timestamps });
            transaction.update(starterRef, { availability: 'ZAJETY', activeBatchId: batchId });
        });
        await reloadQueenRearing(uid);
        const startedBatch = queenRearingCache?.rearingBatches?.find(item => item.id === batchId);
        if (startedBatch) await syncTrelloBatchListOnTransition(uid, startedBatch);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsAssignRearingBatchResources?.subscribe(async ({ uid, batchId, starterId, finisherId, breedingFrameId, graftedAt, schedule }) => {
    try {
        const nextStarterId = starterId || null;
        const nextFinisherId = finisherId || null;
        const nextBreedingFrameId = breedingFrameId || null;
        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === batchId);
            if (!batch) throw new Error('Batch not found.');
            if (!nextBreedingFrameId || !(state.queenRearing.breedingFrames || []).some(f => f.id === nextBreedingFrameId)) {
                throw new Error('Choose a breeding frame with an NFC tag.');
            }
            const rawGraft = (batch.status === 'ZAPLANOWANA' && graftedAt) ? graftedAt : (batch.graftedAt || '');
            const graftDate = rawGraft.slice(0, 10);
            if (graftDate.length === 10) {
                const transferDate = resolveMilestoneDateStr((schedule && schedule.starterTransferAt) || batch.starterTransferAt, batch.starterDurationDays || 1, graftDate);
                const isolationDate = resolveMilestoneDateStr((schedule && schedule.isolationAt) || batch.isolationAt, batch.isolationDay || 10, graftDate);
                if (nextStarterId && !isColonyAvailableInBatches(nextStarterId, true, batchId, { startDate: graftDate, endDate: transferDate }, state.queenRearing.rearingBatches)) {
                    throw new Error('The selected starter is already reserved.');
                }
                if (nextFinisherId && !isColonyAvailableInBatches(nextFinisherId, false, batchId, { startDate: transferDate, endDate: isolationDate }, state.queenRearing.rearingBatches)) {
                    throw new Error('The selected finisher is already reserved.');
                }
            }
            if (batch.status === 'W_STARTERZE' && nextStarterId !== (batch.starterColonyId || null)) {
                if (nextStarterId) {
                    const nextStarter = state.queenRearing.starterColonies.find(item => item.id === nextStarterId);
                    if (!nextStarter || (nextStarter.activeBatchId && nextStarter.activeBatchId !== batchId)) {
                        throw new Error('The selected starter is already reserved.');
                    }
                    Object.assign(nextStarter, { availability: 'ZAJETY', activeBatchId: batchId });
                }
                if (batch.starterColonyId) {
                    const prevStarter = state.queenRearing.starterColonies.find(item => item.id === batch.starterColonyId);
                    if (prevStarter && prevStarter.activeBatchId === batchId) {
                        Object.assign(prevStarter, { availability: 'PUSTY', activeBatchId: null });
                    }
                }
            }
            if (batch.status === 'W_FINISHERZE' && nextFinisherId !== (batch.finisherColonyId || null)) {
                if (nextFinisherId) {
                    const nextFinisher = state.queenRearing.finisherColonies.find(item => item.id === nextFinisherId);
                    if (!nextFinisher || (nextFinisher.activeBatchId && nextFinisher.activeBatchId !== batchId)) {
                        throw new Error('The selected finisher is already reserved.');
                    }
                    Object.assign(nextFinisher, { availability: 'ZAJETY', activeBatchId: batchId });
                }
                if (batch.finisherColonyId) {
                    const prevFinisher = state.queenRearing.finisherColonies.find(item => item.id === batch.finisherColonyId);
                    if (prevFinisher && prevFinisher.activeBatchId === batchId) {
                        Object.assign(prevFinisher, { availability: 'PUSTY', activeBatchId: null });
                    }
                }
            }
            batch.starterColonyId = nextStarterId;
            batch.finisherColonyId = nextFinisherId;
            batch.breedingFrameId = nextBreedingFrameId;
            if (batch.status === 'ZAPLANOWANA' && graftedAt) {
                batch.graftedAt = graftedAt;
                if (schedule && typeof schedule === 'object') {
                    Object.assign(batch, schedule);
                }
            }
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const batchRef = doc(db, 'rearingBatches', batchId);
            const batchSnap = await transaction.get(batchRef);
            if (!batchSnap.exists()) throw new Error('Batch not found.');
            const batch = batchSnap.data();
            const rawGraft = (batch.status === 'ZAPLANOWANA' && graftedAt) ? graftedAt : (batch.graftedAt?.toDate ? batch.graftedAt.toDate().toISOString().slice(0, 10) : (batch.graftedAt || ''));
            const graftDate = rawGraft.slice(0, 10);
            if (graftDate.length === 10) {
                const rawTransfer = (schedule && schedule.starterTransferAt) || (batch.starterTransferAt?.toDate ? batch.starterTransferAt.toDate().toISOString().slice(0, 10) : batch.starterTransferAt);
                const rawIsolation = (schedule && schedule.isolationAt) || (batch.isolationAt?.toDate ? batch.isolationAt.toDate().toISOString().slice(0, 10) : batch.isolationAt);
                const transferDate = resolveMilestoneDateStr(rawTransfer, batch.starterDurationDays || 1, graftDate);
                const isolationDate = resolveMilestoneDateStr(rawIsolation, batch.isolationDay || 10, graftDate);
                if (nextStarterId && !isColonyAvailableInBatches(nextStarterId, true, batchId, { startDate: graftDate, endDate: transferDate }, queenRearingCache.rearingBatches)) {
                    throw new Error('The selected starter is already reserved.');
                }
                if (nextFinisherId && !isColonyAvailableInBatches(nextFinisherId, false, batchId, { startDate: transferDate, endDate: isolationDate }, queenRearingCache.rearingBatches)) {
                    throw new Error('The selected finisher is already reserved.');
                }
            }
            if (!nextBreedingFrameId) throw new Error('Choose a breeding frame with an NFC tag.');
            const frameSnap = await transaction.get(doc(db, 'breedingFrames', nextBreedingFrameId));
            if (!frameSnap.exists()) throw new Error('Choose a breeding frame with an NFC tag.');
            const updates = { starterColonyId: nextStarterId, finisherColonyId: nextFinisherId, breedingFrameId: nextBreedingFrameId };
            if (batch.status === 'W_STARTERZE' && nextStarterId !== (batch.starterColonyId || null)) {
                const prevRef = batch.starterColonyId ? doc(db, 'starterColonies', batch.starterColonyId) : null;
                const nextRef = nextStarterId ? doc(db, 'starterColonies', nextStarterId) : null;
                const [prevSnap, nextSnap] = await Promise.all([
                    prevRef ? transaction.get(prevRef) : Promise.resolve(null),
                    nextRef ? transaction.get(nextRef) : Promise.resolve(null)
                ]);
                if (nextRef) {
                    if (!nextSnap.exists() || (nextSnap.data().activeBatchId && nextSnap.data().activeBatchId !== batchId)) {
                        throw new Error('The selected starter is already reserved.');
                    }
                    transaction.update(nextRef, { availability: 'ZAJETY', activeBatchId: batchId });
                }
                if (prevRef && prevSnap && prevSnap.exists() && prevSnap.data().activeBatchId === batchId) {
                    transaction.update(prevRef, { availability: 'PUSTY', activeBatchId: null });
                }
            }
            if (batch.status === 'W_FINISHERZE' && nextFinisherId !== (batch.finisherColonyId || null)) {
                const prevRef = batch.finisherColonyId ? doc(db, 'finisherColonies', batch.finisherColonyId) : null;
                const nextRef = nextFinisherId ? doc(db, 'finisherColonies', nextFinisherId) : null;
                const [prevSnap, nextSnap] = await Promise.all([
                    prevRef ? transaction.get(prevRef) : Promise.resolve(null),
                    nextRef ? transaction.get(nextRef) : Promise.resolve(null)
                ]);
                if (nextRef) {
                    if (!nextSnap.exists() || (nextSnap.data().activeBatchId && nextSnap.data().activeBatchId !== batchId)) {
                        throw new Error('The selected finisher is already reserved.');
                    }
                    transaction.update(nextRef, { availability: 'ZAJETY', activeBatchId: batchId });
                }
                if (prevRef && prevSnap && prevSnap.exists() && prevSnap.data().activeBatchId === batchId) {
                    transaction.update(prevRef, { availability: 'PUSTY', activeBatchId: null });
                }
            }
            if (batch.status === 'ZAPLANOWANA' && graftedAt) {
                const timeZone = batch.timeZone || 'UTC';
                updates.graftedAt = Timestamp.fromDate(localDateTimeToDate(graftedAt, timeZone));
                if (schedule && typeof schedule === 'object') {
                    for (const [key, value] of Object.entries(schedule)) {
                        updates[key] = Timestamp.fromDate(localDateTimeToDate(value, timeZone));
                    }
                }
            }
            transaction.update(batchRef, updates);
        });
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsTransitionRearingBatch?.subscribe(async ({ uid, batchId, action, colonyId, count, incubatorBar }) => {
    const stages = { starter: 'starterColonies', finisher: 'finisherColonies' };
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === batchId);
            if (!batch) throw new Error('Batch not found.');
            const release = (kind, increment) => {
                if (!batch[`${kind}ColonyId`]) return;
                const colony = state.queenRearing[stages[kind]].find(item => item.id === batch[`${kind}ColonyId`]);
                if (colony) Object.assign(colony, { availability: 'PUSTY', activeBatchId: null, completedSeries: (colony.completedSeries || 0) + (increment ? 1 : 0) });
            };
            if (action === 'toFinisher') {
                if (batch.status !== 'W_STARTERZE' || !Number.isInteger(count) || count < 1 || count > batch.graftCount) throw new Error('Accepted cell count must be between 1 and the graft count.');
                const finisher = state.queenRearing.finisherColonies.find(item => item.id === colonyId);
                if (!finisher || (finisher.activeBatchId && finisher.activeBatchId !== batchId)) throw new Error('The selected finisher is already reserved.');
                const graftDate = (batch.graftedAt || '').slice(0, 10);
                const transferDate = resolveMilestoneDateStr(batch.starterTransferAt, batch.starterDurationDays || 1, graftDate);
                const isolationDate = resolveMilestoneDateStr(batch.isolationAt, batch.isolationDay || 10, graftDate);
                const candidatePeriod = { startDate: transferDate, endDate: isolationDate };
                if (!isColonyAvailableInBatches(colonyId, false, batchId, candidatePeriod, state.queenRearing.rearingBatches)) {
                    throw new Error('The selected finisher is already reserved.');
                }
                release('starter', true);
                Object.assign(finisher, { availability: 'ZAJETY', activeBatchId: batchId });
                Object.assign(batch, { status: 'W_FINISHERZE', acceptedCount: count, finisherColonyId: colonyId });
            } else if (action === 'zeroComplete') {
                if (batch.status !== 'W_STARTERZE' || count !== 0) throw new Error('Only a zero-acceptance starter batch can complete this way.');
                release('starter', true);
                Object.assign(batch, { status: 'ZAKONCZONA', acceptedCount: 0 });
            } else if (action === 'toIncubator') {
                if (batch.status !== 'W_FINISHERZE' || !batch.acceptedCount || !incubatorBar?.trim()) throw new Error('Enter an incubator bar number for an accepted batch.');
                release('finisher', true);
                Object.assign(batch, { status: 'W_CIEPLARCE', incubatorBar });
            } else if (action === 'completeDirect' || action === 'completeIncubator') {
                const maxCount = batch.acceptedCount;
                if (!['W_FINISHERZE', 'W_CIEPLARCE'].includes(batch.status) || !Number.isInteger(count) || count < 0 || count > maxCount) throw new Error('Emergence count is outside the accepted count.');
                if (action === 'completeDirect') release('finisher', true);
                Object.assign(batch, { status: 'ZAKONCZONA', emergedCount: count, incubatorBar: action === 'completeDirect' ? null : batch.incubatorBar });
            } else {
                throw new Error('Unsupported batch transition.');
            }
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            await syncTrelloBatchListOnTransition(uid, batch);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const batchRef = doc(db, 'rearingBatches', batchId);
            const batchSnap = await transaction.get(batchRef);
            if (!batchSnap.exists()) throw new Error('Batch not found.');
            const batch = batchSnap.data();
            const resourceIds = [batch.starterColonyId, batch.finisherColonyId, action === 'toFinisher' ? colonyId : null].filter(Boolean);
            const resourceRefs = resourceIds.map(id => doc(db, id === colonyId && action === 'toFinisher' ? 'finisherColonies' : (batch.finisherColonyId === id ? 'finisherColonies' : 'starterColonies'), id));
            const resources = await Promise.all(resourceRefs.map(ref => transaction.get(ref)));
            const byId = new Map(resources.map((item, index) => [resourceIds[index], { ref: resourceRefs[index], snap: item }]));
            const release = (kind, increment) => {
                const id = batch[`${kind}ColonyId`];
                if (!id) return;
                const resource = byId.get(id);
                if (!resource || !resource.snap.exists() || resource.snap.data().activeBatchId !== batchId) throw new Error('Batch resource reservation is inconsistent.');
                transaction.update(resource.ref, { availability: 'PUSTY', activeBatchId: null, completedSeries: (resource.snap.data().completedSeries || 0) + (increment ? 1 : 0) });
            };
            if (action === 'toFinisher') {
                if (batch.status !== 'W_STARTERZE' || !Number.isInteger(count) || count < 1 || count > batch.graftCount) throw new Error('Accepted cell count must be between 1 and the graft count.');
                const finisher = byId.get(colonyId);
                if (!finisher || !finisher.snap.exists() || (finisher.snap.data().activeBatchId && finisher.snap.data().activeBatchId !== batchId)) throw new Error('The selected finisher is already reserved.');
                const graftDate = (batch.graftedAt?.toDate ? batch.graftedAt.toDate().toISOString().slice(0, 10) : (batch.graftedAt || '')).slice(0, 10);
                const transferDate = resolveMilestoneDateStr(batch.starterTransferAt?.toDate ? batch.starterTransferAt.toDate().toISOString().slice(0, 10) : batch.starterTransferAt, batch.starterDurationDays || 1, graftDate);
                const isolationDate = resolveMilestoneDateStr(batch.isolationAt?.toDate ? batch.isolationAt.toDate().toISOString().slice(0, 10) : batch.isolationAt, batch.isolationDay || 10, graftDate);
                const candidatePeriod = { startDate: transferDate, endDate: isolationDate };
                if (!isColonyAvailableInBatches(colonyId, false, batchId, candidatePeriod, queenRearingCache.rearingBatches)) {
                    throw new Error('The selected finisher is already reserved.');
                }
                release('starter', true);
                transaction.update(finisher.ref, { availability: 'ZAJETY', activeBatchId: batchId });
                transaction.update(batchRef, { status: 'W_FINISHERZE', acceptedCount: count, finisherColonyId: colonyId });
            } else if (action === 'zeroComplete') {
                if (batch.status !== 'W_STARTERZE' || count !== 0) throw new Error('Only a zero-acceptance starter batch can complete this way.');
                release('starter', true);
                transaction.update(batchRef, { status: 'ZAKONCZONA', acceptedCount: 0 });
            } else if (action === 'toIncubator') {
                if (batch.status !== 'W_FINISHERZE' || !batch.acceptedCount || !incubatorBar?.trim()) throw new Error('Enter an incubator bar number for an accepted batch.');
                release('finisher', true);
                transaction.update(batchRef, { status: 'W_CIEPLARCE', incubatorBar });
            } else if (action === 'completeDirect' || action === 'completeIncubator') {
                const maxCount = batch.acceptedCount;
                if (!['W_FINISHERZE', 'W_CIEPLARCE'].includes(batch.status) || !Number.isInteger(count) || count < 0 || count > maxCount) throw new Error('Emergence count is outside the accepted count.');
                if (action === 'completeDirect') release('finisher', true);
                transaction.update(batchRef, { status: 'ZAKONCZONA', emergedCount: count, incubatorBar: action === 'completeDirect' ? null : batch.incubatorBar });
            } else {
                throw new Error('Unsupported batch transition.');
            }
        });
        await reloadQueenRearing(uid);
        const transitionedBatch = queenRearingCache?.rearingBatches?.find(item => item.id === batchId);
        if (transitionedBatch) await syncTrelloBatchListOnTransition(uid, transitionedBatch);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsCombineBatches?.subscribe(async ({ uid, sourceBatchId, targetBatchId, newGraftCount, newAcceptedCount, newCombinedFrom, newCombinedInto }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const sourceBatch = state.queenRearing.rearingBatches.find(item => item.id === sourceBatchId);
            const targetBatch = state.queenRearing.rearingBatches.find(item => item.id === targetBatchId);
            if (!sourceBatch || !targetBatch) throw new Error('Batch not found.');
            if (sourceBatch.id === targetBatch.id) throw new Error('Cannot combine a series with itself.');
            if (sourceBatch.status !== 'W_STARTERZE') throw new Error('Only a series in starter status can be combined.');
            if (!['W_STARTERZE', 'W_FINISHERZE'].includes(targetBatch.status)) throw new Error('Target series must be in starter or finisher status.');
            const sourceDay = (sourceBatch.graftedAt || '').slice(0, 10);
            const targetDay = (targetBatch.graftedAt || '').slice(0, 10);
            if (!sourceDay || sourceDay !== targetDay) throw new Error('Series must share the same graft date.');
            if (sourceBatch.starterColonyId) {
                const starter = state.queenRearing.starterColonies.find(item => item.id === sourceBatch.starterColonyId);
                if (starter && starter.activeBatchId === sourceBatchId) {
                    Object.assign(starter, { availability: 'PUSTY', activeBatchId: null, completedSeries: (starter.completedSeries || 0) + 1 });
                }
            }
            if (sourceBatch.finisherColonyId) {
                const finisher = state.queenRearing.finisherColonies.find(item => item.id === sourceBatch.finisherColonyId);
                if (finisher && finisher.activeBatchId === sourceBatchId) {
                    Object.assign(finisher, { availability: 'PUSTY', activeBatchId: null });
                }
            }
            Object.assign(sourceBatch, { status: 'ZAKONCZONA', combinedInto: newCombinedInto });
            Object.assign(targetBatch, { graftCount: newGraftCount, acceptedCount: newAcceptedCount, combinedFrom: newCombinedFrom });
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            await syncTrelloBatchListOnTransition(uid, sourceBatch);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const sourceRef = doc(db, 'rearingBatches', sourceBatchId);
            const targetRef = doc(db, 'rearingBatches', targetBatchId);
            const [sourceSnap, targetSnap] = await Promise.all([transaction.get(sourceRef), transaction.get(targetRef)]);
            if (!sourceSnap.exists() || !targetSnap.exists()) throw new Error('Batch not found.');
            const sourceBatch = sourceSnap.data();
            const targetBatch = targetSnap.data();
            if (sourceBatchId === targetBatchId) throw new Error('Cannot combine a series with itself.');
            if (sourceBatch.status !== 'W_STARTERZE') throw new Error('Only a series in starter status can be combined.');
            if (!['W_STARTERZE', 'W_FINISHERZE'].includes(targetBatch.status)) throw new Error('Target series must be in starter or finisher status.');
            const sourceDay = (sourceBatch.graftedAt?.toDate ? sourceBatch.graftedAt.toDate().toISOString().slice(0, 10) : (sourceBatch.graftedAt || '')).slice(0, 10);
            const targetDay = (targetBatch.graftedAt?.toDate ? targetBatch.graftedAt.toDate().toISOString().slice(0, 10) : (targetBatch.graftedAt || '')).slice(0, 10);
            if (!sourceDay || sourceDay !== targetDay) throw new Error('Series must share the same graft date.');
            const starterRef = sourceBatch.starterColonyId ? doc(db, 'starterColonies', sourceBatch.starterColonyId) : null;
            const finisherRef = sourceBatch.finisherColonyId ? doc(db, 'finisherColonies', sourceBatch.finisherColonyId) : null;
            const [starterSnap, finisherSnap] = await Promise.all([
                starterRef ? transaction.get(starterRef) : Promise.resolve(null),
                finisherRef ? transaction.get(finisherRef) : Promise.resolve(null)
            ]);
            if (starterRef && starterSnap && starterSnap.exists() && starterSnap.data().activeBatchId === sourceBatchId) {
                transaction.update(starterRef, { availability: 'PUSTY', activeBatchId: null, completedSeries: (starterSnap.data().completedSeries || 0) + 1 });
            }
            if (finisherRef && finisherSnap && finisherSnap.exists() && finisherSnap.data().activeBatchId === sourceBatchId) {
                transaction.update(finisherRef, { availability: 'PUSTY', activeBatchId: null });
            }
            transaction.update(sourceRef, { status: 'ZAKONCZONA', combinedInto: newCombinedInto });
            transaction.update(targetRef, { graftCount: newGraftCount, acceptedCount: newAcceptedCount, combinedFrom: newCombinedFrom });
        });
        await reloadQueenRearing(uid);
        const updatedSource = queenRearingCache?.rearingBatches?.find(item => item.id === sourceBatchId);
        if (updatedSource) await syncTrelloBatchListOnTransition(uid, updatedSource);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateBatchNotes?.subscribe(async ({ uid, batchId, notes }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === batchId);
            if (!batch) throw new Error('Batch not found.');
            batch.notes = notes;
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await updateDoc(doc(db, 'rearingBatches', batchId), { notes });
        await reloadQueenRearing(uid);
        app.ports.successMessageReceived.send('Batch notes saved.');
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

async function trelloRequest(path, apiKey, token, { method = 'GET', body } = {}) {
    const sep = path.includes('?') ? '&' : '?';
    const url = `https://api.trello.com/1${path}${sep}key=${encodeURIComponent(apiKey)}&token=${encodeURIComponent(token)}`;
    const response = await fetch(url, {
        method,
        headers: body ? { 'Content-Type': 'application/json' } : undefined,
        body: body ? JSON.stringify(body) : undefined
    });
    if (!response.ok) {
        const text = await response.text().catch(() => '');
        throw new Error(`Trello API ${response.status}: ${text || response.statusText}`);
    }
    return response.json();
}

async function ensureTrelloBoardLabels(boardId, apiKey, token, labelSpecs) {
    if (!Array.isArray(labelSpecs) || !labelSpecs.length) return [];
    const existingLabels = await trelloRequest(`/boards/${encodeURIComponent(boardId)}/labels?fields=id,name,color`, apiKey, token);
    const labelIds = [];
    for (const spec of labelSpecs) {
        const targetName = (spec.name || '').trim();
        if (!targetName) continue;
        let found = existingLabels.find(l => (l.name || '').trim().toLowerCase() === targetName.toLowerCase());
        if (!found) {
            found = await trelloRequest(`/boards/${encodeURIComponent(boardId)}/labels`, apiKey, token, {
                method: 'POST',
                body: { name: targetName, color: spec.color || 'purple' }
            });
            existingLabels.push(found);
        }
        if (found?.id && !labelIds.includes(found.id)) {
            labelIds.push(found.id);
        }
    }
    return labelIds;
}

async function syncTrelloCardChecklist(cardId, apiKey, token, checklistName, checklistItems) {
    const existingChecklists = await trelloRequest(`/cards/${encodeURIComponent(cardId)}/checklists`, apiKey, token);
    for (const cl of existingChecklists || []) {
        await trelloRequest(`/checklists/${encodeURIComponent(cl.id)}`, apiKey, token, { method: 'DELETE' });
    }
    if (!Array.isArray(checklistItems) || !checklistItems.length) return;
    const created = await trelloRequest(`/cards/${encodeURIComponent(cardId)}/checklists`, apiKey, token, {
        method: 'POST',
        body: { name: checklistName || 'Harmonogram' }
    });
    for (const item of checklistItems) {
        await trelloRequest(`/checklists/${encodeURIComponent(created.id)}/checkItems`, apiKey, token, {
            method: 'POST',
            body: { name: item.name, checked: Boolean(item.checked) }
        });
    }
}

function resolveTrelloListForStatus(settings, status) {
    if (!settings) return '';
    const fallback = (settings.trelloListId || '').trim();
    const pick = val => ((val || '').trim() || fallback);
    switch (status) {
        case 'W_STARTERZE': return pick(settings.trelloListStarterId);
        case 'W_FINISHERZE': return pick(settings.trelloListFinisherId);
        case 'W_CIEPLARCE': return pick(settings.trelloListIncubatorId);
        case 'ZAKONCZONA': return pick(settings.trelloListCompletedId);
        default: return fallback;
    }
}

async function syncTrelloBatchListOnTransition(uid, batch) {
    if (!batch?.trelloCardId) return;
    try {
        let settings = null;
        if (window.__E2E__) {
            settings = getE2EState().userSettings;
        } else {
            const snap = await getDoc(doc(db, 'users', uid));
            settings = snap.exists() ? snap.data() : null;
        }
        const apiKey = (settings?.trelloApiKey || '').trim();
        const token = (settings?.trelloToken || '').trim();
        if (!apiKey || !token) return;
        const targetListId = resolveTrelloListForStatus(settings, batch.status);
        if (!targetListId || targetListId === batch.trelloListId) return;
        await trelloRequest(`/cards/${encodeURIComponent(batch.trelloCardId)}`, apiKey, token, {
            method: 'PUT',
            body: { idList: targetListId }
        });
        if (window.__E2E__) {
            const state = getE2EState();
            const target = state.queenRearing.rearingBatches.find(item => item.id === batch.id);
            if (target) target.trelloListId = targetListId;
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
        } else {
            await updateDoc(doc(db, 'rearingBatches', batch.id), { trelloListId: targetListId });
            await reloadQueenRearing(uid);
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
}

app.ports.jsFetchTrelloBoards?.subscribe(async ({ apiKey, token }) => {
    try {
        const boards = await trelloRequest('/members/me/boards?fields=id,name,closed', apiKey, token);
        const openBoards = (boards || []).filter(b => !b.closed).map(b => ({ id: b.id, name: b.name }));
        app.ports.trelloBoardsReceived?.send({ boards: openBoards });
    } catch (error) {
        app.ports.trelloBoardsReceived?.send({ error: error.message });
    }
});

app.ports.jsFetchTrelloLists?.subscribe(async ({ apiKey, token, boardId }) => {
    try {
        const lists = await trelloRequest(`/boards/${encodeURIComponent(boardId)}/lists?fields=id,name,closed`, apiKey, token);
        const openLists = (lists || []).filter(l => !l.closed).map(l => ({ id: l.id, name: l.name }));
        app.ports.trelloListsReceived?.send({ lists: openLists });
    } catch (error) {
        app.ports.trelloListsReceived?.send({ error: error.message });
    }
});

app.ports.jsExportBatchToTrello?.subscribe(async ({ uid, apiKey, token, boardId, existingCardId, payload }) => {
    try {
        const idLabels = await ensureTrelloBoardLabels(boardId, apiKey, token, payload.labels);
        const cardBody = {
            idList: payload.targetListId,
            name: payload.name,
            desc: payload.description,
            due: payload.due || null,
            idLabels: idLabels.join(',')
        };
        const card = existingCardId
            ? await trelloRequest(`/cards/${encodeURIComponent(existingCardId)}`, apiKey, token, { method: 'PUT', body: cardBody })
            : await trelloRequest('/cards', apiKey, token, { method: 'POST', body: cardBody });
        await syncTrelloCardChecklist(card.id, apiKey, token, payload.checklistName, payload.checklistItems);
        const cardUrl = card.shortUrl || card.url || '';
        const listId = card.idList || payload.targetListId;
        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === payload.batchId);
            if (batch) {
                batch.trelloCardId = card.id;
                batch.trelloCardUrl = cardUrl;
                batch.trelloListId = listId;
            }
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
        } else {
            await updateDoc(doc(db, 'rearingBatches', payload.batchId), {
                trelloCardId: card.id,
                trelloCardUrl: cardUrl,
                trelloListId: listId
            });
            await reloadQueenRearing(uid);
        }
        app.ports.trelloExportCompleted?.send({
            batchId: payload.batchId,
            cardId: card.id,
            cardUrl,
            listId
        });
    } catch (error) {
        app.ports.trelloExportCompleted?.send({ error: error.message });
    }
});

app.ports.jsDeleteRearingBatch?.subscribe(async ({ uid, batchId }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const batch = state.queenRearing.rearingBatches.find(item => item.id === batchId);
            if (batch?.starterColonyId) {
                const starter = state.queenRearing.starterColonies.find(item => item.id === batch.starterColonyId);
                if (starter?.activeBatchId === batchId) Object.assign(starter, { availability: 'PUSTY', activeBatchId: null });
            }
            if (batch?.finisherColonyId) {
                const finisher = state.queenRearing.finisherColonies.find(item => item.id === batch.finisherColonyId);
                if (finisher?.activeBatchId === batchId) Object.assign(finisher, { availability: 'PUSTY', activeBatchId: null });
            }
            state.queenRearing.rearingBatches = state.queenRearing.rearingBatches.filter(item => item.id !== batchId);
            saveE2EState(state);
            sendQueenRearingState(state.queenRearing);
            return;
        }
        await runTransaction(db, async (transaction) => {
            const batchRef = doc(db, 'rearingBatches', batchId);
            const batchSnap = await transaction.get(batchRef);
            if (!batchSnap.exists()) return;
            const batch = batchSnap.data();
            const assigned = [];
            if (batch.starterColonyId) assigned.push(['starterColonies', batch.starterColonyId]);
            if (batch.finisherColonyId) assigned.push(['finisherColonies', batch.finisherColonyId]);
            const refs = assigned.map(([kind, id]) => doc(db, kind, id));
            const snaps = await Promise.all(refs.map(ref => transaction.get(ref)));
            snaps.forEach((snap, index) => {
                if (snap.exists() && snap.data().activeBatchId === batchId) transaction.update(refs[index], { availability: 'PUSTY', activeBatchId: null });
            });
            transaction.delete(batchRef);
        });
        await reloadQueenRearing(uid);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

function mapUlikDoc(docSnap, apiaryId, baseUrl) {
    const data = docSnap.data();
    return {
        id: docSnap.id,
        apiaryId: apiaryId,
        name: data.name || "",
        hiveType: data.hiveType || "Mini plus",
        hasQueen: !!data.hasQueen,
        queen: data.queen || { breedLine: "", hasOpalit: false, color: "", number: "" },
        state: data.state || "bezmatek",
        expectedHatchDate: data.expectedHatchDate || "",
        expectedMatingDate: data.expectedMatingDate || "",
        queenIntroducedAt: data.queenIntroducedAt || null,
        nfcLink: data.nfcLink || data.nfcTagId || (baseUrl + '#ulik/' + apiaryId + '/' + docSnap.id),
        order: data.order !== undefined ? data.order : 0,
        history: data.history || []
    };
}

function mapHiveDoc(docSnap, apiaryId, baseUrl) {
    const data = docSnap.data();
    return {
        id: docSnap.id,
        apiaryId: apiaryId,
        name: data.name || "",
        hiveType: data.hiveType || "korpusowy",
        frameType: data.frameType || "Wielkopolska",
        broodFrameType: data.broodFrameType || "Wielkopolska",
        broodFrameCount: data.broodFrameCount !== undefined ? data.broodFrameCount : 10,
        maxBroodFrames: data.maxBroodFrames !== undefined ? data.maxBroodFrames : 24,
        hasSuper: data.hasSuper === true || data.hasSuper === 'true',
        superFrameType: data.superFrameType || "Wielkopolska 1/2",
        superCount: data.superCount !== undefined ? data.superCount : 1,
        superFrameCount: data.superFrameCount !== undefined ? data.superFrameCount : 10,
        maxSuperFrames: data.maxSuperFrames !== undefined ? data.maxSuperFrames : 18,
        nfcLink: data.nfcLink || data.nfcTagId || (baseUrl + '#hive/' + apiaryId + '/' + docSnap.id),
        queen: data.queen || { hasOpalit: false, color: "biały", number: "" },
        pollenTrap: data.pollenTrap || "brak",
        order: data.order !== undefined ? data.order : 0,
        korpusy: data.korpusy || [{ id: "1", hasQueen: false, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
        usesWorkFrame: data.usesWorkFrame === true || data.usesWorkFrame === 'true',
        workFrameEnabledAt: data.workFrameEnabledAt || "",
        lastWorkFrameSection: data.lastWorkFrameSection !== undefined ? data.lastWorkFrameSection : 0,
        lastWorkFrameCutDate: data.lastWorkFrameCutDate || "",
        breedingEvaluationEnabled: data.breedingEvaluationEnabled === true || data.breedingEvaluationEnabled === 'true',
        varroaMonitoringEnabled: data.varroaMonitoringEnabled === true || data.varroaMonitoringEnabled === 'true'
    };
}

function summarizeChildren(apiaryType, uliki, hives) {
    const summary = emptySummary();
    if (apiaryType === "trutowisko") {
        summary.ulikCount = uliki.length;
        uliki.forEach(ulik => {
            const state = ulik.state || "bezmatek";
            summary.ulikStateCounts[state] = (summary.ulikStateCounts[state] || 0) + 1;
        });
    } else {
        summary.hiveCount = hives.length;
        hives.forEach(hive => {
            const frameType = hive.frameType || "Wielkopolska";
            summary.frameTypeCounts[frameType] = (summary.frameTypeCounts[frameType] || 0) + 1;
        });
    }
    return summary;
}

async function fetchChildrenForApiary(apiaryId, apiaryType, baseUrl) {
    const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
    trackReads(hivesSnap.size);
    const uliki = [];
    const hives = [];
    hivesSnap.forEach(hDoc => {
        if (apiaryType === "trutowisko") uliki.push(mapUlikDoc(hDoc, apiaryId, baseUrl));
        else hives.push(mapHiveDoc(hDoc, apiaryId, baseUrl));
    });
    // Views fed by this fetch (Todo, Performance, apiary counters) must not
    // regress an in-flight optimistic write or a just-created child when the
    // query snapshot predates its transaction commit — the child-list
    // listener may already be released on those views, so nothing else
    // would correct the stale payload afterwards.
    if (apiaryType === "trutowisko") {
        return { uliki: applyPendingChildWrites(includePendingCreatedChildren("uliki", apiaryId, uliki)), hives };
    }
    return { uliki, hives: applyPendingChildWrites(includePendingCreatedChildren("hives", apiaryId, hives)) };
}

function persistSummary(apiaryId, summary) {
    updateDoc(doc(db, "pasieczyska", apiaryId), {
        hiveCount: summary.hiveCount,
        ulikCount: summary.ulikCount,
        ulikStateCounts: summary.ulikStateCounts,
        frameTypeCounts: summary.frameTypeCounts,
        summaryVersion: 1,
        updatedAt: Timestamp.now()
    }).catch(() => {});
}

function apiarySummaryPayload(apiaryId, data, summary, uliki, hives, baseUrl) {
    return {
        id: apiaryId,
        name: data.name || "",
        apiaryType: data.apiaryType || "towarowe",
        adminId: data.adminId || "",
        nfcLink: data.nfcLink || "",
        order: data.order !== undefined ? data.order : 0,
        hiveCount: summary.hiveCount,
        ulikCount: summary.ulikCount,
        ulikStateCounts: summary.ulikStateCounts,
        frameTypeCounts: summary.frameTypeCounts,
        uliki: uliki || [],
        hives: hives || []
    };
}

async function apiariesFromSnapshot(snapshot) {
    const baseUrl = window.location.href.split('#')[0];
    const apiaries = await Promise.all(snapshot.docs.map(async (docSnap) => {
        const data = docSnap.data();
        const apiaryId = docSnap.id;
        const apiaryType = data.apiaryType || "towarowe";
        let uliki = [];
        let hives = [];
        let summary = summaryFromDocument(data);
        if (legacyLoadTestMode || !hasSummaryCounters(data)) {
            try {
                const children = await fetchChildrenForApiary(apiaryId, apiaryType, baseUrl);
                uliki = children.uliki;
                hives = children.hives;
                summary = summarizeChildren(apiaryType, uliki, hives);
                if (!legacyLoadTestMode) persistSummary(apiaryId, summary);
            } catch (err) {
                console.error("Error loading hives/uliki for apiary", apiaryId, err);
            }
        }
        trackReads(1);
        return apiarySummaryPayload(apiaryId, data, summary, uliki, hives, baseUrl);
    }));
    apiaries.sort((a, b) => a.order - b.order);
    return apiaries;
}

app.ports.jsLoadApiaries.subscribe(async (uid) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const apiaries = (state.apiaries || [])
            .map(a => {
                let uliki = a.uliki || (state.uliki && state.uliki[a.id]) || [];
                let hives = a.hives || (state.hives && state.hives[a.id]) || [];
                return { ...a, uliki: uliki, hives: hives };
            })
            .sort((a, b) => (a.order || 0) - (b.order || 0));
        app.ports.apiariesReceived.send(apiaries);
        return;
    }
    try {
        const q = query(collection(db, "pasieczyska"), where("adminId", "==", uid), orderBy("order"));
        subscribe("apiaries", handler => onSnapshot(q, async (snapshot) => {
            const load = beginListLoad("apiaries");
            const apiaries = await apiariesFromSnapshot(snapshot);
            finishListLoad(load, apiaries.length);
            app.ports.apiariesReceived.send(apiaries);
        }, (error) => {
            console.error("Apiaries listener error", error);
            releaseSubscription("apiaries");
        }));
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

// Full child documents are only needed by analysis views (Todo, Performance),
// never by the apiary list. The port is intentionally opt-in.
app.ports.jsLoadApiariesDetails.subscribe(async () => {
    if (window.__E2E__) return;
    try {
        const uid = currentUid();
        if (!uid) return;
        const apiariesSnap = await getDocs(query(collection(db, "pasieczyska"), where("adminId", "==", uid), orderBy("order")));
        trackReads(apiariesSnap.size);
        const baseUrl = window.location.href.split('#')[0];
        const apiaries = await Promise.all(apiariesSnap.docs.map(async (docSnap) => {
            const data = docSnap.data();
            const apiaryType = data.apiaryType || "towarowe";
            const children = await fetchChildrenForApiary(docSnap.id, apiaryType, baseUrl);
            const summary = hasSummaryCounters(data) ? summaryFromDocument(data) : summarizeChildren(apiaryType, children.uliki, children.hives);
            return apiarySummaryPayload(docSnap.id, data, summary, children.uliki, children.hives, baseUrl);
        }));
        apiaries.sort((a, b) => a.order - b.order);
        app.ports.apiariesReceived.send(apiaries);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});


app.ports.jsSaveApiaryOrders.subscribe(async (apiaries) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const orderMap = new Map(apiaries.map(a => [a.id, a.order]));
        state.apiaries = state.apiaries.map(apiary => ({
            ...apiary,
            order: orderMap.has(apiary.id) ? orderMap.get(apiary.id) : apiary.order
        }));
        saveE2EState(state);
        return;
    }
    try {
        for (let i = 0; i < apiaries.length; i++) {
            const docRef = doc(db, "pasieczyska", apiaries[i].id);
            await updateDoc(docRef, { order: i });
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsCreateApiary.subscribe(async ({ name, apiaryType, uid }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        state.apiaries.push({
            id: 'apiary-' + Math.random().toString(36).substr(2, 9),
            name: name,
            apiaryType: apiaryType || "towarowe",
            adminId: uid,
            order: state.apiaries.length,
            varroaMonitoringMethod: "osyp"
        });
        saveE2EState(state);
        app.ports.apiariesReceived.send(state.apiaries);
        return;
    }
    try {
        const apiariesQuery = query(collection(db, "pasieczyska"), where("adminId", "==", uid), orderBy("order"));
        const beforeSnap = await getDocs(apiariesQuery);
        trackReads(beforeSnap.size);
        const newRef = doc(collection(db, "pasieczyska"));
        await setDoc(newRef, {
            name: name,
            apiaryType: apiaryType || "towarowe",
            adminId: uid,
            order: beforeSnap.size,
            varroaMonitoringMethod: "osyp"
        });
        const afterSnap = await getDocs(apiariesQuery);
        trackReads(afterSnap.size);
        app.ports.apiariesReceived.send(await apiariesFromSnapshot(afterSnap));
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

const childListPages = new Map();
const pendingCreatedChildren = new Map();

function includePendingCreatedChildren(kind, apiaryId, items) {
    const key = `${kind}:${apiaryId}`;
    const pending = pendingCreatedChildren.get(key);
    if (!pending) return items;
    const visibleIds = new Set(items.map(item => item.id));
    for (const id of visibleIds) pending.delete(id);
    const combined = [...items, ...pending.values()];
    combined.sort((a, b) => a.order - b.order);
    if (pending.size === 0) pendingCreatedChildren.delete(key);
    return combined;
}

function removePendingCreatedChild(kind, apiaryId, childId) {
    const key = `${kind}:${apiaryId}`;
    const pending = pendingCreatedChildren.get(key);
    if (!pending) return;
    pending.delete(childId);
    if (pending.size === 0) pendingCreatedChildren.delete(key);
}

function resetChildListPage(kind, apiaryId) {
    childListPages.set(`${kind}:${apiaryId}`, 1);
}

function advanceChildListPage(kind, apiaryId) {
    const key = `${kind}:${apiaryId}`;
    childListPages.set(key, (childListPages.get(key) || 1) + 1);
}

function currentChildListPage(kind, apiaryId) {
    return childListPages.get(`${kind}:${apiaryId}`) || 1;
}

function e2ePageFor(key, items) {
    const pages = childListPages.get(key) || 1;
    const visible = items.slice(0, pages * listPageSize);
    return { visible, hasMore: items.length > visible.length };
}

async function sendChildListHasMore(kind, apiaryId, loadedCount) {
    try {
        const counter = await getCountFromServer(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        trackReads(1);
        const port = kind === "uliki" ? app.ports.ulikiHasMore : app.ports.hivesHasMore;
        port?.send(counter.data().count > loadedCount);
    } catch (error) {
        const port = kind === "uliki" ? app.ports.ulikiHasMore : app.ports.hivesHasMore;
        port?.send(false);
    }
}

function subscribeChildList(kind, apiaryId, forceRefresh = false) {
    const key = `${kind}:${apiaryId}`;
    const baseUrl = window.location.href.split('#')[0];
    const limitValue = legacyLoadTestMode ? "all" : listPageSize * currentChildListPage(kind, apiaryId);
    const signature = `${kind}:${apiaryId}:${limitValue}`;
    // After a create/delete/move the caller forces a refresh: an appended
    // child may fall beyond the current page limit (or a deleted one may only
    // exist in pendingCreatedChildren), so the existing listener's visible
    // result does not change and it never fires — the list would stay stale
    // until a page reload. Rebinding delivers a fresh snapshot that merges
    // pending creations/removals; pendingChildWrites still overlays any
    // in-flight optimistic field writes on top of it.
    if (!forceRefresh && activeSubscriptions.has(key) && activeSubscriptionSignatures.get(key) === signature) return;
    releaseSubscription(key);
    const receive = kind === "uliki" ? app.ports.ulikiReceived : app.ports.hivesReceived;
    const mapper = kind === "uliki" ? mapUlikDoc : mapHiveDoc;
    const limitClause = legacyLoadTestMode ? [] : [limit(limitValue)];
    const q = query(collection(db, "hives"), where("apiaryId", "==", apiaryId), orderBy("order"), ...limitClause);
    subscribe(key, handler => onSnapshot(q, async (snapshot) => {
        const load = beginListLoad(key);
        trackReads(snapshot.size);
        let items = snapshot.docs.map(docSnap => mapper(docSnap, apiaryId, baseUrl));
        items = includePendingCreatedChildren(kind, apiaryId, items);
        items = applyPendingChildWrites(items);
        items.sort((a, b) => a.order - b.order);
        receive.send(items);
        finishListLoad(load, snapshot.size);
        if (!legacyLoadTestMode) await sendChildListHasMore(kind, apiaryId, items.length);
    }));
    activeSubscriptionSignatures.set(key, signature);
}

app.ports.jsLoadUliki.subscribe(async ({ apiaryId, deepLinkId }) => {
    const baseUrl = window.location.href.split('#')[0];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.uliki) state.uliki = {};
        let targetApiaryId = apiaryId;
        if (deepLinkId) {
            let found = (state.uliki[apiaryId] || []).some(u => u.id === deepLinkId);
            if (!found) {
                for (const aId in state.uliki) {
                    if ((state.uliki[aId] || []).some(u => u.id === deepLinkId)) {
                        targetApiaryId = aId;
                        break;
                    }
                }
            }
            if (targetApiaryId !== apiaryId) {
                window.location.hash = '#ulik/' + targetApiaryId + '/' + deepLinkId;
            }
        }
        resetChildListPage("uliki", targetApiaryId);
        const page = e2ePageFor(`uliki:${targetApiaryId}`, state.uliki[targetApiaryId] || []);
        app.ports.ulikiReceived.send(page.visible);
        app.ports.ulikiHasMore?.send(page.hasMore);
        return;
    }
    try {
        let targetApiaryId = apiaryId;
        if (deepLinkId) {
            const hSnap = await getDoc(doc(db, "hives", deepLinkId));
            trackReads(1);
            if (hSnap.exists()) {
                targetApiaryId = hSnap.data().apiaryId || apiaryId;
            }
            if (targetApiaryId !== apiaryId) {
                window.location.hash = '#ulik/' + targetApiaryId + '/' + deepLinkId;
            }
        }
        resetChildListPage("uliki", targetApiaryId);
        subscribeChildList("uliki", targetApiaryId);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadMoreUliki.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        advanceChildListPage("uliki", apiaryId);
        const page = e2ePageFor(`uliki:${apiaryId}`, (state.uliki && state.uliki[apiaryId]) || []);
        app.ports.ulikiReceived.send(page.visible);
        app.ports.ulikiHasMore?.send(page.hasMore);
        return;
    }
    advanceChildListPage("uliki", apiaryId);
    subscribeChildList("uliki", apiaryId);
});


app.ports.jsSaveUlikOrders.subscribe(async ({ apiaryId, uliki }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.uliki) state.uliki = {};
        state.uliki[apiaryId] = uliki;
        saveE2EState(state);
        app.ports.ulikiReceived.send(state.uliki[apiaryId]);
        return;
    }
    uliki.forEach((ulik, i) => beginPendingChildWrite(ulik.id, { order: i }));
    try {
        for (let i = 0; i < uliki.length; i++) {
            const docRef = doc(db, "hives", uliki[i].id);
            await updateDoc(docRef, { order: i });
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
    } finally {
        uliki.forEach((ulik) => endPendingChildWrite(ulik.id));
    }
});

app.ports.jsCreateUlik.subscribe(async ({ apiaryId, name, hiveType }) => {
    const baseUrl = window.location.href.split('#')[0];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.uliki) state.uliki = {};
        if (!state.uliki[apiaryId]) state.uliki[apiaryId] = [];
        const ulikId = 'ulik-' + Math.random().toString(36).substr(2, 9);
        const nfcLink = baseUrl + '#ulik/' + apiaryId + '/' + ulikId;
        state.uliki[apiaryId].push({
            id: ulikId,
            name: name,
            hiveType: hiveType || "Mini plus",
            hasQueen: false,
            queen: { breedLine: "", hasOpalit: false, color: "", number: "" },
            state: "bezmatek",
            expectedHatchDate: "",
            expectedMatingDate: "",
            queenIntroducedAt: null,
            nfcLink: nfcLink,
            order: state.uliki[apiaryId].length,
            history: []
        });
        saveE2EState(state);
        const page = e2ePageFor(`uliki:${apiaryId}`, state.uliki[apiaryId]);
        const key = `uliki:${apiaryId}`;
        const pending = pendingCreatedChildren.get(key) || new Map();
        pending.set(ulikId, state.uliki[apiaryId][state.uliki[apiaryId].length - 1]);
        pendingCreatedChildren.set(key, pending);
        const visible = includePendingCreatedChildren("uliki", apiaryId, page.visible);
        app.ports.ulikiReceived.send(visible);
        app.ports.ulikiHasMore?.send(state.uliki[apiaryId].length > visible.length);
        return;
    }
    try {
        const created = await createApiaryChild(apiaryId, (base) => ({
            apiaryId: base.apiaryId,
            adminId: base.adminId,
            name: name,
            hiveType: hiveType || "Mini plus",
            hasQueen: false,
            queen: { breedLine: "", hasOpalit: false, color: "", number: "" },
            state: "bezmatek",
            expectedHatchDate: "",
            expectedMatingDate: "",
            queenIntroducedAt: null,
            nfcLink: baseUrl + '#ulik/' + apiaryId + '/' + base.id,
            order: base.order,
            history: []
        }));
        const key = `uliki:${apiaryId}`;
        const pending = pendingCreatedChildren.get(key) || new Map();
        pending.set(created.id, mapUlikDoc({ id: created.id, data: () => created.fields }, apiaryId, baseUrl));
        pendingCreatedChildren.set(key, pending);
        subscribeChildList("uliki", apiaryId, true);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateUlik.subscribe(async ({ apiaryId, ulikId, field, value }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.uliki && state.uliki[apiaryId]) {
            state.uliki[apiaryId] = state.uliki[apiaryId].map(u => {
                if (u.id === ulikId) {
                    if (field.startsWith('queen.')) {
                        const qField = field.split('.')[1];
                        return { ...u, queen: { ...u.queen, [qField]: value } };
                    }
                    if (field === 'hasOpalit' || field === 'hasQueen') {
                        const boolVal = value === true || value === "true";
                        return { ...u, [field]: boolVal };
                    }
                    return { ...u, [field]: value };
                }
                return u;
            });
            saveE2EState(state);
        }
        return;
    }
    let val = value;
    if (field === 'hasOpalit' || field === 'hasQueen') {
        val = value === true || value === "true";
    }
    beginPendingChildWrite(ulikId, { [field]: val });
    try {
        await updateApiaryChild(ulikId, { [field]: val });
    } catch (error) {
        app.ports.operationError.send(error.message);
        releaseSubscription(`uliki:${apiaryId}`);
        subscribeChildList("uliki", apiaryId);
    } finally {
        endPendingChildWrite(ulikId);
    }
});

app.ports.jsUpdateUlikFull.subscribe(async ({ apiaryId, ulikId, fields }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.uliki && state.uliki[apiaryId]) {
            state.uliki[apiaryId] = state.uliki[apiaryId].map(u => {
                if (u.id === ulikId) {
                    return { ...u, ...fields };
                }
                return u;
            });
            saveE2EState(state);
            app.ports.ulikiReceived.send(state.uliki[apiaryId]);
        }
        return;
    }
    const { history, ...docFields } = fields;
    beginPendingChildWrite(ulikId, docFields);
    try {
        if (Array.isArray(fields.history)) {
            await persistHistory(ulikId, fields.history);
            if (Object.keys(docFields).length > 0) await updateApiaryChild(ulikId, docFields);
        } else {
            await updateApiaryChild(ulikId, fields);
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
        releaseSubscription(`uliki:${apiaryId}`);
        subscribeChildList("uliki", apiaryId);
    } finally {
        endPendingChildWrite(ulikId);
    }
});

app.ports.jsUpdateUlikName.subscribe(async ({ apiaryId, ulikId, newName }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.uliki && state.uliki[apiaryId]) {
            state.uliki[apiaryId] = state.uliki[apiaryId].map(u => u.id === ulikId ? { ...u, name: newName } : u);
            saveE2EState(state);
            app.ports.ulikiReceived.send(state.uliki[apiaryId]);
        }
        return;
    }
    beginPendingChildWrite(ulikId, { name: newName });
    try {
        const docRef = doc(db, "hives", ulikId);
        await updateDoc(docRef, { name: newName });
    } catch (error) {
        app.ports.operationError.send(error.message);
        releaseSubscription(`uliki:${apiaryId}`);
        subscribeChildList("uliki", apiaryId);
    } finally {
        endPendingChildWrite(ulikId);
    }
});

app.ports.jsDeleteUlik.subscribe(async ({ apiaryId, ulikId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.uliki && state.uliki[apiaryId]) {
            state.uliki[apiaryId] = state.uliki[apiaryId].filter(u => u.id !== ulikId);
            saveE2EState(state);
            removePendingCreatedChild("uliki", apiaryId, ulikId);
            const page = e2ePageFor(`uliki:${apiaryId}`, state.uliki[apiaryId]);
            const visible = includePendingCreatedChildren("uliki", apiaryId, page.visible);
            app.ports.ulikiReceived.send(visible);
            app.ports.ulikiHasMore?.send(state.uliki[apiaryId].length > visible.length);
        }
        return;
    }
    try {
        await deleteApiaryChild(ulikId);
        removePendingCreatedChild("uliki", apiaryId, ulikId);
        // A ulik appended beyond a full query page is held locally until it
        // enters the Firestore result. Rebind so deleting it refreshes that
        // local list entry immediately, without changing the page size.
        subscribeChildList("uliki", apiaryId, true);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsMoveUlik.subscribe(async ({ sourceApiaryId, targetApiaryId, ulikId }) => {
    const baseUrl = window.location.href.split('#')[0];
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.uliki && state.uliki[sourceApiaryId]) {
            const ulikIndex = state.uliki[sourceApiaryId].findIndex(u => u.id === ulikId);
            if (ulikIndex !== -1) {
                const ulik = state.uliki[sourceApiaryId][ulikIndex];
                state.uliki[sourceApiaryId].splice(ulikIndex, 1);
                if (!state.uliki[targetApiaryId]) state.uliki[targetApiaryId] = [];
                const existingNfcLink = ulik.nfcLink || (baseUrl + '#ulik/' + sourceApiaryId + '/' + ulikId);
                state.uliki[targetApiaryId].push({ ...ulik, nfcLink: existingNfcLink, order: state.uliki[targetApiaryId].length });
                saveE2EState(state);
                app.ports.ulikiReceived.send(state.uliki[sourceApiaryId]);
            }
        }
        return;
    }
    try {
        await updateApiaryChild(ulikId, { apiaryId: targetApiaryId });
        subscribeChildList("uliki", sourceApiaryId, true);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateApiary.subscribe(async ({ apiaryId, name, varroaMonitoringMethod }) => {
    const normalizedVarroaMethod = varroaMonitoringMethod === "na100pszczol" ? "na100pszczol" : "osyp";
    if (window.__E2E__) {
        const state = getE2EState();
        state.apiaries = state.apiaries.map(a => a.id === apiaryId ? { ...a, name, varroaMonitoringMethod: normalizedVarroaMethod } : a);
        saveE2EState(state);
        app.ports.apiariesReceived.send(state.apiaries);
        return;
    }
    try {
        const docRef = doc(db, "pasieczyska", apiaryId);
        await updateDoc(docRef, { name: name, varroaMonitoringMethod: normalizedVarroaMethod });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsDeleteApiary.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        state.apiaries = state.apiaries.filter(a => a.id !== apiaryId);
        delete state.hives[apiaryId];
        saveE2EState(state);
        app.ports.apiariesReceived.send(state.apiaries);
        return;
    }
    try {
        await deleteDoc(doc(db, "pasieczyska", apiaryId));
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadHives.subscribe(async ({ apiaryId, deepLinkId }) => {
    const baseUrl = window.location.href.split('#')[0];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.hives) state.hives = {};
        let targetApiaryId = apiaryId;
        if (deepLinkId) {
            let found = (state.hives[apiaryId] || []).some(h => h.id === deepLinkId);
            if (!found) {
                for (const aId in state.hives) {
                    if ((state.hives[aId] || []).some(h => h.id === deepLinkId)) {
                        targetApiaryId = aId;
                        break;
                    }
                }
            }
            if (targetApiaryId !== apiaryId) {
                window.location.hash = '#hive/' + targetApiaryId + '/' + deepLinkId;
            }
        }
        resetChildListPage("hives", targetApiaryId);
        const page = e2ePageFor(`hives:${targetApiaryId}`, state.hives[targetApiaryId] || []);
        app.ports.hivesReceived.send(page.visible);
        app.ports.hivesHasMore?.send(page.hasMore);
        return;
    }
    try {
        let targetApiaryId = apiaryId;
        if (deepLinkId) {
            const hSnap = await getDoc(doc(db, "hives", deepLinkId));
            trackReads(1);
            if (hSnap.exists()) {
                targetApiaryId = hSnap.data().apiaryId || apiaryId;
            }
            if (targetApiaryId !== apiaryId) {
                window.location.hash = '#hive/' + targetApiaryId + '/' + deepLinkId;
            }
        }
        resetChildListPage("hives", targetApiaryId);
        subscribeChildList("hives", targetApiaryId);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadMoreHives.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        advanceChildListPage("hives", apiaryId);
        const page = e2ePageFor(`hives:${apiaryId}`, (state.hives && state.hives[apiaryId]) || []);
        app.ports.hivesReceived.send(page.visible);
        app.ports.hivesHasMore?.send(page.hasMore);
        return;
    }
    advanceChildListPage("hives", apiaryId);
    subscribeChildList("hives", apiaryId);
});

app.ports.jsSaveHiveOrders.subscribe(async ({ apiaryId, hives }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        state.hives[apiaryId] = hives;
        saveE2EState(state);
        app.ports.hivesReceived.send(state.hives[apiaryId]);
        return;
    }
    hives.forEach((hive, i) => beginPendingChildWrite(hive.id, { order: i }));
    try {
        for (let i = 0; i < hives.length; i++) {
            const docRef = doc(db, "hives", hives[i].id);
            await updateDoc(docRef, { order: i });
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
    } finally {
        hives.forEach((hive) => endPendingChildWrite(hive.id));
    }
});

app.ports.jsCreateHive.subscribe(async ({ apiaryId, name, hiveType, frameType, broodFrameType, broodFrameCount, maxBroodFrames, hasSuper, superFrameType, superCount, superFrameCount, maxSuperFrames }) => {
    const baseUrl = window.location.href.split('#')[0];
    const hType = hiveType || "korpusowy";
    const fType = frameType || "Wielkopolska";
    const bType = broodFrameType || "Wielkopolska";
    const maxB = maxBroodFrames !== undefined ? Number(maxBroodFrames) : 24;
    const bCount = broodFrameCount !== undefined ? Math.min(Math.max(1, Number(broodFrameCount)), maxB) : Math.min(10, maxB);
    const hasSup = hasSuper === true || hasSuper === 'true';
    const sType = superFrameType || "Wielkopolska 1/2";
    const sCount = superCount !== undefined ? Math.max(0, Number(superCount)) : 1;
    const maxS = maxSuperFrames !== undefined ? Number(maxSuperFrames) : 18;
    const sFCount = superFrameCount !== undefined ? Math.min(Math.max(1, Number(superFrameCount)), maxS) : Math.min(10, maxS);
    const korpusyVal = hType === "korpusowy" ? [{ id: "1", hasQueen: false, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }] : [];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.hives[apiaryId]) state.hives[apiaryId] = [];
        const hiveId = 'hive-' + Math.random().toString(36).substr(2, 9);
        const nfcLink = baseUrl + '#hive/' + apiaryId + '/' + hiveId;
        state.hives[apiaryId].push({
            id: hiveId,
            apiaryId: apiaryId,
            name: name,
            hiveType: hType,
            frameType: fType,
            broodFrameType: bType,
            broodFrameCount: bCount,
            maxBroodFrames: maxB,
            hasSuper: hasSup,
            superFrameType: sType,
            superCount: sCount,
            superFrameCount: sFCount,
            maxSuperFrames: maxS,
            nfcLink: nfcLink,
            queen: { hasOpalit: false, color: "Biały", number: "" },
            pollenTrap: "brak",
            order: state.hives[apiaryId].length,
            korpusy: korpusyVal,
            usesWorkFrame: false,
            varroaMonitoringEnabled: false,
            workFrameEnabledAt: "",
            lastWorkFrameSection: 0,
            lastWorkFrameCutDate: ""
        });
        saveE2EState(state);
        const page = e2ePageFor(`hives:${apiaryId}`, state.hives[apiaryId]);
        const key = `hives:${apiaryId}`;
        const pending = pendingCreatedChildren.get(key) || new Map();
        pending.set(hiveId, state.hives[apiaryId][state.hives[apiaryId].length - 1]);
        pendingCreatedChildren.set(key, pending);
        const visible = includePendingCreatedChildren("hives", apiaryId, page.visible);
        app.ports.hivesReceived.send(visible);
        app.ports.hivesHasMore?.send(state.hives[apiaryId].length > visible.length);
        return;
    }
    try {
        const created = await createApiaryChild(apiaryId, (base) => ({
            apiaryId: base.apiaryId,
            adminId: base.adminId,
            name: name,
            hiveType: hType,
            frameType: fType,
            broodFrameType: bType,
            broodFrameCount: bCount,
            maxBroodFrames: maxB,
            hasSuper: hasSup,
            superFrameType: sType,
            superCount: sCount,
            superFrameCount: sFCount,
            maxSuperFrames: maxS,
            nfcLink: baseUrl + '#hive/' + apiaryId + '/' + base.id,
            queen: { hasOpalit: false, color: "biały", number: "" },
            pollenTrap: "brak",
            order: base.order,
            korpusy: korpusyVal,
            usesWorkFrame: false,
            varroaMonitoringEnabled: false,
            workFrameEnabledAt: "",
            lastWorkFrameSection: 0,
            lastWorkFrameCutDate: ""
        }));
        const key = `hives:${apiaryId}`;
        const pending = pendingCreatedChildren.get(key) || new Map();
        pending.set(created.id, mapHiveDoc({ id: created.id, data: () => created.fields }, apiaryId, baseUrl));
        pendingCreatedChildren.set(key, pending);
        // The ordered query may not include a newly appended hive when the
        // current page is full. Keep that created hive visible alongside the
        // current result without changing the user's pagination state.
        subscribeChildList("hives", apiaryId, true);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

if (app.ports.jsUpdateHiveFull) {
    app.ports.jsUpdateHiveFull.subscribe(async ({ apiaryId, hiveId, fields }) => {
        if (window.__E2E__) {
            const state = getE2EState();
            if (state.hives && state.hives[apiaryId]) {
                state.hives[apiaryId] = state.hives[apiaryId].map(h => {
                    if (h.id === hiveId) {
                        return { ...h, ...fields };
                    }
                    return h;
                });
                saveE2EState(state);
                app.ports.hivesReceived.send(state.hives[apiaryId]);
            }
            return;
        }
        beginPendingChildWrite(hiveId, fields);
        try {
            await updateApiaryChild(hiveId, fields);
        } catch (error) {
            app.ports.operationError.send(error.message);
            releaseSubscription(`hives:${apiaryId}`);
            subscribeChildList("hives", apiaryId);
        } finally {
            endPendingChildWrite(hiveId);
        }
    });
}

app.ports.jsUpdateNote.subscribe(async ({ apiaryId, hiveId, noteId, text, tags }) => {
    const safeTags = Array.isArray(tags) ? tags : [];
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.notes[hiveId]) {
            state.notes[hiveId] = state.notes[hiveId].map(n => n.id === noteId ? { ...n, text, tags: safeTags } : n);
            saveE2EState(state);
            app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        }
        return;
    }
    try {
        const docRef = doc(db, "hives", hiveId, "notes", noteId);
        await updateDoc(docRef, { text: text, tags: safeTags });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsDeleteNote.subscribe(async ({ apiaryId, hiveId, noteId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.notes[hiveId]) {
            state.notes[hiveId] = state.notes[hiveId].filter(n => n.id !== noteId);
            saveE2EState(state);
            app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        }
        return;
    }
    try {
        const docRef = doc(db, "hives", hiveId, "notes", noteId);
        await deleteDoc(docRef);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateHive.subscribe(async ({ apiaryId, hiveId, field, value }) => {
    let parsedVal = value;
    if (['broodFrameCount', 'maxBroodFrames', 'superCount', 'superFrameCount', 'maxSuperFrames', 'lastWorkFrameSection'].includes(field)) {
        parsedVal = parseInt(value, 10);
        if (isNaN(parsedVal)) parsedVal = value;
    } else if (field === 'hasSuper' || field === 'usesWorkFrame' || field === 'breedingEvaluationEnabled' || field === 'varroaMonitoringEnabled') {
        parsedVal = value === true || value === 'true';
    }
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.hives[apiaryId]) {
            state.hives[apiaryId] = state.hives[apiaryId].map(h => {
                if (h.id === hiveId) {
                    if (field.startsWith('queen.')) {
                        const qField = field.split('.')[1];
                        return { ...h, queen: { ...h.queen, [qField]: value } };
                    }
                    return { ...h, [field]: parsedVal };
                }
                return h;
            });
            saveE2EState(state);
        }
        return;
    }
    beginPendingChildWrite(hiveId, { [field]: parsedVal });
    try {
        await updateApiaryChild(hiveId, { [field]: parsedVal });
    } catch (error) {
        app.ports.operationError.send(error.message);
        releaseSubscription(`hives:${apiaryId}`);
        subscribeChildList("hives", apiaryId);
    } finally {
        endPendingChildWrite(hiveId);
    }
});



let activeSpeechRecognition = null;

app.ports.jsStartSpeechRecognition.subscribe(() => {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!SpeechRecognition) {
        app.ports.operationError.send("Web Speech API nie jest obsługiwane w tej przeglądarce.");
        app.ports.speechRecognitionEnded.send(null);
        return;
    }
    if (activeSpeechRecognition) {
        return;
    }
    const recognition = new SpeechRecognition();
    activeSpeechRecognition = recognition;
    recognition.lang = 'pl-PL';
    recognition.continuous = true;
    recognition.interimResults = true;
    recognition.onresult = (event) => {
        let finalText = "";
        for (let i = event.resultIndex; i < event.results.length; i++) {
            if (event.results[i].isFinal) {
                finalText += event.results[i][0].transcript + " ";
            }
        }
        if (finalText.trim()) {
            app.ports.speechRecognized.send(finalText.trim());
        }
    };
    recognition.onerror = (event) => {
        // "aborted" and "no-speech" happen during normal stop/quiet periods.
        if (event.error === 'aborted' || event.error === 'no-speech') {
            return;
        }
        app.ports.operationError.send("Błąd rozpoznawania mowy: " + event.error);
    };
    recognition.onend = () => {
        activeSpeechRecognition = null;
        app.ports.speechRecognitionEnded.send(null);
    };
    try {
        recognition.start();
    } catch (error) {
        activeSpeechRecognition = null;
        app.ports.operationError.send("Błąd rozpoznawania mowy: " + error.message);
        app.ports.speechRecognitionEnded.send(null);
    }
});

app.ports.jsStopSpeechRecognition.subscribe(() => {
    if (activeSpeechRecognition) {
        try {
            activeSpeechRecognition.stop();
        } catch (error) {
            activeSpeechRecognition = null;
            app.ports.speechRecognitionEnded.send(null);
        }
    } else {
        app.ports.speechRecognitionEnded.send(null);
    }
});

app.ports.jsLoadNotes.subscribe(async ({ apiaryId, hiveId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        resetChildListPage("notes", hiveId);
        const page = e2ePageFor(`notes:${hiveId}`, state.notes[hiveId] || []);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: page.visible });
        app.ports.notesHasMore?.send(page.hasMore);
        return;
    }
    try {
        resetChildListPage("notes", hiveId);
        subscribeNotes(apiaryId, hiveId);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadMoreNotes.subscribe(async ({ apiaryId, hiveId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        advanceChildListPage("notes", hiveId);
        const page = e2ePageFor(`notes:${hiveId}`, state.notes[hiveId] || []);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: page.visible });
        app.ports.notesHasMore?.send(page.hasMore);
        return;
    }
    advanceChildListPage("notes", hiveId);
    subscribeNotes(apiaryId, hiveId);
});

function subscribeNotes(apiaryId, hiveId) {
    const key = `notes:${hiveId}`;
    const limitValue = listPageSize * currentChildListPage("notes", hiveId);
    const signature = `notes:${hiveId}:${limitValue}`;
    if (activeSubscriptions.has(key) && activeSubscriptionSignatures.get(key) === signature) return;
    releaseSubscription(key);
    const limitClause = [limit(limitValue)];
    const q = query(collection(db, "hives", hiveId, "notes"), ...limitClause);
    subscribe(key, handler => onSnapshot(q, async (snapshot) => {
        const load = beginListLoad(key);
        trackReads(snapshot.size);
        const notes = [];
        snapshot.forEach((docSnap) => {
            const data = docSnap.data();
            const ts = data.timestamp;
            let dateObj = null;
            let rawTimestamp = 0;
            if (ts) {
                if (typeof ts.toDate === 'function') {
                    dateObj = ts.toDate();
                    rawTimestamp = dateObj.getTime();
                } else if (ts.seconds) {
                    rawTimestamp = ts.seconds * 1000;
                    dateObj = new Date(rawTimestamp);
                } else {
                    dateObj = new Date(ts);
                    rawTimestamp = dateObj.getTime();
                    if (isNaN(rawTimestamp)) {
                        rawTimestamp = 0;
                    }
                }
            }
            notes.push({
                id: docSnap.id,
                text: data.text || "",
                authorId: data.authorId || "",
                authorEmail: data.authorEmail || "",
                timestamp: dateObj ? dateObj.toLocaleString() : (typeof ts === 'string' ? ts : ""),
                rawTimestamp: rawTimestamp,
                timestampEpoch: rawTimestamp,
                timestampDate: dateObj && !isNaN(dateObj.getTime()) ? [dateObj.getFullYear(), String(dateObj.getMonth() + 1).padStart(2, '0'), String(dateObj.getDate()).padStart(2, '0')].join('-') : "",
                tags: Array.isArray(data.tags) ? data.tags : []
            });
        });
        notes.sort((a, b) => b.rawTimestamp - a.rawTimestamp);
        const cleanedNotes = notes.map(n => ({
            id: n.id,
            text: n.text,
            authorId: n.authorId,
            authorEmail: n.authorEmail,
            timestamp: n.timestamp,
            timestampEpoch: n.timestampEpoch,
            timestampDate: n.timestampDate,
            tags: n.tags
        }));
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: cleanedNotes });
        finishListLoad(load, cleanedNotes.length);
        try {
            const counter = await getCountFromServer(collection(db, "hives", hiveId, "notes"));
            trackReads(1);
            app.ports.notesHasMore?.send(counter.data().count > cleanedNotes.length);
        } catch (error) {
            app.ports.notesHasMore?.send(false);
        }
    }));
    activeSubscriptionSignatures.set(key, signature);
}


app.ports.jsSaveNote.subscribe(async ({ apiaryId, hiveId, text, authorId, authorEmail, tags }) => {
    const safeTags = Array.isArray(tags) ? tags : [];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.notes[hiveId]) state.notes[hiveId] = [];
        const now = new Date();
        state.notes[hiveId].unshift({
            id: 'note-' + Math.random().toString(36).substr(2, 9),
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            timestamp: now.toLocaleString(),
            timestampEpoch: now.getTime(),
            timestampDate: [now.getFullYear(), String(now.getMonth() + 1).padStart(2, '0'), String(now.getDate()).padStart(2, '0')].join('-'),
            tags: safeTags
        });
        saveE2EState(state);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        return;
    }
    try {
        await addDoc(collection(db, "hives", hiveId, "notes"), {
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            apiaryId: apiaryId,
            adminId: authorId,
            timestamp: new Date(),
            tags: safeTags
        });
        trackWrite(1);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsSaveBreedingEvaluation.subscribe(async ({ apiaryId, hiveId, text, authorId, authorEmail, tags }) => {
    const safeTags = Array.isArray(tags) ? tags : [];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.notes[hiveId]) state.notes[hiveId] = [];
        const now = new Date();
        state.notes[hiveId].unshift({
            id: 'note-' + Math.random().toString(36).substr(2, 9),
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            timestamp: now.toLocaleString(),
            timestampEpoch: now.getTime(),
            timestampDate: [now.getFullYear(), String(now.getMonth() + 1).padStart(2, '0'), String(now.getDate()).padStart(2, '0')].join('-'),
            tags: safeTags
        });
        saveE2EState(state);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        app.ports.breedingEvaluationSaved.send({ apiaryId, hiveId });
        return;
    }
    try {
        await addDoc(collection(db, "hives", hiveId, "notes"), {
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            apiaryId: apiaryId,
            adminId: authorId,
            timestamp: new Date(),
            tags: safeTags
        });
        trackWrite(1);
        app.ports.breedingEvaluationSaved.send({ apiaryId, hiveId });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

function mapBreedingExportNote(docSnap) {
    const data = docSnap.data();
    let timestampDate = "";
    if (data.timestamp && typeof data.timestamp.toDate === 'function') {
        const d = data.timestamp.toDate();
        timestampDate = [d.getFullYear(), String(d.getMonth() + 1).padStart(2, '0'), String(d.getDate()).padStart(2, '0')].join('-');
    } else if (typeof data.timestampDate === 'string') {
        timestampDate = data.timestampDate;
    }
    return {
        id: docSnap.id,
        text: data.text || "",
        authorId: data.authorId || "",
        authorEmail: data.authorEmail || "",
        timestamp: data.timestamp ? String(data.timestamp.toDate ? data.timestamp.toDate() : data.timestamp) : "",
        timestampEpoch: data.timestamp && typeof data.timestamp.toDate === 'function' ? data.timestamp.toDate().getTime() : (data.timestampEpoch || 0),
        timestampDate: timestampDate,
        tags: Array.isArray(data.tags) ? data.tags : []
    };
}

app.ports.jsLoadBreedingEvaluationNotes.subscribe(async ({ scope, apiaryId, hiveId, apiaryName, hiveName }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const normalizeNote = (note) => ({
                id: note.id || "",
                text: note.text || "",
                authorId: note.authorId || "",
                authorEmail: note.authorEmail || "",
                timestamp: note.timestamp || "",
                timestampEpoch: note.timestampEpoch || 0,
                timestampDate: note.timestampDate || "",
                tags: Array.isArray(note.tags) ? note.tags : []
            });
            if (scope === "all") {
                const groups = (state.apiaries || [])
                    .filter(apiary => (apiary.apiaryType || "towarowe") !== "trutowisko")
                    .flatMap(apiary => {
                        const hives = apiary.hives || (state.hives && state.hives[apiary.id]) || [];
                        return hives
                            .filter(hive => hive.breedingEvaluationEnabled === true || hive.breedingEvaluationEnabled === 'true')
                            .map(hive => ({
                                apiaryId: apiary.id,
                                apiaryName: apiary.name || "",
                                hiveId: hive.id,
                                hiveName: hive.name || "",
                                notes: ((state.notes && state.notes[hive.id]) || []).map(normalizeNote)
                            }));
                    });
                app.ports.breedingEvaluationNotesReceived.send({ scope, groups });
            } else {
                const notes = ((state.notes && state.notes[hiveId]) || []).map(normalizeNote);
                app.ports.breedingEvaluationNotesReceived.send({
                    scope,
                    groups: [{ apiaryId: apiaryId || "", apiaryName: apiaryName || "", hiveId: hiveId || "", hiveName: hiveName || "", notes }]
                });
            }
            return;
        }
        const user = auth.currentUser;
        if (!user) throw new Error("No authenticated user.");
        if (scope === "all") {
            const apiariesSnap = await getDocs(query(collection(db, "pasieczyska"), where("adminId", "==", user.uid)));
            trackReads(apiariesSnap.size);
            const groups = [];
            for (const apiaryDoc of apiariesSnap.docs) {
                const apiaryData = apiaryDoc.data();
                if ((apiaryData.apiaryType || "towarowe") === "trutowisko") continue;
                const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryDoc.id)));
                trackReads(hivesSnap.size);
                for (const hiveDoc of hivesSnap.docs) {
                    const hiveData = hiveDoc.data();
                    if (!(hiveData.breedingEvaluationEnabled === true || hiveData.breedingEvaluationEnabled === 'true')) continue;
                    const notesSnap = await getDocs(collection(db, "hives", hiveDoc.id, "notes"));
                    trackReads(notesSnap.size);
                    groups.push({
                        apiaryId: apiaryDoc.id,
                        apiaryName: apiaryData.name || "",
                        hiveId: hiveDoc.id,
                        hiveName: hiveData.name || "",
                        notes: notesSnap.docs.map(mapBreedingExportNote)
                    });
                }
            }
            app.ports.breedingEvaluationNotesReceived.send({ scope, groups });
        } else {
            const notesSnap = await getDocs(collection(db, "hives", hiveId, "notes"));
            trackReads(notesSnap.size);
            app.ports.breedingEvaluationNotesReceived.send({
                scope,
                groups: [{ apiaryId: apiaryId || "", apiaryName: apiaryName || "", hiveId: hiveId || "", hiveName: hiveName || "", notes: notesSnap.docs.map(mapBreedingExportNote) }]
            });
        }
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsFocusElement.subscribe((testId) => {
    const focus = () => {
        const element = document.querySelector('[data-testid="' + String(testId).replace(/"/g, '') + '"]');
        if (element) element.focus();
    };
    if (window.requestAnimationFrame) window.requestAnimationFrame(focus);
    else focus();
});

app.ports.jsSaveVarroaMeasurement.subscribe(async ({ apiaryId, hiveId, text, authorId, authorEmail, tags }) => {
    const safeTags = Array.isArray(tags) ? tags : [];
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.notes[hiveId]) state.notes[hiveId] = [];
        const now = new Date();
        state.notes[hiveId].unshift({
            id: 'note-' + Math.random().toString(36).substr(2, 9),
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            timestamp: now.toLocaleString(),
            timestampEpoch: now.getTime(),
            timestampDate: [now.getFullYear(), String(now.getMonth() + 1).padStart(2, '0'), String(now.getDate()).padStart(2, '0')].join('-'),
            tags: safeTags,
            varroaMeasurement: true
        });
        saveE2EState(state);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        app.ports.varroaMeasurementSaved?.send({ apiaryId, hiveId });
        return;
    }
    try {
        await addDoc(collection(db, "hives", hiveId, "notes"), {
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            apiaryId: apiaryId,
            adminId: authorId,
            timestamp: new Date(),
            tags: safeTags,
            varroaMeasurement: true
        });
        trackWrite(1);
        app.ports.varroaMeasurementSaved?.send({ apiaryId, hiveId });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadVarroaMeasurements.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const hives = state.hives && state.hives[apiaryId] ? state.hives[apiaryId] : [];
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of hives) {
            const hiveNotes = state.notes && state.notes[hive.id] ? state.notes[hive.id] : [];
            const measurementNotes = hiveNotes.filter(n => n.varroaMeasurement === true);
            const measurements = [];
            for (const note of measurementNotes) {
                // Try to parse the varroa measurement note
                const parsed = parseVarroaNoteText(note.text);
                if (parsed) {
                    // In E2E, we don't have the apiary method context here, so we accept all
                    measurements.push({ date: parsed.date, result: parsed.result });
                } else {
                    ignoredCount++;
                }
            }
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, measurements: measurements });
        }
        app.ports.varroaMeasurementsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
        return;
    }
    try {
        const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        const monitoredHives = [];
        hivesSnap.forEach((docSnap) => {
            const data = docSnap.data();
            monitoredHives.push({ id: docSnap.id, name: data.name || "" });
        });
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of monitoredHives) {
            const notesSnap = await getDocs(query(collection(db, "hives", hive.id, "notes"), where("varroaMeasurement", "==", true)));
            const measurements = [];
            notesSnap.forEach((noteSnap) => {
                const data = noteSnap.data();
                const parsed = parseVarroaNoteText(data.text || "");
                if (parsed) {
                    measurements.push({ date: parsed.date, result: parsed.result });
                } else {
                    ignoredCount++;
                }
            });
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, measurements: measurements });
        }
        app.ports.varroaMeasurementsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});


function parseVarroaNoteText(text) {
    // Minimal parser for [BeeLog warroza v1] notes
    // Returns { date, result } or null
    const lines = text.split('\n');
    if (!lines.some(l => l.trim() === '[BeeLog warroza v1]')) return null;
    let method = null;
    let date = null;
    let result = null;
    for (const line of lines) {
        const m = line.match(/^\[METODA\]\s+(.+)$/);
        if (m) method = m[1].trim();
        const d = line.match(/^\[DATA\]\s+(.+)$/);
        if (d) date = d[1].trim();
        const dw = line.match(/^\[DATA-WYJECIA\]\s+(.+)$/);
        if (dw) date = dw[1].trim();
        const r = line.match(/^\[WYNIK\]\s+(.+)$/);
        if (r) {
            const val = r[1].trim().replace(',', '.');
            result = parseFloat(val);
        }
    }
    if (method && date && result !== null && !isNaN(result)) {
        return { date: date, result: result };
    }
    return null;
}


app.ports.jsCutWorkFrameSection.subscribe(async ({ apiaryId, hiveId, text, authorId, authorEmail, tags, section, cutDate }) => {
    const safeTags = Array.isArray(tags) ? tags : [];
    const now = new Date();
    const timestampDate = [now.getFullYear(), String(now.getMonth() + 1).padStart(2, '0'), String(now.getDate()).padStart(2, '0')].join('-');
    if (window.__E2E__) {
        const state = getE2EState();
        if (!state.notes[hiveId]) state.notes[hiveId] = [];
        state.notes[hiveId].unshift({
            id: 'note-' + Math.random().toString(36).substr(2, 9),
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            timestamp: now.toLocaleString(),
            timestampEpoch: now.getTime(),
            timestampDate: timestampDate,
            tags: safeTags
        });
        if (state.hives && state.hives[apiaryId]) {
            state.hives[apiaryId] = state.hives[apiaryId].map(h => h.id === hiveId ? { ...h, lastWorkFrameSection: section, lastWorkFrameCutDate: cutDate } : h);
            saveE2EState(state);
            app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
            app.ports.hivesReceived.send(state.hives[apiaryId]);
        } else {
            saveE2EState(state);
            app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        }
        app.ports.workFrameCutSaved?.send({ apiaryId, hiveId, section, cutDate });
        return;
    }
    beginPendingChildWrite(hiveId, { lastWorkFrameSection: section, lastWorkFrameCutDate: cutDate });
    try {
        await addDoc(collection(db, "hives", hiveId, "notes"), {
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            apiaryId: apiaryId,
            adminId: authorId,
            timestamp: new Date(),
            tags: safeTags
        });
        await updateDoc(doc(db, "hives", hiveId), {
            lastWorkFrameSection: section,
            lastWorkFrameCutDate: cutDate
        });
        trackWrite(2);
        app.ports.workFrameCutSaved?.send({ apiaryId, hiveId, section, cutDate });
    } catch (error) {
        app.ports.operationError.send(error.message);
    } finally {
        endPendingChildWrite(hiveId);
    }
});

app.ports.jsUpdateHiveName.subscribe(async ({ apiaryId, hiveId, newName }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.hives[apiaryId]) {
            state.hives[apiaryId] = state.hives[apiaryId].map(h => h.id === hiveId ? { ...h, name: newName } : h);
            saveE2EState(state);
            app.ports.hivesReceived.send(state.hives[apiaryId]);
        }
        return;
    }
    beginPendingChildWrite(hiveId, { name: newName });
    try {
        const docRef = doc(db, "hives", hiveId);
        await updateDoc(docRef, { name: newName });
    } catch (error) {
        app.ports.operationError.send(error.message);
        releaseSubscription(`hives:${apiaryId}`);
        subscribeChildList("hives", apiaryId);
    } finally {
        endPendingChildWrite(hiveId);
    }
});

app.ports.jsDeleteHive.subscribe(async ({ apiaryId, hiveId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        if (state.hives[apiaryId]) {
            state.hives[apiaryId] = state.hives[apiaryId].filter(h => h.id !== hiveId);
            delete state.notes[hiveId];
            saveE2EState(state);
            removePendingCreatedChild("hives", apiaryId, hiveId);
            const page = e2ePageFor(`hives:${apiaryId}`, state.hives[apiaryId]);
            const visible = includePendingCreatedChildren("hives", apiaryId, page.visible);
            app.ports.hivesReceived.send(visible);
            app.ports.hivesHasMore?.send(state.hives[apiaryId].length > visible.length);
        }
        return;
    }
    try {
        await deleteApiaryChild(hiveId);
        removePendingCreatedChild("hives", apiaryId, hiveId);
        // A hive appended beyond a full query page is held locally until it
        // enters the Firestore result. Rebind so deleting it refreshes that
        // local list entry immediately, without changing the page size.
        subscribeChildList("hives", apiaryId, true);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsCopyText.subscribe(async (text) => {
    try {
        if (navigator.clipboard && navigator.clipboard.writeText) {
            await navigator.clipboard.writeText(text);
        } else {
            const textArea = document.createElement("textarea");
            textArea.value = text;
            textArea.style.position = "fixed";
            document.body.appendChild(textArea);
            textArea.focus();
            textArea.select();
            document.execCommand('copy');
            document.body.removeChild(textArea);
        }
        if (app.ports.successMessageReceived) {
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? "Copied to clipboard." : "Skopiowano do schowka.");
        } else {
            alert((savedLanguage === 'en' ? "Copied to clipboard: " : "Skopiowano do schowka: ") + text);
        }
    } catch (e) {
        prompt(savedLanguage === 'en' ? "Copy this value:" : "Skopiuj tę wartość:", text);
    }
});
