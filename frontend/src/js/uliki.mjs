import { db, doc, getDoc, updateDoc, query } from '../../../src/firebaseFirestore.js';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { advanceChildListPage, beginPendingChildWrite, e2ePageFor, endPendingChildWrite, includePendingCreatedChildren, pendingCreatedChildren, releaseSubscription, removePendingCreatedChild, resetChildListPage, subscribeChildList, trackReads } from './subscriptions.mjs';
import { createApiaryChild, deleteApiaryChild, persistHistory, updateApiaryChild } from './counters.mjs';
import { mapUlikDoc } from './ulikMapper.mjs';

let app;

export function register(ctx) {
    app = ctx.app;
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
        subscribeChildList("uliki", targetApiaryId, true);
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

app.ports.jsCreateUlik.subscribe(async ({ apiaryId, name, hiveType, chambers, chambersCount }) => {
    const baseUrl = window.location.href.split('#')[0];
    const chambersList = Array.isArray(chambers) ? chambers : [];
    const chambersCountValue = typeof chambersCount === 'number' ? chambersCount : chambersList.length;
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
            history: [],
            chambers: chambersList,
            chambersCount: chambersCountValue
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
            history: [],
            chambers: chambersList,
            chambersCount: chambersCountValue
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
}
