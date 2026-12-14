import { db, collection, doc, getDoc, setDoc, updateDoc, deleteDoc, query, where, getDocs, onSnapshot, runTransaction, Timestamp, increment } from '../../../src/firebase.js';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { resolveTrelloListForStatus, trelloRequest } from './trello.mjs';

let app;

export function sendQueenRearingState(data) {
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

export async function reloadQueenRearing(uid) {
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

export function resetQueenRearingState() {
    queenRearingUnsubscribers.forEach(unsubscribe => unsubscribe());
    queenRearingUnsubscribers = [];
    queenRearingUid = null;
    queenRearingLoad = null;
    queenRearingCache = null;
}

export function register(ctx) {
    app = ctx.app;
if (app.ports.todayReceived) {
    app.ports.todayReceived.send(todayStr);
}
if (app.ports.currentEpochReceived) {
    app.ports.currentEpochReceived.send(Date.now());
    window.setInterval(() => app.ports.currentEpochReceived.send(Date.now()), 60000);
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
}
