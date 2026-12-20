let app;


function normalizeUlik(ulik) {
    if (!ulik || typeof ulik !== 'object') return ulik;
    if (!Array.isArray(ulik.chambers)) {
        ulik.chambers = [{
            id: `${ulik.id}-c1`,
            label: 'Komora A',
            state: ulik.state || 'bezmatek',
            queen: ulik.queen || { breedLine: '', hasOpalit: false, color: '', number: '' },
            expectedHatchDate: ulik.expectedHatchDate || '',
            expectedMatingDate: ulik.expectedMatingDate || '',
            history: []
        }];
        ulik.chambersCount = 1;
    } else if (typeof ulik.chambersCount !== 'number') {
        ulik.chambersCount = ulik.chambers.length;
    }
    if (Array.isArray(ulik.ulikTypes)) {
        ulik.ulikTypes = ulik.ulikTypes.map((t) => (typeof t === 'string' ? { name: t, chambers: 1 } : t));
    }
    return ulik;
}

function normalizeState(state) {
    if (!state || typeof state !== 'object') return state;
    if (Array.isArray(state.apiaries)) {
        state.apiaries.forEach((apiary) => {
            if (Array.isArray(apiary.uliki)) apiary.uliki = apiary.uliki.map(normalizeUlik);
        });
    }
    if (state.uliki && typeof state.uliki === 'object') {
        Object.values(state.uliki).forEach((uliki) => {
            if (Array.isArray(uliki)) uliki.forEach(normalizeUlik);
        });
    }
    if (state.userSettings && Array.isArray(state.userSettings.ulikTypes)) {
        state.userSettings.ulikTypes = state.userSettings.ulikTypes.map((t) => (typeof t === 'string' ? { name: t, chambers: 1 } : t));
    }
    return state;
}

export function getE2EState() {
    let state = { apiaries: [], hives: {}, notes: {}, queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} } };
    if (window.__E2E__) {
        const saved = localStorage.getItem('__E2E_STATE__');
        if (saved) {
            try {
                state = JSON.parse(saved);
                state.queenRearing = { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {}, ...(state.queenRearing || {}) };
                normalizeState(state);
            } catch (e) {}
        }
    }
    return state;
}

export function saveE2EState(state) {
    if (window.__E2E__) {
        localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    }
}
