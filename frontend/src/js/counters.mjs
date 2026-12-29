import { auth, signInWithEmailAndPassword } from '../../../src/firebaseAuth.js';
import { db, collection, doc, getDoc, setDoc, updateDoc, query, where, limit, getDocs, runTransaction, Timestamp, increment } from '../../../src/firebaseFirestore.js';
import { deltaForChange, deltaForMove, deltaToIncrements } from '../firestore/apiaryCounters.mjs';
import { currentUid, loadTestMetrics, releaseAllSubscriptions, trackReads, trackWrite } from './subscriptions.mjs';
import { fetchChildrenForApiary, summarizeChildren } from './apiaries.mjs';

let app;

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

export async function createApiaryChild(apiaryId, buildFields) {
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

export async function deleteApiaryChild(childId) {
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

export async function updateApiaryChild(childId, fields) {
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

export async function persistHistory(hiveId, history) {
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


