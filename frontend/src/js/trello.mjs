import { db, doc, updateDoc } from '../../../src/firebaseFirestore.js';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { reloadQueenRearing, sendQueenRearingState } from './queenRearing.mjs';

let app;

export async function trelloRequest(path, apiKey, token, { method = 'GET', body } = {}) {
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

export function resolveTrelloListForStatus(settings, status) {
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

export function register(ctx) {
    app = ctx.app;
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
}
