import { auth } from '../../../src/firebaseAuth.js';
import { db, collection, doc, getDoc, addDoc, updateDoc, deleteDoc, query, where, limit, getDocs, getCountFromServer, onSnapshot } from '../../../src/firebaseFirestore.js';
import { savedLanguage } from './auth.mjs';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { activeSubscriptionSignatures, activeSubscriptions, advanceChildListPage, beginListLoad, currentChildListPage, e2ePageFor, finishListLoad, listPageSize, releaseSubscription, resetChildListPage, subscribe, trackReads, trackWrite } from './subscriptions.mjs';

let app;

let activeSpeechRecognition = null;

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
        tags: Array.isArray(data.tags) ? data.tags : [],
        stripsRemoved: data.stripsRemoved === true,
        stripsRemovedDate: typeof data.stripsRemovedDate === 'string' ? data.stripsRemovedDate : ""
    };
}

function parsePollenNoteText(text) {
    const lines = String(text || '').split('\n');
    if (!lines.some(l => l.trim() === '[BeeLog pylek v1]')) return null;
    let date = null;
    let grams = null;
    for (const line of lines) {
        const trimmed = line.trim();
        if (trimmed.startsWith('[DATA]')) {
            const match = trimmed.slice('[DATA]'.length).match(/(\d{4}-\d{2}-\d{2})/);
            if (match) date = match[1];
        }
        if (trimmed.startsWith('[ILOSC]')) {
            const match = trimmed.slice('[ILOSC]'.length).replace(',', '.').match(/(-?\d+(?:\.\d+)?)/);
            if (match) grams = parseFloat(match[1]);
        }
    }
    if (date && grams !== null && !isNaN(grams)) {
        return { date: date, grams: grams };
    }
    return null;
}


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
        return { date: date, result: result, method: method === 'na100pszczol' ? 'na100pszczol' : 'osyp' };
    }
    return null;
}


export function register(ctx) {
    app = ctx.app;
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
                tags: Array.isArray(data.tags) ? data.tags : [],
                stripsRemoved: data.stripsRemoved === true,
                stripsRemovedDate: typeof data.stripsRemovedDate === 'string' ? data.stripsRemovedDate : ""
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
            tags: n.tags,
            stripsRemoved: n.stripsRemoved,
            stripsRemovedDate: n.stripsRemovedDate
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

app.ports.jsSaveGroupNote?.subscribe(async ({ attemptId, apiaryId, hiveId, text, authorId, authorEmail, tags, pollenCollection, varroaTreatment }) => {
    const report = (ok, error = '') => app.ports.groupActionResult?.send({ attemptId, hiveId, ok, error });
    if (window.__E2E__) {
        const state = getE2EState();
        if (Array.isArray(state.failGroupNoteHiveIds) && state.failGroupNoteHiveIds.includes(hiveId)) {
            state.failGroupNoteHiveIds = state.failGroupNoteHiveIds.filter(id => id !== hiveId);
            saveE2EState(state);
            report(false, 'Simulated note write failure');
            return;
        }
        if (!state.notes[hiveId]) state.notes[hiveId] = [];
        const now = new Date();
        state.notes[hiveId].unshift({
            id: 'note-' + Math.random().toString(36).substr(2, 9), text, authorId, authorEmail,
            timestamp: now.toLocaleString(), timestampEpoch: now.getTime(),
            timestampDate: [now.getFullYear(), String(now.getMonth() + 1).padStart(2, '0'), String(now.getDate()).padStart(2, '0')].join('-'),
            tags: Array.isArray(tags) ? tags : [], pollenCollection: pollenCollection === true, varroaTreatment: varroaTreatment === true
        });
        saveE2EState(state);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        report(true);
        return;
    }
    try {
        await addDoc(collection(db, 'hives', hiveId, 'notes'), {
            text, authorId, authorEmail, apiaryId, adminId: authorId,
            timestamp: new Date(), tags: Array.isArray(tags) ? tags : [],
            ...(pollenCollection === true ? { pollenCollection: true } : {}),
            ...(varroaTreatment === true ? { varroaTreatment: true } : {})
        });
        trackWrite(1);
        report(true);
    } catch (error) {
        report(false, error?.message || 'Note write failed');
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
            tags: safeTags,
            breedingEvaluation: true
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
            tags: safeTags,
            breedingEvaluation: true
        });
        trackWrite(1);
        app.ports.breedingEvaluationSaved.send({ apiaryId, hiveId });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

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
                    measurements.push({ date: parsed.date, result: parsed.result, method: parsed.method || 'osyp' });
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
                    measurements.push({ date: parsed.date, result: parsed.result, method: parsed.method || 'osyp' });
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

app.ports.jsSavePollenCollection.subscribe(async ({ apiaryId, hiveId, date, grams, text, authorId, authorEmail, tags }) => {
    const safeTags = Array.isArray(tags) ? tags : ["pylek"];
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
            pollenCollection: true
        });
        if (state.hives && state.hives[apiaryId]) {
            state.hives[apiaryId] = state.hives[apiaryId].map(h => {
                if (h.id !== hiveId) return h;
                const existing = h.lastPollenCollectionDate || "";
                const next = (!existing || String(date) >= existing) ? String(date) : existing;
                return { ...h, lastPollenCollectionDate: next };
            });
        }
        saveE2EState(state);
        app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
        app.ports.pollenCollectionSaved?.send({ apiaryId, hiveId, date: String(date) });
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
            pollenCollection: true
        });
        trackWrite(1);
        try {
            const hiveRef = doc(db, "hives", hiveId);
            const hiveSnap = await getDoc(hiveRef);
            trackReads(1);
            const existing = (hiveSnap.exists() && hiveSnap.data().lastPollenCollectionDate) || "";
            if (!existing || String(date) >= existing) {
                await updateDoc(hiveRef, { lastPollenCollectionDate: String(date) });
                trackWrite(1);
            }
        } catch (innerError) {
            console.error("Error updating last pollen collection date", innerError);
        }
        app.ports.pollenCollectionSaved?.send({ apiaryId, hiveId, date: String(date) });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsLoadPollenCollections.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const hives = state.hives && state.hives[apiaryId] ? state.hives[apiaryId] : [];
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of hives) {
            const hiveNotes = state.notes && state.notes[hive.id] ? state.notes[hive.id] : [];
            const pollenNotes = hiveNotes.filter(n => n.pollenCollection === true || (typeof n.text === 'string' && n.text.includes('[BeeLog pylek v1]')));
            const entries = [];
            for (const note of pollenNotes) {
                const parsed = parsePollenNoteText(note.text);
                if (parsed) {
                    entries.push({ date: parsed.date, grams: parsed.grams });
                } else {
                    ignoredCount++;
                }
            }
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, entries: entries });
        }
        app.ports.pollenCollectionsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
        return;
    }
    try {
        const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        trackReads(hivesSnap.size);
        const apiaryHives = [];
        hivesSnap.forEach((docSnap) => {
            const data = docSnap.data();
            apiaryHives.push({ id: docSnap.id, name: data.name || "" });
        });
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of apiaryHives) {
            const notesSnap = await getDocs(query(collection(db, "hives", hive.id, "notes"), where("pollenCollection", "==", true)));
            trackReads(notesSnap.size);
            const entries = [];
            notesSnap.forEach((noteSnap) => {
                const data = noteSnap.data();
                const parsed = parsePollenNoteText(data.text || "");
                if (parsed) {
                    entries.push({ date: parsed.date, grams: parsed.grams });
                } else {
                    ignoredCount++;
                }
            });
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, entries: entries });
        }
        app.ports.pollenCollectionsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

function parseHarvestNoteText(text) {
    // Minimal parser for [BeeLog akcja ula] notes with [AKCJA] Miodobranie
    // Returns { date, frames } or null
    const lines = String(text || '').split('\n');
    if (!lines.some(l => l.trim() === '[BeeLog akcja ula]')) return null;
    if (!lines.some(l => l.trim() === '[AKCJA] Miodobranie' || l.trim() === '[AKCJA] Honey harvest')) return null;
    let date = null;
    let frames = null;
    for (const line of lines) {
        const trimmed = line.trim();
        const d = trimmed.match(/^\[DATA\]\s+(.+)$/);
        if (d) {
            const match = d[1].match(/(\d{4}-\d{2}-\d{2})/);
            if (match) date = match[1];
        }
        const f = trimmed.match(/^\[RAMEK\]\s+(.+)$/);
        if (f) {
            const match = f[1].trim().match(/(\d+)/);
            if (match) frames = parseInt(match[1], 10);
        }
    }
    if (date && frames !== null && !isNaN(frames)) {
        return { date: date, frames: frames };
    }
    return null;
}


const loadedVarroaTreatmentsApiaries = new Set();


app.ports.jsLoadHarvestCollections.subscribe(async ({ apiaryId }) => {
    if (window.__E2E__) {
        const state = getE2EState();
        const hives = state.hives && state.hives[apiaryId] ? state.hives[apiaryId] : [];
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of hives) {
            const hiveNotes = state.notes && state.notes[hive.id] ? state.notes[hive.id] : [];
            const harvestNotes = hiveNotes.filter(n => typeof n.text === 'string' && n.text.includes('[BeeLog akcja ula]') && (n.text.includes('[AKCJA] Miodobranie') || n.text.includes('[AKCJA] Honey harvest')));
            const entries = [];
            for (const note of harvestNotes) {
                const parsed = parseHarvestNoteText(note.text);
                if (parsed) {
                    entries.push({ date: parsed.date, frames: parsed.frames });
                } else {
                    ignoredCount++;
                }
            }
            // Aggregate multiple entries per day
            const byDate = {};
            for (const entry of entries) {
                if (byDate[entry.date]) {
                    byDate[entry.date] += entry.frames;
                } else {
                    byDate[entry.date] = entry.frames;
                }
            }
            const aggregatedEntries = Object.keys(byDate).map(date => ({ date, frames: byDate[date] }));
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, entries: aggregatedEntries });
        }
        app.ports.harvestCollectionsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
        return;
    }
    try {
        const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
        trackReads(hivesSnap.size);
        const apiaryHives = [];
        hivesSnap.forEach((docSnap) => {
            const data = docSnap.data();
            apiaryHives.push({ id: docSnap.id, name: data.name || "" });
        });
        const resultHives = [];
        let ignoredCount = 0;
        for (const hive of apiaryHives) {
            const notesSnap = await getDocs(collection(db, "hives", hive.id, "notes"));
            trackReads(notesSnap.size);
            const entries = [];
            notesSnap.forEach((noteSnap) => {
                const data = noteSnap.data();
                const parsed = parseHarvestNoteText(data.text || "");
                if (parsed) {
                    entries.push({ date: parsed.date, frames: parsed.frames });
                } else {
                    ignoredCount++;
                }
            });
            // Aggregate multiple entries per day
            const byDate = {};
            for (const entry of entries) {
                if (byDate[entry.date]) {
                    byDate[entry.date] += entry.frames;
                } else {
                    byDate[entry.date] = entry.frames;
                }
            }
            const aggregatedEntries = Object.keys(byDate).map(date => ({ date, frames: byDate[date] }));
            resultHives.push({ hiveId: hive.id, hiveName: hive.name, entries: aggregatedEntries });
        }
        app.ports.harvestCollectionsReceived.send({ apiaryId, hives: resultHives, ignoredCount: ignoredCount });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

if (app.ports?.jsLoadVarroaTreatments) {
    app.ports.jsLoadVarroaTreatments.subscribe(async ({ apiaryId }) => {
        if (loadedVarroaTreatmentsApiaries.has(apiaryId)) return;
        loadedVarroaTreatmentsApiaries.add(apiaryId);
        const normalizeNote = (note) => ({
            id: note.id || "",
            text: note.text || "",
            authorId: note.authorId || "",
            authorEmail: note.authorEmail || "",
            timestamp: note.timestamp || "",
            timestampEpoch: note.timestampEpoch || 0,
            timestampDate: note.timestampDate || "",
            tags: Array.isArray(note.tags) ? note.tags : [],
            stripsRemoved: note.stripsRemoved === true,
            stripsRemovedDate: typeof note.stripsRemovedDate === 'string' ? note.stripsRemovedDate : ""
        });
        if (window.__E2E__) {
            const state = getE2EState();
            const apiary = (state.apiaries || []).find(a => a.id === apiaryId);
            const hives = (state.hives && state.hives[apiaryId]) || (apiary && apiary.hives) || [];
            const resultHives = hives.map(hive => ({
                hiveId: hive.id,
                notes: ((state.notes && state.notes[hive.id]) || [])
                    .filter(n => n.varroaTreatment === true || (typeof n.text === 'string' && n.text.includes('[BeeLog leczenie v1]')))
                    .map(normalizeNote)
            }));
            app.ports.varroaTreatmentsReceived.send({ apiaryId, hives: resultHives });
            return;
        }
        try {
            const hivesSnap = await getDocs(query(collection(db, "hives"), where("apiaryId", "==", apiaryId)));
            trackReads(hivesSnap.size);
            const resultHives = [];
            for (const hiveSnap of hivesSnap.docs) {
                const notesSnap = await getDocs(query(collection(db, "hives", hiveSnap.id, "notes"), where("varroaTreatment", "==", true)));
                trackReads(notesSnap.size);
                resultHives.push({
                    hiveId: hiveSnap.id,
                    notes: notesSnap.docs.map(mapBreedingExportNote)
                });
            }
            app.ports.varroaTreatmentsReceived.send({ apiaryId, hives: resultHives });
        } catch (error) {
            loadedVarroaTreatmentsApiaries.delete(apiaryId);
            app.ports.operationError.send(error.message);
        }
    });
}

const specialNotesFieldByKind = {
    "work-frame": "workFrameCut",
    "varroa": "varroaMeasurement",
    "varroa-treatment": "varroaTreatment",
    "evaluation": "breedingEvaluation",
    "pollen": "pollenCollection"
};

if (app.ports?.jsSaveVarroaTreatment) {
    app.ports.jsSaveVarroaTreatment.subscribe(async ({ apiaryId, hiveId, text, authorId, authorEmail, tags }) => {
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
                varroaTreatment: true,
                stripsRemoved: false,
                stripsRemovedDate: ""
            });
            saveE2EState(state);
            app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
            app.ports.varroaTreatmentSaved?.send({ apiaryId, hiveId });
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
                varroaTreatment: true,
                stripsRemoved: false,
                stripsRemovedDate: ""
            });
            trackWrite(1);
            app.ports.varroaTreatmentSaved?.send({ apiaryId, hiveId });
        } catch (error) {
            app.ports.operationError.send(error.message);
        }
    });
}

if (app.ports?.jsMarkStripsRemoved) {
    app.ports.jsMarkStripsRemoved.subscribe(async ({ apiaryId, hiveId, noteId, text, stripsRemovedDate }) => {
        if (window.__E2E__) {
            const state = getE2EState();
            if (state.notes[hiveId]) {
                state.notes[hiveId] = state.notes[hiveId].map(n =>
                    n.id === noteId
                        ? { ...n, text: text, stripsRemoved: true, stripsRemovedDate: stripsRemovedDate }
                        : n
                );
                saveE2EState(state);
                app.ports.notesReceived.send({ apiaryId, hiveId, notes: state.notes[hiveId] });
            }
            app.ports.stripsRemovedSaved?.send({ apiaryId, hiveId, noteId, text, stripsRemovedDate });
            return;
        }
        try {
            const docRef = doc(db, "hives", hiveId, "notes", noteId);
            await updateDoc(docRef, {
                text: text,
                stripsRemoved: true,
                stripsRemovedDate: stripsRemovedDate
            });
            trackWrite(1);
            app.ports.stripsRemovedSaved?.send({ apiaryId, hiveId, noteId, text, stripsRemovedDate });
        } catch (error) {
            app.ports.operationError.send(error.message);
        }
    });
}

if (app.ports?.jsLoadHiveSpecialNotes) {
    app.ports.jsLoadHiveSpecialNotes.subscribe(async ({ apiaryId, hiveId, kind }) => {
        const field = specialNotesFieldByKind[kind] || "";
        const normalizeNote = (note) => ({
            id: note.id || "",
            text: note.text || "",
            authorId: note.authorId || "",
            authorEmail: note.authorEmail || "",
            timestamp: note.timestamp || "",
            timestampEpoch: note.timestampEpoch || 0,
            timestampDate: note.timestampDate || "",
            tags: Array.isArray(note.tags) ? note.tags : [],
            stripsRemoved: note.stripsRemoved === true,
            stripsRemovedDate: typeof note.stripsRemovedDate === 'string' ? note.stripsRemovedDate : ""
        });
        if (window.__E2E__) {
            const state = getE2EState();
            const notes = (((state.notes && state.notes[hiveId]) || []).filter(n => field !== "" && n[field] === true))
                .map(normalizeNote)
                .sort((a, b) => b.timestampEpoch - a.timestampEpoch);
            app.ports.hiveSpecialNotesReceived?.send({ hiveId, kind, notes, error: null });
            return;
        }
        try {
            if (!field) throw new Error("Unknown special notes kind.");
            const notesSnap = await getDocs(query(collection(db, "hives", hiveId, "notes"), where(field, "==", true)));
            trackReads(notesSnap.size);
            const notes = notesSnap.docs.map(mapBreedingExportNote)
                .sort((a, b) => b.timestampEpoch - a.timestampEpoch);
            app.ports.hiveSpecialNotesReceived?.send({ hiveId, kind, notes, error: null });
        } catch (error) {
            app.ports.hiveSpecialNotesReceived?.send({ hiveId, kind, notes: [], error: error.message });
        }
    });
}
}
