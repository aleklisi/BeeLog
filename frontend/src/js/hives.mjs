import { db, collection, doc, getDoc, addDoc, updateDoc, query } from '../../../src/firebaseFirestore.js';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { advanceChildListPage, beginPendingChildWrite, e2ePageFor, endPendingChildWrite, includePendingCreatedChildren, pendingCreatedChildren, releaseSubscription, removePendingCreatedChild, resetChildListPage, subscribeChildList, trackReads, trackWrite } from './subscriptions.mjs';
import { createApiaryChild, deleteApiaryChild, updateApiaryChild } from './counters.mjs';
import { mapHiveDoc } from './hiveMapper.mjs';

let app;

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

export function register(ctx) {
    app = ctx.app;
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
        subscribeChildList("hives", targetApiaryId, true);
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

app.ports.jsCreateHive.subscribe(async ({ apiaryId, name, hiveType, frameType, broodFrameType, broodFrameCount, maxBroodFrames, hasSuper, superFrameType, superCount, superFrameCount, maxSuperFrames, breedLine }) => {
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
    const breedLineValue = breedLine || "";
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
            queen: { hasOpalit: false, color: "Biały", number: "", breedLine: breedLineValue },
            pollenTrap: "brak",
            order: state.hives[apiaryId].length,
            korpusy: korpusyVal,
            usesWorkFrame: false,
            varroaMonitoringEnabled: false,
            workFrameEnabledAt: "",
            lastWorkFrameSection: 0,
            lastWorkFrameCutDate: "",
            isActive: true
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
            queen: { hasOpalit: false, color: "biały", number: "", breedLine: breedLineValue },
            pollenTrap: "brak",
            order: base.order,
            korpusy: korpusyVal,
            usesWorkFrame: false,
            varroaMonitoringEnabled: false,
            workFrameEnabledAt: "",
            lastWorkFrameSection: 0,
            lastWorkFrameCutDate: "",
            isActive: true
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

app.ports.jsUpdateHive.subscribe(async ({ apiaryId, hiveId, field, value }) => {
    let parsedVal = value;
    if (['broodFrameCount', 'maxBroodFrames', 'superCount', 'superFrameCount', 'maxSuperFrames', 'lastWorkFrameSection'].includes(field)) {
        parsedVal = parseInt(value, 10);
        if (isNaN(parsedVal)) parsedVal = value;
    } else if (field === 'hasSuper' || field === 'usesWorkFrame' || field === 'breedingEvaluationEnabled' || field === 'varroaMonitoringEnabled' || field === 'isActive') {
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
            tags: safeTags,
            workFrameCut: true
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
            tags: safeTags,
            workFrameCut: true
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
}
