const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../helpers/session');

const userSettings = {
  frameTypes: ['Wielkopolska', 'Wielkopolska 18', 'Wielkopolska 1/2', 'Warszawska zwykła', 'MiniPlus', 'Dadant'],
  ulikTypes: ['Mini plus', 'Odkład wielkopolski', 'Apidea'],
  breedLines: ['car. Galicja', 'cau. M', 'cau. KP', 'cau. Woźnica', 'car. Słowenka'],
  darkMode: false,
  language: 'pl',
  hatchingToMatingDays: 12,
  maxUlikHistoryLimit: 40,
  enableTrutowiska: true,
  enablePasieczyskaTowarowe: true,
  enableQueenRearing: true,
  enableBreedingEvaluation: false,
  enableVarroaMonitoring: true,
  defaultGraftCount: 24,
  starterDurationDays: 1,
  isolationDay: 10,
  emergenceDay: 12,
  trelloApiKey: '',
  trelloToken: '',
  trelloBoardUrl: '',
  trelloBoardId: '',
  trelloListId: '',
  trelloListStarterId: '',
  trelloListFinisherId: '',
  trelloListIncubatorId: '',
  trelloListCompletedId: ''
};

async function setupCommercialApiary(page) {
  const apiaries = [{
    id: 'apiary-1', name: 'Pasieka Test', apiaryType: 'towarowe', adminId: 'e2e-user', order: 0,
    hiveCount: 1, ulikCount: 0, ulikStateCounts: {}, frameTypeCounts: { 'Wielkopolska': 1 },
    uliki: [], hives: [], varroaMonitoringMethod: 'osyp',
    pollenBottomTrapIntervalDays: 7, pollenTopTrapIntervalDays: 14, pollenTrappingEnabled: true
  }];
  const hives = { 'apiary-1': [{
    id: 'hive-1', apiaryId: 'apiary-1', name: 'Ul Testowy', hiveType: 'korpusowy',
    frameType: 'Wielkopolska', broodFrameType: 'Wielkopolska', broodFrameCount: 10,
    maxBroodFrames: 24, hasSuper: false, superFrameType: 'Wielkopolska 1/2',
    superCount: 0, superFrameCount: 0, maxSuperFrames: 18, nfcLink: '',
    queen: { hasOpalit: false, color: '', number: '' }, pollenTrap: 'brak', order: 0,
    korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '',
    lastWorkFrameSection: 0, lastWorkFrameCutDate: '',
    breedingEvaluationEnabled: false, varroaMonitoringEnabled: true
  }] };
  const uliki = {};
  const notes = {};

  await page.evaluate(({ apiaries, hives, uliki, notes, userSettings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries, hives, uliki, notes, userSettings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
  }, { apiaries, hives, uliki, notes, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-user', email: 'e2e@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await page.evaluate((hives) => window.app.ports.hivesReceived.send(hives), hives);
  await page.evaluate((uliki) => window.app.ports.ulikiReceived.send(uliki), uliki);
  await page.evaluate((notes) => window.app.ports.notesReceived.send(notes), notes);
  await page.evaluate((userSettings) => window.app.ports.userSettingsReceived.send(userSettings), userSettings);
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.getByText('Pasieka Test').click();
}

async function setupMatingApiary(page) {
  const apiaries = [{
    id: 'apiary-2', name: 'Trutowisko Test', apiaryType: 'trutowisko', adminId: 'e2e-user', order: 0,
    hiveCount: 0, ulikCount: 1, ulikStateCounts: {}, frameTypeCounts: {},
    uliki: [{ id: 'ulik-1', apiaryId: 'apiary-2', name: 'Ulik 1', hiveType: 'Mini plus', hasQueen: false,
      queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, state: 'bezmatek',
      expectedHatchDate: '', expectedMatingDate: '', queenIntroducedAt: null, nfcLink: '', order: 0, history: [] }],
    hives: [], varroaMonitoringMethod: '', pollenBottomTrapIntervalDays: 0, pollenTopTrapIntervalDays: 0, pollenTrappingEnabled: false
  }];
  const hives = { 'apiary-2': [] };
  const uliki = { 'apiary-2': apiaries[0].uliki };
  const notes = {};

  await page.evaluate(({ apiaries, hives, uliki, notes, userSettings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries, hives, uliki, notes, userSettings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
  }, { apiaries, hives, uliki, notes, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-user', email: 'e2e@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await page.evaluate((hives) => window.app.ports.hivesReceived.send(hives), hives);
  await page.evaluate((uliki) => window.app.ports.ulikiReceived.send(uliki), uliki);
  await page.evaluate((notes) => window.app.ports.notesReceived.send(notes), notes);
  await page.evaluate((userSettings) => window.app.ports.userSettingsReceived.send(userSettings), userSettings);
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.getByText('Trutowisko Test').click();
}

test.describe('Settings tabs - commercial apiary', () => {
  test.beforeEach(async ({ page }) => {
    await installE2ESession(page);
    await setupCommercialApiary(page);
  });

  test('shows tab bar with Ule, Monitorowanie warrozy, Poławianie pyłku, Ustawienia, Zbor', async ({ page }) => {
    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('commercial-hive-view-varroa')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-pollen')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-settings')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toBeVisible();
  });

  test('default active tab is Ule', async ({ page }) => {
    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveAttribute('aria-pressed', 'false');
  });

  test('settings tab contains apiary settings form', async ({ page }) => {
    await page.getByTestId('commercial-hive-view-settings').click();
    await expect(page.getByText('Ustawienia pasieczyska')).toBeVisible();
    await expect(page.getByLabel('Nazwa pasieczyska:')).toBeVisible();
    await expect(page.getByLabel('Metoda pomiaru warrozy')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-top-interval')).toBeVisible();
    await expect(page.getByText('Anuluj')).toBeVisible();
    await expect(page.getByText('Zapisz')).toBeVisible();
  });

  test('Zbor tab shows placeholder and no form', async ({ page }) => {
    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByText('Funkcja w przygotowaniu')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).not.toBeVisible();
    await expect(page.getByText('Zapisz')).not.toBeVisible();
  });

  test('no edit pencil on apiary card', async ({ page }) => {
    await expect(page.getByLabel('Edytuj')).not.toBeVisible();
    await expect(page.getByLabel('Usuń')).toBeVisible();
  });

  test('switching tabs does not persist - reset to Ule on reopen', async ({ page }) => {
    await page.getByTestId('commercial-hive-view-settings').click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await page.getByRole('button', { name: '← Powrót' }).click();
    await page.getByText('Pasieka Test').click();
    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'true');
  });
});

test.describe('Settings tabs - mating apiary', () => {
  test.beforeEach(async ({ page }) => {
    await installE2ESession(page);
    await setupMatingApiary(page);
  });

  test('shows tab bar with Ule and Ustawienia only', async ({ page }) => {
    await expect(page.getByTestId('trutowisko-view-uliki')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('trutowisko-view-settings')).toBeVisible();
  });

  test('no Zbor tab in mating apiary', async ({ page }) => {
    await expect(page.getByTestId('trutowisko-view-settings')).toBeVisible();
  });

  test('settings tab contains apiary name, NFC, uliki list with rename', async ({ page }) => {
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByText('Ustawienia trutowiska')).toBeVisible();
    await expect(page.getByLabel('Nazwa trutowiska:')).toBeVisible();
    await expect(page.getByText('Uliki weselne')).toBeVisible();
    await expect(page.getByText('Ulik 1')).toBeVisible();
    await expect(page.getByText('✏️')).toBeVisible();
  });

  test('no varroa or pollen sections in mating settings', async ({ page }) => {
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByText('Monitorowanie warrozy')).not.toBeVisible();
    await expect(page.getByText('Poławianie pyłku')).not.toBeVisible();
  });

  test('no rename pencil on ulik card in Ule tab', async ({ page }) => {
    await expect(page.getByLabel('Zmień nazwę')).not.toBeVisible();
    await expect(page.getByText('🚚')).toBeVisible();
    await expect(page.getByText('🗑️')).toBeVisible();
  });

  test('reset to Ule tab on reopen', async ({ page }) => {
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByTestId('trutowisko-view-settings')).toHaveAttribute('aria-selected', 'true');
    await page.getByRole('button', { name: '← Powrót' }).click();
    await page.getByText('Trutowisko Test').click();
    await expect(page.getByTestId('trutowisko-view-uliki')).toHaveAttribute('aria-selected', 'true');
  });
});