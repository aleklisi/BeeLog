import { auth } from '../../../src/firebaseAuth.js';
import { savedLanguage } from './auth.mjs';
import { mapHiveDoc } from './hiveMapper.mjs';
import { mapUlikDoc } from './ulikMapper.mjs';

let firestorePromise = null;
function loadFirestore() {
    if (!firestorePromise) firestorePromise = import('../../../src/firebaseFirestore.js');
    return firestorePromise;
}

let app;

// ---------------------------------------------------------------------------
// List pagination, listener lifecycle and opt-in measurement helpers
// ---------------------------------------------------------------------------

const configuredPageSize = Number(localStorage.getItem('beelog_listPageSize'));
export const listPageSize = Number.isFinite(configuredPageSize) && configuredPageSize >= 50 && configuredPageSize <= 100
    ? Math.floor(configuredPageSize)
    : 50;

// The load-test harness sets this flag (through addInitScript) before the app
// boots. It only enables read/write accounting and a debug sign-in hook.
const loadTestMode = localStorage.getItem('beelog_loadTest') === 'true';
// Baseline comparison keeps the historical "load every child document up
// front" behaviour, so the same harness can measure before/after numbers.
export const legacyLoadTestMode = loadTestMode && localStorage.getItem('beelog_loadTestLegacy') === 'true';

export const loadTestMetrics = {
    reads: 0,
    writes: 0,
    listLoads: []
};
window.__beelogLoadTestMetrics = loadTestMetrics;

export function trackReads(count) {
    if (loadTestMode && Number.isFinite(count)) loadTestMetrics.reads += count;
}

export function trackWrite(count = 1) {
    if (loadTestMode) loadTestMetrics.writes += count;
}

export function beginListLoad(key) {
    if (!loadTestMode) return null;
    const entry = { key, startedAt: performance.now(), reads: loadTestMetrics.reads, finishedAt: null };
    loadTestMetrics.listLoads.push(entry);
    return entry;
}

export function finishListLoad(entry, itemCount) {
    if (!entry) return;
    entry.finishedAt = performance.now();
    entry.durationMs = Math.round((entry.finishedAt - entry.startedAt) * 100) / 100;
    entry.reads = loadTestMetrics.reads - entry.reads;
    entry.items = itemCount;
}

// Map of queryKey -> unsubscribe. Keeping one entry per logical query avoids
// duplicate listeners, and view changes release everything that is not needed.
export const activeSubscriptions = new Map();
// Map of queryKey -> query signature (kind/apiary/limit). Re-subscribing an
// unchanged query delivers an initial snapshot from the local cache, which
// can predate an in-flight write and revert the optimistic model update in
// Elm, so unchanged queries keep their existing listener instead.
export const activeSubscriptionSignatures = new Map();
let activeViewKeys = [];

const pendingSubscriptionTokens = new Map();

export function releaseSubscription(key) {
    pendingSubscriptionTokens.delete(key);
    const unsubscribe = activeSubscriptions.get(key);
    if (unsubscribe) {
        activeSubscriptions.delete(key);
        try { unsubscribe(); } catch (e) {}
    }
    activeSubscriptionSignatures.delete(key);
}

export function releaseAllSubscriptions() {
    Array.from(pendingSubscriptionTokens.keys()).forEach((key) => pendingSubscriptionTokens.delete(key));
    Array.from(activeSubscriptions.keys()).forEach(releaseSubscription);
}

function setActiveViewKeys(keys) {
    activeViewKeys = Array.isArray(keys) ? keys : [];
    Array.from(pendingSubscriptionTokens.keys()).forEach((key) => {
        if (!activeViewKeys.includes(key)) pendingSubscriptionTokens.delete(key);
    });
    Array.from(activeSubscriptions.keys()).forEach((key) => {
        if (!activeViewKeys.includes(key)) releaseSubscription(key);
    });
}

export function subscribe(key, start, handler) {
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

export function beginPendingChildWrite(childId, fields) {
    if (!childId || !fields) return;
    const existing = pendingChildWrites.get(childId) || {};
    pendingChildWrites.set(childId, { ...existing, ...fields });
}

export function endPendingChildWrite(childId) {
    pendingChildWrites.delete(childId);
}

export function applyPendingChildWrites(items) {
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

export function currentUid() {
    return auth.currentUser ? auth.currentUser.uid : "";
}

const childListPages = new Map();
export const pendingCreatedChildren = new Map();

export function includePendingCreatedChildren(kind, apiaryId, items) {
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

export function removePendingCreatedChild(kind, apiaryId, childId) {
    const key = `${kind}:${apiaryId}`;
    const pending = pendingCreatedChildren.get(key);
    if (!pending) return;
    pending.delete(childId);
    if (pending.size === 0) pendingCreatedChildren.delete(key);
}

export function resetChildListPage(kind, apiaryId) {
    childListPages.set(`${kind}:${apiaryId}`, 1);
}

export function advanceChildListPage(kind, apiaryId) {
    const key = `${kind}:${apiaryId}`;
    childListPages.set(key, (childListPages.get(key) || 1) + 1);
}

export function currentChildListPage(kind, apiaryId) {
    return childListPages.get(`${kind}:${apiaryId}`) || 1;
}

export function e2ePageFor(key, items) {
    const pages = childListPages.get(key) || 1;
    const visible = items.slice(0, pages * listPageSize);
    return { visible, hasMore: items.length > visible.length };
}

async function sendChildListHasMore(kind, apiaryId, loadedCount) {
    if (typeof navigator !== 'undefined' && navigator.onLine === false) {
        return;
    }
    try {
        const { db, collection, query, where, getCountFromServer } = await loadFirestore();
        const counter = await getCountFromServer(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        trackReads(1);
        const port = kind === "uliki" ? app.ports.ulikiHasMore : app.ports.hivesHasMore;
        port?.send(counter.data().count > loadedCount);
    } catch (error) {
        const port = kind === "uliki" ? app.ports.ulikiHasMore : app.ports.hivesHasMore;
        port?.send(false);
    }
}

export function subscribeChildList(kind, apiaryId, forceRefresh = false) {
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
    if (!forceRefresh && (activeSubscriptions.has(key) || pendingSubscriptionTokens.has(key)) && activeSubscriptionSignatures.get(key) === signature) return;
    releaseSubscription(key);
    const token = Symbol(key);
    pendingSubscriptionTokens.set(key, token);
    activeSubscriptionSignatures.set(key, signature);
    const receive = kind === "uliki" ? app.ports.ulikiReceived : app.ports.hivesReceived;
    const mapper = kind === "uliki" ? mapUlikDoc : mapHiveDoc;
    loadFirestore().then(({ db, collection, query, where, orderBy, limit, onSnapshot }) => {
        if (pendingSubscriptionTokens.get(key) !== token) return;
        pendingSubscriptionTokens.delete(key);
        const limitClause = legacyLoadTestMode ? [] : [limit(limitValue)];
        const q = query(collection(db, "hives"), where("apiaryId", "==", apiaryId), orderBy("order"), ...limitClause);
        subscribe(key, () => onSnapshot(q, { includeMetadataChanges: true }, async (snapshot) => {
            const load = beginListLoad(key);
            trackReads(snapshot.size);
            if (typeof snapshot.metadata?.hasPendingWrites === 'boolean') {
                app.ports.pendingWritesChanged?.send(snapshot.metadata.hasPendingWrites);
            }
            let items = snapshot.docs.map(docSnap => mapper(docSnap, apiaryId, baseUrl));
            items = includePendingCreatedChildren(kind, apiaryId, items);
            items = applyPendingChildWrites(items);
            items.sort((a, b) => a.order - b.order);
            receive.send(items);
            finishListLoad(load, snapshot.size);
            if (!legacyLoadTestMode && !snapshot.metadata?.fromCache) {
                await sendChildListHasMore(kind, apiaryId, items.length);
            }
        }, (error) => {
            if (typeof navigator !== 'undefined' && navigator.onLine === false) return;
            app.ports.operationError?.send(error.message);
        }));
    }).catch((error) => {
        if (pendingSubscriptionTokens.get(key) === token) {
            pendingSubscriptionTokens.delete(key);
            activeSubscriptionSignatures.delete(key);
        }
        if (typeof navigator !== 'undefined' && navigator.onLine === false) return;
        app.ports.operationError?.send(error.message);
    });
}

export function register(ctx) {
    app = ctx.app;
    app.ports.jsSetActiveView?.subscribe((keys) => setActiveViewKeys(keys));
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

app.ports.jsFocusElement.subscribe((testId) => {
    const focus = () => {
        const element = document.querySelector('[data-testid="' + String(testId).replace(/"/g, '') + '"]');
        if (element) element.focus();
    };
    if (window.requestAnimationFrame) window.requestAnimationFrame(focus);
    else focus();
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
}
