// Seedy E2E (__E2E_STATE__) zgodne z dekoderami Elma: apiary/hive/ulik/note/userSettings/queenRearingState.
// Pola ponad domyślne podawaj w overrides; zagnieżdżone obiekty (queen) podmieniaj w całości.
function apiary(overrides = {}) {
  return {
    id: 'ap-1',
    name: 'Pasieka',
    apiaryType: 'towarowe',
    adminId: 'e2e-user',
    order: 0,
    pollenBottomTrapIntervalDays: 2,
    pollenTopTrapIntervalDays: 7,
    pollenTrappingEnabled: false,
    hives: [],
    uliki: [],
    ...overrides
  };
}

function hive(overrides = {}) {
  return {
    id: 'hive-1',
    apiaryId: 'ap-1',
    name: 'Ul 1',
    hiveType: 'korpusowy',
    frameType: 'Wielkopolska',
    broodFrameType: 'Wielkopolska',
    broodFrameCount: 10,
    maxBroodFrames: 24,
    hasSuper: false,
    superFrameType: '',
    superCount: 0,
    superFrameCount: 0,
    maxSuperFrames: 18,
    nfcLink: '',
    queen: { hasOpalit: false, color: 'biały', number: '' },
    pollenTrap: 'brak',
    order: 0,
    korpusy: [],
    usesWorkFrame: false,
    workFrameEnabledAt: '',
    lastWorkFrameSection: 0,
    lastWorkFrameCutDate: '',
    ...overrides
  };
}

function ulik(overrides = {}) {
  return {
    id: 'ulik-1',
    apiaryId: 'ap-1',
    name: 'Ulik 1',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'z_matecznikiem',
    expectedHatchDate: '2099-01-01',
    expectedMatingDate: '2099-01-13',
    queenIntroducedAt: null,
    nfcLink: '',
    order: 0,
    history: [],
    chambers: [{ id: 'c-1', label: 'Komora A', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }],
    chambersCount: 1,
    ...overrides
  };
}

function note(overrides = {}) {
  return {
    id: 'note-1',
    text: 'Notatka',
    authorId: 'e2e-user',
    authorEmail: 'e2e@beelog.test',
    timestamp: '1.01.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: '2026-01-01',
    tags: [],
    ...overrides
  };
}

function userSettings(overrides = {}) {
  return {
    frameTypes: ['Wielkopolska'],
    ulikTypes: [{ name: 'Mini plus', chambers: 1 }],
    breedLines: [],
    darkMode: false,
    language: 'pl',
    hatchingToMatingDays: 12,
    maxUlikHistoryLimit: 40,
    enableTrutowiska: true,
    enablePasieczyskaTowarowe: true,
    enableQueenRearing: false,
    ...overrides
  };
}

function queenRearingState(overrides = {}) {
  return {
    breederQueens: [],
    starterColonies: [],
    finisherColonies: [],
    breedingFrames: [],
    rearingBatches: [],
    sequences: {},
    ...overrides
  };
}

module.exports = { apiary, hive, ulik, note, userSettings, queenRearingState };
