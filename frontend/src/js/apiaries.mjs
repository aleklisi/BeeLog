import { auth, db, app as firebaseApp, collection, doc, setDoc, updateDoc, deleteDoc, writeBatch, query, where, orderBy, getDocs, onSnapshot, Timestamp } from '../../../src/firebase.js';
import { summaryFromDocument, hasSummaryCounters, emptySummary } from '../firestore/apiaryCounters.mjs';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { applyPendingChildWrites, beginListLoad, currentUid, finishListLoad, includePendingCreatedChildren, legacyLoadTestMode, releaseSubscription, subscribe, trackReads, trackWrite } from './subscriptions.mjs';
import { mapUlikDoc } from './ulikMapper.mjs';
export { mapUlikDoc };

let app;

let latestOwned = [];
const e2eIdentity = { uid: '' };

function publishApiaries() {
    app.ports.apiariesReceived.send(latestOwned);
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

export function mapHiveDoc(docSnap, apiaryId, baseUrl) {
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
        pollenTrapSince: data.pollenTrapSince || "",
        lastPollenCollectionDate: data.lastPollenCollectionDate || "",
        order: data.order !== undefined ? data.order : 0,
        korpusy: data.korpusy || [{ id: "1", hasQueen: false, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
        usesWorkFrame: data.usesWorkFrame === true || data.usesWorkFrame === 'true',
        workFrameEnabledAt: data.workFrameEnabledAt || "",
        lastWorkFrameSection: data.lastWorkFrameSection !== undefined ? data.lastWorkFrameSection : 0,
        lastWorkFrameCutDate: data.lastWorkFrameCutDate || "",
        breedingEvaluationEnabled: data.breedingEvaluationEnabled === true || data.breedingEvaluationEnabled === 'true',
        varroaMonitoringEnabled: data.varroaMonitoringEnabled === true || data.varroaMonitoringEnabled === 'true',
        isActive: data.isActive !== false
    };
}

export function summarizeChildren(apiaryType, uliki, hives) {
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

export async function fetchChildrenForApiary(apiaryId, apiaryType, baseUrl) {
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
        hives: hives || [],
        varroaMonitoringMethod: data.varroaMonitoringMethod === "na100pszczol" ? "na100pszczol" : "osyp",
        pollenBottomTrapIntervalDays: data.pollenBottomTrapIntervalDays !== undefined ? data.pollenBottomTrapIntervalDays : 2,
        pollenTopTrapIntervalDays: data.pollenTopTrapIntervalDays !== undefined ? data.pollenTopTrapIntervalDays : 7,
        pollenTrappingEnabled: data.pollenTrappingEnabled === true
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

function e2eFindApiary(state, apiaryId) {
    return (state.apiaries || []).find(apiary => apiary.id === apiaryId);
}

function sendE2EApiaries(state) {
    latestOwned = (state.apiaries || [])
        .filter(a => a.adminId === e2eIdentity.uid)
        .map(a => ({ ...a, uliki: a.uliki || state.uliki?.[a.id] || [], hives: a.hives || state.hives?.[a.id] || [] }))
        .sort((a, b) => (a.order || 0) - (b.order || 0));
    publishApiaries();
}

export function register(ctx) {
    app = ctx.app;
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

app.ports.jsLoadApiaries.subscribe(async (uid) => {
    e2eIdentity.uid = uid;
    if (window.__E2E__) {
        window.__E2E_CURRENT_USER__ = { uid };
        sendE2EApiaries(getE2EState());
        return;
    }
    try {
        latestOwned = [];

        const ownedQ = query(collection(db, "pasieczyska"), where("adminId", "==", uid), orderBy("order"));
        subscribe("apiaries", handler => onSnapshot(ownedQ, async (snapshot) => {
            const load = beginListLoad("apiaries");
            latestOwned = await apiariesFromSnapshot(snapshot);
            finishListLoad(load, latestOwned.length);
            publishApiaries();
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
    let stage = "start";
    try {
        stage = "auth";
        const user = auth.currentUser;
        const uid = currentUid() || user?.uid || "";
        if (!uid) return;
        const baseUrl = window.location.href.split('#')[0];
        stage = "query owned apiaries";
        const ownedSnap = await getDocs(query(collection(db, "pasieczyska"), where("adminId", "==", uid), orderBy("order")));
        trackReads(ownedSnap.size);
        const owned = await Promise.all(ownedSnap.docs.map(async (docSnap) => {
            const data = docSnap.data();
            const apiaryType = data.apiaryType || "towarowe";
            let children;
            try {
                children = await fetchChildrenForApiary(docSnap.id, apiaryType, baseUrl);
            } catch (error) {
                error.apiaryLoadStage = `load owned apiary children (${docSnap.id})`;
                throw error;
            }
            const summary = hasSummaryCounters(data) ? summaryFromDocument(data) : summarizeChildren(apiaryType, children.uliki, children.hives);
            return apiarySummaryPayload(docSnap.id, data, summary, children.uliki, children.hives, baseUrl);
        }));
        owned.sort((a, b) => a.order - b.order);


        latestOwned = owned;
        publishApiaries();
    } catch (error) {
        console.error("Failed to load apiary details", {
            stage: error.apiaryLoadStage || stage,
            code: error.code || "unknown",
            message: error.message,
            firebaseProjectId: firebaseApp.options.projectId,
            error
        });
        app.ports.operationError.send(error.message);
    }
});


app.ports.jsSaveApiaryOrders.subscribe(async (apiaries) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const orderMap = new Map(apiaries.map(a => [a.id, a.order]));
        state.apiaries = state.apiaries.map(apiary => ({
            ...apiary,
            order: orderMap.has(apiary.id) && apiary.adminId === e2eIdentity.uid ? orderMap.get(apiary.id) : apiary.order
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
            varroaMonitoringMethod: "osyp",
            pollenBottomTrapIntervalDays: 2,
            pollenTopTrapIntervalDays: 7,
            pollenTrappingEnabled: false
        });
        saveE2EState(state);
        sendE2EApiaries(state);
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
            varroaMonitoringMethod: "osyp",
            pollenBottomTrapIntervalDays: 2,
            pollenTopTrapIntervalDays: 7,
            pollenTrappingEnabled: false
        });
        const afterSnap = await getDocs(apiariesQuery);
        trackReads(afterSnap.size);
        latestOwned = await apiariesFromSnapshot(afterSnap);
        publishApiaries();
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsUpdateApiary.subscribe(async ({ apiaryId, name, varroaMonitoringMethod, pollenBottomTrapIntervalDays, pollenTopTrapIntervalDays, pollenTrappingEnabled }) => {
    const normalizedVarroaMethod = varroaMonitoringMethod === "na100pszczol" ? "na100pszczol" : "osyp";
    const bottomInput = Number(pollenBottomTrapIntervalDays);
    const topInput = Number(pollenTopTrapIntervalDays);
    const normalizedBottom = Number.isFinite(bottomInput) && bottomInput >= 1 ? Math.floor(bottomInput) : 2;
    const normalizedTop = Number.isFinite(topInput) && topInput >= 1 ? Math.floor(topInput) : 7;
    const payload = {
        name: name,
        varroaMonitoringMethod: normalizedVarroaMethod,
        pollenBottomTrapIntervalDays: normalizedBottom,
        pollenTopTrapIntervalDays: normalizedTop,
        pollenTrappingEnabled: pollenTrappingEnabled === true
    };
    if (window.__E2E__) {
        const state = getE2EState();
        state.apiaries = state.apiaries.map(a => a.id === apiaryId ? { ...a, ...payload } : a);
        saveE2EState(state);
        sendE2EApiaries(state);
        return;
    }
    try {
        const docRef = doc(db, "pasieczyska", apiaryId);
        await updateDoc(docRef, payload);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsApplyApiaryPollenTrap.subscribe(async ({ apiaryId, trap, date }) => {
    const normalizedTrap = trap === "powałkowy" || trap === "dennicowy" ? trap : "brak";
    const enabled = normalizedTrap !== "brak";

    if (window.__E2E__) {
        const state = getE2EState();
        state.apiaries = state.apiaries.map(a =>
            a.id === apiaryId ? { ...a, pollenTrappingEnabled: enabled } : a
        );
        const hives = state.hives[apiaryId] || [];
        state.hives[apiaryId] = hives.map(h => {
            if (normalizedTrap === "brak") {
                return { ...h, pollenTrap: "brak", pollenTrapSince: "", lastPollenCollectionDate: "" };
            }
            if (h.pollenTrap === normalizedTrap) {
                return h;
            }
            return { ...h, pollenTrap: normalizedTrap, pollenTrapSince: date, lastPollenCollectionDate: "" };
        });
        saveE2EState(state);
        sendE2EApiaries(state);
        app.ports.hivesReceived.send(state.hives[apiaryId]);
        return;
    }
    try {
        const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        trackReads(hivesSnap.size);

        const apiaryRef = doc(db, "pasieczyska", apiaryId);
        let batch = writeBatch(db);
        let batchOps = 0;
        const flushBatch = async () => {
            if (batchOps > 0) {
                await batch.commit();
                trackWrite(batchOps);
                batch = writeBatch(db);
                batchOps = 0;
            }
        };

        const docs = hivesSnap.docs;
        for (let i = 0; i < docs.length; i++) {
            const docSnap = docs[i];
            const data = docSnap.data();
            const currentTrap = data.pollenTrap || "brak";
            if (normalizedTrap === "brak") {
                batch.update(doc(db, "hives", docSnap.id), {
                    pollenTrap: "brak",
                    pollenTrapSince: "",
                    lastPollenCollectionDate: ""
                });
            } else if (currentTrap !== normalizedTrap) {
                batch.update(doc(db, "hives", docSnap.id), {
                    pollenTrap: normalizedTrap,
                    pollenTrapSince: date,
                    lastPollenCollectionDate: ""
                });
            }
            batchOps++;
            if (batchOps >= 500) {
                await flushBatch();
            }
        }
        await flushBatch();

        await updateDoc(apiaryRef, { pollenTrappingEnabled: enabled });
        trackWrite(1);
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsDeleteApiary.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const target = e2eFindApiary(state, apiaryId);
        if (target && e2eIdentity.uid && target.adminId !== e2eIdentity.uid) {
            app.ports.operationError.send('permission-denied');
            return;
        }
        state.apiaries = state.apiaries.filter(a => a.id !== apiaryId);
        if (state.hives) delete state.hives[apiaryId];
        saveE2EState(state);
        sendE2EApiaries(state);
        return;
    }
    try {
        await deleteDoc(doc(db, "pasieczyska", apiaryId));
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});
}
