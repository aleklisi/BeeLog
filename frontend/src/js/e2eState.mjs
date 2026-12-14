let app;


export function getE2EState() {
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

export function saveE2EState(state) {
    if (window.__E2E__) {
        localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    }
}
