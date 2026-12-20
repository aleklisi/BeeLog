const { test, expect } = require('@playwright/test');
const { installE2ESession, dismissConsentIfVisible } = require('../helpers/session');

const baseUserSettings = {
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

const baseCommercialHive = {
  id: 'hive-1',
  apiaryId: 'apiary-1',
  name: 'Ul Testowy',
  hiveType: 'korpusowy',
  frameType: 'Wielkopolska',
  broodFrameType: 'Wielkopolska',
  broodFrameCount: 10,
  maxBroodFrames: 24,
  hasSuper: false,
  superFrameType: 'Wielkopolska 1/2',
  superCount: 0,
  superFrameCount: 0,
  maxSuperFrames: 18,
  nfcLink: '',
  queen: { hasOpalit: false, color: '', number: '' },
  pollenTrap: 'brak',
  order: 0,
  korpusy: [],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: true
};

const emptyQueenRearing = {
  breederQueens: [],
  starterColonies: [],
  finisherColonies: [],
  breedingFrames: [],
  rearingBatches: [],
  sequences: {}
};

async function prepareSession(page, language = 'pl') {
  await installE2ESession(page);
  if (language === 'en') {
    await page.evaluate(() => {
      localStorage.setItem('beelog_language', 'en');
      sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
    });
    await page.reload();
    await dismissConsentIfVisible(page);
  }
}

async function signInAndPushState(page, state, language) {
  await page.evaluate((state) => localStorage.setItem('__E2E_STATE__', JSON.stringify(state)), state);
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-user', email: 'e2e@beelog.test' }));
  await page.getByRole('button', { name: language === 'en' ? '← Back' : '← Powrót' }).click();
  await page.evaluate((state) => {
    window.app.ports.apiariesReceived.send(state.apiaries);
    window.app.ports.hivesReceived.send(state.hives);
    window.app.ports.ulikiReceived.send(state.uliki);
    window.app.ports.notesReceived.send(state.notes);
    window.app.ports.userSettingsReceived.send(state.userSettings);
  }, state);
  await expect(page.getByTestId('apiary-card')).toHaveCount(state.apiaries.length);
}

async function openApiaryCard(page, name) {
  const card = page.getByTestId('apiary-card').filter({ hasText: name });
  await expect(card).toBeVisible();
  await card.locator('h3').click();
}

async function bootCommercial(page, {
  language = 'pl',
  apiaryName = 'Pasieka Test',
  varroaEnabled = true,
  pollenEnabled = true,
  darkMode = false
} = {}) {
  await prepareSession(page, language);
  const apiary = {
    id: 'apiary-1',
    name: apiaryName,
    apiaryType: 'towarowe',
    adminId: 'e2e-user',
    order: 0,
    hiveCount: 1,
    ulikCount: 0,
    ulikStateCounts: {},
    frameTypeCounts: { Wielkopolska: 1 },
    uliki: [],
    hives: [],
    varroaMonitoringMethod: 'osyp',
    pollenBottomTrapIntervalDays: 7,
    pollenTopTrapIntervalDays: 14,
    pollenTrappingEnabled: pollenEnabled
  };
  const state = {
    apiaries: [apiary],
    hives: { 'apiary-1': [baseCommercialHive] },
    uliki: {},
    notes: {},
    userSettings: {
      ...baseUserSettings,
      language,
      darkMode,
      enableVarroaMonitoring: varroaEnabled
    },
    queenRearing: emptyQueenRearing
  };
  await signInAndPushState(page, state, language);
  await openApiaryCard(page, apiaryName);
  await expect(page.getByRole('heading', { name: new RegExp(`(Pasieka|Apiary): ${apiaryName}`) })).toBeVisible();
  return state;
}

async function bootMating(page, {
  language = 'pl',
  apiaryName = 'Trutowisko Test',
  ulikName = 'Ulik 1',
  withUlik = true,
  darkMode = false
} = {}) {
  await prepareSession(page, language);
  const ulik = {
    id: 'ulik-1',
    apiaryId: 'apiary-2',
    name: ulikName,
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '',
    expectedMatingDate: '',
    queenIntroducedAt: null,
    nfcLink: '',
    order: 0,
    history: [],
    chambers: [{ id: 'ulik-1-c1', label: 'Komora A', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }],
    chambersCount: 1
  };
  const uliki = withUlik ? [ulik] : [];
  const apiary = {
    id: 'apiary-2',
    name: apiaryName,
    apiaryType: 'trutowisko',
    adminId: 'e2e-user',
    order: 0,
    hiveCount: 0,
    ulikCount: uliki.length,
    ulikStateCounts: {},
    frameTypeCounts: {},
    uliki,
    hives: [],
    varroaMonitoringMethod: 'osyp',
    pollenBottomTrapIntervalDays: 2,
    pollenTopTrapIntervalDays: 7,
    pollenTrappingEnabled: false
  };
  const state = {
    apiaries: [apiary],
    hives: { 'apiary-2': [] },
    uliki: { 'apiary-2': uliki },
    notes: {},
    userSettings: { ...baseUserSettings, language, darkMode },
    queenRearing: emptyQueenRearing
  };
  await signInAndPushState(page, state, language);
  await openApiaryCard(page, apiaryName);
  await expect(page.getByRole('heading', { name: new RegExp(`(Trutowisko|Mating apiary): ${apiaryName}`) })).toBeVisible();
  return state;
}

async function getState(page) {
  return page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
}

async function installStorageWriteSpy(page) {
  await page.evaluate(() => {
    window.__storageWrites = [];
    if (!window.__originalStorageSetItem) {
      window.__originalStorageSetItem = Storage.prototype.setItem;
      Storage.prototype.setItem = function setItem(key, value) {
        window.__storageWrites.push({ key, value });
        return window.__originalStorageSetItem.call(this, key, value);
      };
    }
  });
}

async function getStorageWrites(page) {
  return page.evaluate(() => window.__storageWrites || []);
}

const commercialTabs = (page) => page.locator('button.settings-tab');
const matingTabs = (page) => page.locator('button.settings-tab');

test.describe('Settings tabs - commercial apiary', { annotation: [{ type: 'openspec', description: 'openspec/changes/ustawienia-pasiek-i-trutowisk-zakladki/specs/ustawienia-pasiek-i-trutowisk-zakladki/spec.md' }] }, () => {
  test('shows tabs in order with Ule default and correct aria-pressed state', async ({ page }) => {
    await bootCommercial(page);

    const tabs = commercialTabs(page);
    await expect(tabs).toHaveText(['Ule', 'Monitorowanie warrozy', 'Poławianie pyłku', 'Ustawienia', 'Zbiór']);
    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('commercial-hive-view-varroa')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-card')).toHaveCount(1);
    await expect(page.getByTestId('apiary-settings-view')).toHaveCount(0);
  });

  test('hides varroa tab when global monitoring is off while Settings and Zbiór stay visible', async ({ page }) => {
    await bootCommercial(page, { varroaEnabled: false });

    await expect(commercialTabs(page)).toHaveText(['Ule', 'Poławianie pyłku', 'Ustawienia', 'Zbiór']);
    await expect(page.getByTestId('commercial-hive-view-varroa')).toHaveCount(0);
    await expect(page.getByTestId('commercial-hive-view-pollen')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-settings')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toBeVisible();
  });

  test('hides pollen tab when pollen trapping is disabled while Settings and Zbiór stay visible', async ({ page }) => {
    await bootCommercial(page, { pollenEnabled: false });

    await expect(commercialTabs(page)).toHaveText(['Ule', 'Monitorowanie warrozy', 'Ustawienia', 'Zbiór']);
    await expect(page.getByTestId('commercial-hive-view-varroa')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveCount(0);
    await expect(page.getByTestId('commercial-hive-view-settings')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toBeVisible();
  });

  test('hides both conditional tabs when both features are disabled', async ({ page }) => {
    await bootCommercial(page, { varroaEnabled: false, pollenEnabled: false });

    await expect(commercialTabs(page)).toHaveText(['Ule', 'Ustawienia', 'Zbiór']);
    await expect(page.getByTestId('commercial-hive-view-varroa')).toHaveCount(0);
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveCount(0);
  });

  test('settings tab initializes the full form from saved apiary data', async ({ page }) => {
    await bootCommercial(page);
    await page.getByTestId('commercial-hive-view-settings').click();

    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings).toBeVisible();
    await expect(settings).toContainText('Ustawienia pasieczyska');
    await expect(page.getByLabel('Nazwa pasieczyska:')).toHaveValue('Pasieka Test');
    await expect(page.getByTestId('apiary-varroa-method')).toHaveValue('osyp');
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toBeChecked();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('7');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('14');
    const nfcInput = page.getByRole('textbox', { name: 'Link NFC pasieczyska' });
    await expect(nfcInput).toHaveValue(/#apiary\/apiary-1$/);
    await expect(nfcInput).toHaveAttribute('readonly', '');
    await expect(settings.getByRole('button', { name: '📋 Kopiuj link do NFC' })).toBeVisible();
    await expect(settings.getByRole('button', { name: 'Anuluj', exact: true })).toBeVisible();
    await expect(settings.getByRole('button', { name: 'Zapisz', exact: true })).toBeVisible();
    await expect(page.getByTestId('commercial-hive-card')).toHaveCount(0);
    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
  });

  test('draft is preserved across tab switches with no writes, cancel discards it, and save persists fields', async ({ page }) => {
    await bootCommercial(page);
    const initialState = await getState(page);
    await installStorageWriteSpy(page);

    const settingsTab = page.getByTestId('commercial-hive-view-settings');
    await settingsTab.click();
    const settings = page.getByTestId('apiary-settings-view');
    const nameInput = page.getByLabel('Nazwa pasieczyska:');
    const methodSelect = page.getByTestId('apiary-varroa-method');
    const bottom = page.getByTestId('apiary-pollen-bottom-interval');
    const top = page.getByTestId('apiary-pollen-top-interval');

    await nameInput.fill('Szkic');
    await methodSelect.selectOption('na100pszczol');
    await bottom.fill('3');
    await top.fill('9');

    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByTestId('apiary-settings-view')).toHaveCount(0);
    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await page.getByTestId('commercial-hive-view-hives').click();
    await expect(page.getByTestId('commercial-hive-card')).toHaveCount(1);
    await settingsTab.click();
    await expect(nameInput).toHaveValue('Szkic');
    await expect(methodSelect).toHaveValue('na100pszczol');
    await expect(bottom).toHaveValue('3');
    await expect(top).toHaveValue('9');
    expect(await getState(page)).toEqual(initialState);
    expect(await getStorageWrites(page)).toEqual([]);

    await settings.getByRole('button', { name: 'Anuluj', exact: true }).click();
    await expect(nameInput).toHaveValue('Pasieka Test');
    await expect(methodSelect).toHaveValue('osyp');
    await expect(bottom).toHaveValue('7');
    await expect(top).toHaveValue('14');
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toBeChecked();
    await expect(page.getByTestId('apiary-pollen-interval-error')).toHaveCount(0);
    expect(await getState(page)).toEqual(initialState);

    await nameInput.fill('Pasieka Nowa');
    await methodSelect.selectOption('na100pszczol');
    await bottom.fill('3');
    await top.fill('10');
    await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();

    await expect(settingsTab).toHaveAttribute('aria-pressed', 'true');
    await expect(settings).toBeVisible();
    await expect(nameInput).toHaveValue('Pasieka Nowa');
    await expect(methodSelect).toHaveValue('na100pszczol');
    await expect(bottom).toHaveValue('3');
    await expect(top).toHaveValue('10');
    const savedState = await getState(page);
    const savedApiary = savedState.apiaries.find((a) => a.id === 'apiary-1');
    expect(savedApiary.name).toBe('Pasieka Nowa');
    expect(savedApiary.varroaMonitoringMethod).toBe('na100pszczol');
    expect(savedApiary.pollenBottomTrapIntervalDays).toBe(3);
    expect(savedApiary.pollenTopTrapIntervalDays).toBe(10);
    expect(savedApiary.pollenTrappingEnabled).toBe(true);
    expect(savedState.hives).toEqual(initialState.hives);
    expect(savedState.uliki).toEqual(initialState.uliki);
    expect(savedState.notes).toEqual(initialState.notes);
  });

  test('validates enabled pollen intervals >= 1 and blocks save for invalid values', async ({ page }) => {
    await bootCommercial(page);
    const initialState = await getState(page);
    await page.getByTestId('commercial-hive-view-settings').click();

    const settings = page.getByTestId('apiary-settings-view');
    const bottom = page.getByTestId('apiary-pollen-bottom-interval');
    const top = page.getByTestId('apiary-pollen-top-interval');

    for (const invalid of ['0', '-2', '1.5', '']) {
      await bottom.fill(invalid);
      await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();
      await expect(page.getByTestId('apiary-pollen-interval-error')).toBeVisible();
      await expect(page.getByTestId('apiary-pollen-interval-error')).toContainText('liczbą całkowitą większą lub równą 1');
      await expect(page.getByTestId('apiary-settings-view')).toBeVisible();
      expect(await getState(page)).toEqual(initialState);
    }

    await bottom.fill('3');
    await top.fill('10');
    await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();
    await expect(page.getByTestId('apiary-pollen-interval-error')).toHaveCount(0);
    const savedState = await getState(page);
    const savedApiary = savedState.apiaries.find((a) => a.id === 'apiary-1');
    expect(savedApiary.pollenBottomTrapIntervalDays).toBe(3);
    expect(savedApiary.pollenTopTrapIntervalDays).toBe(10);
    expect(savedApiary.pollenTrappingEnabled).toBe(true);
  });

  test('disabling pollen trapping hides intervals and save preserves saved intervals without validation', async ({ page }) => {
    await bootCommercial(page);
    await page.getByTestId('commercial-hive-view-settings').click();

    const settings = page.getByTestId('apiary-settings-view');
    const toggle = page.getByTestId('apiary-pollen-trapping-toggle');
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('7');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('14');
    await toggle.uncheck();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveCount(0);

    await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveCount(0);
    let state = await getState(page);
    let apiary = state.apiaries.find((a) => a.id === 'apiary-1');
    expect(apiary.pollenTrappingEnabled).toBe(false);
    expect(apiary.pollenBottomTrapIntervalDays).toBe(7);
    expect(apiary.pollenTopTrapIntervalDays).toBe(14);

    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toHaveCount(1);
    await openApiaryCard(page, 'Pasieka Test');
    await page.getByTestId('commercial-hive-view-settings').click();
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).not.toBeChecked();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await page.getByTestId('apiary-pollen-trapping-toggle').check();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('7');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('14');
  });

  test('disabling pollen trapping from persisted data hides intervals and preserves intervals on save', async ({ page }) => {
    await bootCommercial(page, { pollenEnabled: false });
    await page.getByTestId('commercial-hive-view-settings').click();

    const settings = page.getByTestId('apiary-settings-view');
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveCount(0);
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).not.toBeChecked();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveCount(0);

    await page.getByLabel('Nazwa pasieczyska:').fill('Pasieka Bez Pyłku');
    await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();
    const savedState = await getState(page);
    const savedApiary = savedState.apiaries.find((a) => a.id === 'apiary-1');
    expect(savedApiary.name).toBe('Pasieka Bez Pyłku');
    expect(savedApiary.pollenTrappingEnabled).toBe(false);
    expect(savedApiary.pollenBottomTrapIntervalDays).toBe(7);
    expect(savedApiary.pollenTopTrapIntervalDays).toBe(14);
  });

  test('Zbiór tab shows only the harvest chart, no form, and performs no writes', async ({ page }) => {
    await bootCommercial(page);
    const initialState = await getState(page);
    await installStorageWriteSpy(page);

    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveAttribute('aria-pressed', 'true');
    const chart = page.getByTestId('harvest-chart-view');
    await expect(chart).toBeVisible();
    await expect(page.getByTestId('harvest-chart-empty')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-empty')).toContainText('Brak danych o zbiorach');
    await expect(chart).toContainText('Wykres zbiera zbiory miodu z akcji „Miodobranie” we wszystkich ulach tej pasieki. Nowy zbiór dodasz w karcie ula, w sekcji „Szybka notatka”.');
    await expect(chart).not.toContainText('Zapisz');
    await expect(page.locator('button[type="submit"]')).toHaveCount(0);
    await expect(page.getByTestId('apiary-settings-view')).toHaveCount(0);
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);

    await page.getByTestId('commercial-hive-view-hives').click();
    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(chart).toBeVisible();
    expect(await getState(page)).toEqual(initialState);
    expect(await getStorageWrites(page)).toEqual([]);
  });

  test('Zbiór tab stays visible and writable-free when pollen trapping is disabled', async ({ page }) => {
    await bootCommercial(page, { pollenEnabled: false });
    const initialState = await getState(page);
    await installStorageWriteSpy(page);

    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-empty')).toContainText('Brak danych o zbiorach');
    expect(await getState(page)).toEqual(initialState);
    expect(await getStorageWrites(page)).toEqual([]);
  });

  test('renders English tab and form labels and harvest chart text', async ({ page }) => {
    await bootCommercial(page, { language: 'en' });

    await expect(commercialTabs(page)).toHaveText(['Hives', 'Varroa monitoring', 'Pollen collection', 'Settings', 'Harvest']);
    await page.getByTestId('commercial-hive-view-settings').click();
    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings).toContainText('Apiary settings');
    await expect(page.getByLabel('Apiary name:')).toBeVisible();
    await expect(settings).toContainText('Varroa measurement method');
    await expect(settings).toContainText('Enable pollen trapping');
    await expect(settings).toContainText('How often to empty the bottom-mounted pollen trap (days)');
    await expect(settings).toContainText('How often to empty the top-mounted pollen trap (days)');
    await expect(settings.getByRole('button', { name: 'Cancel', exact: true })).toBeVisible();
    await expect(settings.getByRole('button', { name: 'Save', exact: true })).toBeVisible();

    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-empty')).toContainText('No harvest data');
    await expect(page.getByTestId('harvest-chart-view')).toContainText('The chart collects honey harvests from the "Honey harvest" action in all hives of this apiary. Add a new harvest in the hive card, in the "Quick note" section.');
  });

  test('reopening the apiary resets the tab to Ule and clears the draft', async ({ page }) => {
    await bootCommercial(page);
    const initialState = await getState(page);
    await page.getByTestId('commercial-hive-view-settings').click();
    await page.getByLabel('Nazwa pasieczyska:').fill('Szkic');
    await page.getByTestId('commercial-hive-view-zbor').click();
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toHaveCount(1);
    await openApiaryCard(page, 'Pasieka Test');

    await expect(page.getByTestId('commercial-hive-view-hives')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('apiary-settings-view')).toHaveCount(0);
    await page.getByTestId('commercial-hive-view-settings').click();
    await expect(page.getByLabel('Nazwa pasieczyska:')).toHaveValue('Pasieka Test');
    expect(await getState(page)).toEqual(initialState);
  });

  test('no edit pencil on apiary card while delete and drag remain', async ({ page }) => {
    await bootCommercial(page);
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toHaveCount(1);
    const card = page.getByTestId('apiary-card');
    await expect(card).toHaveAttribute('draggable', 'true');
    await expect(card.getByLabel('Usuń')).toBeVisible();
    await expect(card.getByText('✏️')).toHaveCount(0);
    await expect(card.locator('button[title="Edytuj"]')).toHaveCount(0);

    await card.getByLabel('Usuń').click();
    await expect(page.getByRole('dialog')).toContainText('Czy na pewno chcesz usunąć pasieczysko');
    await page.getByRole('dialog').getByRole('button', { name: 'Anuluj' }).click();
    await expect(card).toBeVisible();
  });

  test('commercial tab bar wraps at 375px with 44px targets, focus ring and keyboard activation', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    await bootCommercial(page, { darkMode: true });
    const tabs = commercialTabs(page);
    await expect(tabs).toHaveCount(5);

    const boxes = await tabs.evaluateAll((elements) => elements.map((el) => {
      const rect = el.getBoundingClientRect();
      return { x: rect.x, right: rect.right, width: rect.width, height: rect.height, top: rect.top };
    }));
    for (const box of boxes) {
      expect(box.x).toBeGreaterThanOrEqual(-0.5);
      expect(box.right).toBeLessThanOrEqual(375.5);
      expect(box.width).toBeGreaterThanOrEqual(44);
      expect(box.height).toBeGreaterThanOrEqual(44);
    }
    const rows = new Set(boxes.map((box) => Math.round(box.top)));
    expect(rows.size).toBeGreaterThan(1);
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);

    const settingsTab = page.getByTestId('commercial-hive-view-settings');
    await settingsTab.focus();
    await expect(settingsTab).toBeFocused();
    const focusStyle = await settingsTab.evaluate((el) => ({
      boxShadow: getComputedStyle(el).boxShadow,
      outlineStyle: getComputedStyle(el).outlineStyle
    }));
    expect(focusStyle.boxShadow !== 'none' || focusStyle.outlineStyle !== 'none').toBe(true);
    await page.keyboard.press('Enter');
    await expect(settingsTab).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('apiary-settings-view')).toBeVisible();

    const hivesTab = page.getByTestId('commercial-hive-view-hives');
    await hivesTab.focus();
    await page.keyboard.press('Space');
    await expect(hivesTab).toHaveAttribute('aria-pressed', 'true');
    await expect(settingsTab).toHaveAttribute('aria-pressed', 'false');
  });
});

test.describe('Settings tabs - mating apiary', { annotation: [{ type: 'openspec', description: 'openspec/changes/ustawienia-pasiek-i-trutowisk-zakladki/specs/ustawienia-pasiek-i-trutowisk-zakladki/spec.md' }] }, () => {
  test('shows only Ule and Ustawienia tabs with Ule default and keeps list filters', async ({ page }) => {
    await bootMating(page);

    const tabs = matingTabs(page);
    await expect(tabs).toHaveCount(2);
    await expect(tabs).toHaveText(['Ule', 'Ustawienia']);
    await expect(page.locator('[role="tablist"]')).toBeVisible();
    await expect(page.getByTestId('trutowisko-view-uliki')).toHaveAttribute('role', 'tab');
    await expect(page.getByTestId('trutowisko-view-uliki')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('trutowisko-view-settings')).toHaveAttribute('role', 'tab');
    await expect(page.getByTestId('trutowisko-view-settings')).toHaveAttribute('aria-selected', 'false');
    await expect(page.getByTestId('ulik-state-filter-bar')).toBeVisible();
    await expect(page.getByLabel('Tylko wymagające akcji')).toBeVisible();
    await expect(page.getByRole('button', { name: '+ Dodaj Ulik Weselny' })).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveCount(0);
    await expect(page.getByText('Zbiór', { exact: true })).toHaveCount(0);
    await expect(page.getByTestId('mating-hive-card')).toHaveCount(1);
  });

  test('English labels on mating tabs and settings without Zbiór or Harvest', async ({ page }) => {
    await bootMating(page, { language: 'en' });

    await expect(matingTabs(page)).toHaveText(['Hives', 'Settings']);
    await expect(page.getByText('Zbiór', { exact: true })).toHaveCount(0);
    await expect(page.getByText('Harvest', { exact: true })).toHaveCount(0);
    await expect(page.getByTestId('trutowisko-view-zbor')).toHaveCount(0);
    await page.getByTestId('trutowisko-view-settings').click();

    const settings = page.getByTestId('mating-apiary-settings-view');
    await expect(settings).toBeVisible();
    await expect(settings).toContainText('Mating apiary settings');
    await expect(page.getByLabel('Mating apiary name:')).toHaveValue('Trutowisko Test');
    await expect(page.getByLabel('NFC link:')).toBeVisible();
    await expect(settings).toContainText('Mating hives');
    await expect(settings).toContainText('Ulik 1');
    const renameButton = settings.getByRole('button', { name: 'Rename' });
    await expect(renameButton).toBeVisible();
    await expect(renameButton).toContainText('✏️');
    await expect(settings.getByRole('button', { name: 'Cancel', exact: true })).toBeVisible();
    await expect(settings.getByRole('button', { name: 'Save', exact: true })).toBeVisible();
    await expect(settings.getByText('Varroa monitoring')).toHaveCount(0);
    await expect(settings.getByText('Pollen collection')).toHaveCount(0);
  });

  test('mating settings shows name, NFC and uliki list without varroa or pollen sections', async ({ page }) => {
    await bootMating(page);
    await page.getByTestId('trutowisko-view-settings').click();

    const settings = page.getByTestId('mating-apiary-settings-view');
    await expect(settings).toBeVisible();
    await expect(settings).toContainText('Ustawienia trutowiska');
    await expect(page.getByLabel('Nazwa trutowiska:')).toHaveValue('Trutowisko Test');
    const nfcInput = page.getByRole('textbox', { name: 'Link do NFC:' });
    await expect(nfcInput).toHaveValue(/#apiary\/apiary-2$/);
    await expect(nfcInput).toHaveAttribute('readonly', '');
    await expect(settings.getByRole('button', { name: '📋 Kopiuj link do NFC' })).toBeVisible();
    await expect(settings).toContainText('Uliki weselne');
    await expect(settings).toContainText('Ulik 1');
    const renameButton = settings.getByRole('button', { name: 'Zmień nazwę' });
    await expect(renameButton).toBeVisible();
    await expect(renameButton).toContainText('✏️');
    await expect(settings.getByRole('button', { name: 'Anuluj', exact: true })).toBeVisible();
    await expect(settings.getByRole('button', { name: 'Zapisz', exact: true })).toBeVisible();
    await expect(settings.getByTestId('apiary-varroa-method')).toHaveCount(0);
    await expect(settings.getByTestId('apiary-pollen-trapping-toggle')).toHaveCount(0);
    await expect(settings.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await expect(settings.getByTestId('apiary-pollen-top-interval')).toHaveCount(0);
    await expect(settings.getByText('Monitorowanie warrozy')).toHaveCount(0);
    await expect(settings.getByText('Poławianie pyłku')).toHaveCount(0);
  });

  test('empty uliki list shows a message and no rename action or error', async ({ page }) => {
    await bootMating(page, { withUlik: false });
    await page.getByTestId('trutowisko-view-settings').click();

    const settings = page.getByTestId('mating-apiary-settings-view');
    await expect(settings).toContainText('Brak ulików w tym trutowisku.');
    await expect(settings.getByRole('button', { name: 'Zmień nazwę' })).toHaveCount(0);
    await expect(settings).toContainText('Anuluj');
    await expect(settings).toContainText('Zapisz');
    await expect(settings.getByTestId('mating-hive-settings-row')).toHaveCount(0);
  });

  test('draft is preserved across mating tabs with no writes, cancel discards it, and save updates only the name', async ({ page }) => {
    await bootMating(page);
    const initialState = await getState(page);
    await installStorageWriteSpy(page);

    const settingsTab = page.getByTestId('trutowisko-view-settings');
    await settingsTab.click();
    const settings = page.getByTestId('mating-apiary-settings-view');
    const nameInput = page.getByLabel('Nazwa trutowiska:');
    await nameInput.fill('Szkic');

    await page.getByTestId('trutowisko-view-uliki').click();
    await expect(page.getByTestId('mating-hive-card')).toHaveCount(1);
    await settingsTab.click();
    await expect(nameInput).toHaveValue('Szkic');
    expect(await getState(page)).toEqual(initialState);
    expect(await getStorageWrites(page)).toEqual([]);

    await settings.getByRole('button', { name: 'Anuluj', exact: true }).click();
    await expect(nameInput).toHaveValue('Trutowisko Test');
    expect(await getState(page)).toEqual(initialState);

    await nameInput.fill('Nowe Trutowisko');
    await settings.getByRole('button', { name: 'Zapisz', exact: true }).click();
    await expect(settingsTab).toHaveAttribute('aria-selected', 'true');
    await expect(settings).toBeVisible();
    await expect(nameInput).toHaveValue('Nowe Trutowisko');

    const savedState = await getState(page);
    const savedApiary = savedState.apiaries.find((a) => a.id === 'apiary-2');
    const originalApiary = initialState.apiaries.find((a) => a.id === 'apiary-2');
    expect(savedApiary.name).toBe('Nowe Trutowisko');
    expect(savedApiary.varroaMonitoringMethod).toBe(originalApiary.varroaMonitoringMethod);
    expect(savedApiary.pollenBottomTrapIntervalDays).toBe(originalApiary.pollenBottomTrapIntervalDays);
    expect(savedApiary.pollenTopTrapIntervalDays).toBe(originalApiary.pollenTopTrapIntervalDays);
    expect(savedApiary.pollenTrappingEnabled).toBe(originalApiary.pollenTrappingEnabled);
    expect(savedApiary.apiaryType).toBe('trutowisko');
    expect(savedState.uliki).toEqual(initialState.uliki);
    expect(savedState.hives).toEqual(initialState.hives);
    expect(savedState.notes).toEqual(initialState.notes);
  });

  test('rename flow from settings updates the ulik and Ule tab shows the new name', async ({ page }) => {
    await bootMating(page);
    await page.getByTestId('trutowisko-view-settings').click();
    const settings = page.getByTestId('mating-apiary-settings-view');
    await settings.getByRole('button', { name: 'Zmień nazwę' }).click();

    const dialog = page.getByRole('dialog');
    await expect(dialog).toBeVisible();
    await expect(dialog.getByRole('heading', { name: 'Zmień nazwę uliku' })).toBeVisible();
    const dialogInput = dialog.getByRole('textbox');
    await expect(dialogInput).toHaveValue('Ulik 1');
    await dialogInput.fill('Ulik Weselny Nowy');
    await dialog.getByRole('button', { name: 'Zapisz' }).click();
    await expect(dialog).toHaveCount(0);

    await expect(settings).toContainText('Ulik Weselny Nowy');
    const savedState = await getState(page);
    expect(savedState.uliki['apiary-2'][0].name).toBe('Ulik Weselny Nowy');
    expect(savedState.apiaries.find((a) => a.id === 'apiary-2').name).toBe('Trutowisko Test');
    expect(savedState.notes).toEqual({});

    await page.getByTestId('trutowisko-view-uliki').click();
    const card = page.getByTestId('mating-hive-card');
    await expect(card).toContainText('Ulik Weselny Nowy');
    await expect(card).not.toContainText('Ulik 1');
  });

  test('no rename pencil or edit pencil on mating-hive card while move, delete and alert remain', async ({ page }) => {
    await bootMating(page);
    const card = page.getByTestId('mating-hive-card');
    await expect(card).toBeVisible();
    await expect(card).toContainText('🚚');
    await expect(card).toContainText('🗑️');
    await expect(card.locator('button').filter({ hasText: '!' })).toBeVisible();
    await expect(card.getByTestId('MoveMatingHive')).toBeVisible();
    await expect(card.getByTestId('delete-ulik-trigger')).toBeVisible();
    await expect(card.getByText('✏️')).toHaveCount(0);
    await expect(card.getByRole('button', { name: 'Zmień nazwę' })).toHaveCount(0);
    await expect(card.getByRole('button', { name: 'Edytuj' })).toHaveCount(0);

    await card.getByTestId('delete-ulik-trigger').click();
    await expect(page.getByRole('dialog')).toContainText('Czy na pewno chcesz usunąć ulik');
    await page.getByRole('dialog').getByRole('button', { name: 'Anuluj' }).click();
    await expect(card).toBeVisible();
  });

  test('reopening the mating apiary resets to Ule tab and clears the draft', async ({ page }) => {
    await bootMating(page);
    const initialState = await getState(page);
    await page.getByTestId('trutowisko-view-settings').click();
    await page.getByLabel('Nazwa trutowiska:').fill('Szkic');
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toHaveCount(1);
    await openApiaryCard(page, 'Trutowisko Test');

    await expect(page.getByTestId('trutowisko-view-uliki')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('mating-apiary-settings-view')).toHaveCount(0);
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByLabel('Nazwa trutowiska:')).toHaveValue('Trutowisko Test');
    expect(await getState(page)).toEqual(initialState);
  });

  test('mating tab bar is 44px, keyboard accessible with focus ring, and does not overflow at 375px', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    await bootMating(page, { darkMode: true });
    const tabs = matingTabs(page);
    await expect(tabs).toHaveCount(2);

    const boxes = await tabs.evaluateAll((elements) => elements.map((el) => {
      const rect = el.getBoundingClientRect();
      return { x: rect.x, right: rect.right, width: rect.width, height: rect.height };
    }));
    for (const box of boxes) {
      expect(box.x).toBeGreaterThanOrEqual(-0.5);
      expect(box.right).toBeLessThanOrEqual(375.5);
      expect(box.width).toBeGreaterThanOrEqual(44);
      expect(box.height).toBeGreaterThanOrEqual(44);
    }
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);

    const settingsTab = page.getByTestId('trutowisko-view-settings');
    await settingsTab.focus();
    await expect(settingsTab).toBeFocused();
    const focusStyle = await settingsTab.evaluate((el) => ({
      boxShadow: getComputedStyle(el).boxShadow,
      outlineStyle: getComputedStyle(el).outlineStyle
    }));
    expect(focusStyle.boxShadow !== 'none' || focusStyle.outlineStyle !== 'none').toBe(true);
    await page.keyboard.press('Enter');
    await expect(settingsTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('mating-apiary-settings-view')).toBeVisible();

    const ulikiTab = page.getByTestId('trutowisko-view-uliki');
    await ulikiTab.focus();
    await page.keyboard.press('Space');
    await expect(ulikiTab).toHaveAttribute('aria-selected', 'true');
    await expect(settingsTab).toHaveAttribute('aria-selected', 'false');
    await expect(page.getByTestId('mating-hive-card')).toBeVisible();
  });
});

async function bootMainSettings(page, { language = 'pl', darkMode = false } = {}) {
  await prepareSession(page, language);
  const state = {
    apiaries: [],
    hives: {},
    uliki: {},
    notes: {},
    userSettings: {
      ...baseUserSettings,
      language,
      darkMode,
      enablePasieczyskaTowarowe: true,
      enableVarroaMonitoring: false,
      enableQueenRearing: false
    },
    queenRearing: emptyQueenRearing
  };
  await signInAndPushState(page, state, language);
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: language === 'en' ? '⚙️ Settings' : '⚙️ Ustawienia' }).click();
  await expect(page.getByRole('heading', { name: language === 'en' ? '⚙️ Settings' : '⚙️ Ustawienia' })).toBeVisible();
  return state;
}

const mainSettingsTabs = [
  { id: 'settings-tab-general', section: 'settings-section-ogolne', pl: 'Ogólne', en: 'General' },
  { id: 'settings-tab-public-profile', section: 'settings-section-public-profile', pl: 'Profil publiczny', en: 'Public Profile' },
  { id: 'settings-tab-commercial-apiaries', section: 'settings-section-pasieczyska', pl: 'Pasieczyska towarowe', en: 'Commercial Apiaries' },
  { id: 'settings-tab-varroa-monitoring', section: 'settings-section-warroza', pl: 'Monitorowanie warrozy', en: 'Varroa Monitoring' },
  { id: 'settings-tab-queen-rearing', section: 'settings-section-queen-rearing', pl: 'Hodowla matek', en: 'Queen Rearing' },
  { id: 'settings-tab-mating-apiaries', section: 'settings-section-trutowiska', pl: 'Trutowiska', en: 'Mating Apiaries' }
];

test.describe('Settings tabs - main settings view', { annotation: [{ type: 'openspec', description: 'openspec/changes/settings-expandable-to-tabs/specs/ui-ux-settings/spec.md — Pasek zakładek ustawień' }] }, () => {
  test('defaults to Public Profile, shows six tabs in order, and renders only the active tab content', async ({ page }) => {
    await bootMainSettings(page);

    const tabs = page.locator('[role="tablist"] [role="tab"]');
    await expect(tabs).toHaveCount(6);
    await expect(tabs).toHaveText(mainSettingsTabs.map((tab) => tab.pl));
    await expect(page.getByTestId('settings-tab-public-profile')).toHaveAttribute('role', 'tab');
    await expect(page.getByTestId('settings-tab-public-profile')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();

    for (const tab of mainSettingsTabs) {
      const tabButton = page.getByTestId(tab.id);
      await tabButton.click();
      await expect(tabButton).toHaveAttribute('aria-selected', 'true');
      await expect(page.getByTestId(tab.section)).toBeVisible();
      if (tab.id === 'settings-tab-general') {
        await expect(page.getByTestId('settings-section-prywatnosc')).toBeVisible();
      }
      for (const other of mainSettingsTabs) {
        if (other.id === tab.id) continue;
        await expect(page.getByTestId(other.id)).toHaveAttribute('aria-selected', 'false');
        await expect(page.getByTestId(other.section)).toHaveCount(0);
      }
    }
  });

  test('renders English tab labels', async ({ page }) => {
    await bootMainSettings(page, { language: 'en' });

    const tabs = page.locator('[role="tablist"] [role="tab"]');
    await expect(tabs).toHaveText(mainSettingsTabs.map((tab) => tab.en));
  });

  test('switching tabs writes nothing and re-entering Settings resets to Public Profile', async ({ page }) => {
    const initialState = await bootMainSettings(page);
    await installStorageWriteSpy(page);

    for (const tab of mainSettingsTabs) {
      await page.getByTestId(tab.id).click();
    }
    await expect(page.getByTestId('settings-tab-mating-apiaries')).toHaveAttribute('aria-selected', 'true');
    expect(await getState(page)).toEqual(initialState);
    expect(await getStorageWrites(page)).toEqual([]);

    await page.getByRole('button', { name: '← Powrót' }).click();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await expect(page.getByTestId('settings-tab-public-profile')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();
    await expect(page.getByTestId('settings-section-queen-rearing')).toHaveCount(0);
  });

  test('wraps at 375px with 44px targets, visible focus, keyboard activation, and readable dark mode', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    await bootMainSettings(page, { darkMode: true });

    const tabs = page.locator('[role="tablist"] [role="tab"]');
    await expect(tabs).toHaveCount(6);
    const boxes = await tabs.evaluateAll((elements) => elements.map((el) => {
      const rect = el.getBoundingClientRect();
      return { x: rect.x, right: rect.right, width: rect.width, height: rect.height, top: rect.top };
    }));
    for (const box of boxes) {
      expect(box.x).toBeGreaterThanOrEqual(-0.5);
      expect(box.right).toBeLessThanOrEqual(375.5);
      expect(box.width).toBeGreaterThanOrEqual(44);
      expect(box.height).toBeGreaterThanOrEqual(44);
    }
    const rows = new Set(boxes.map((box) => Math.round(box.top)));
    expect(rows.size).toBeGreaterThan(1);
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
    await expect(page.locator('html')).toHaveClass(/dark/);

    const activeBg = await page.getByTestId('settings-tab-public-profile').evaluate((el) => getComputedStyle(el).backgroundColor);
    const inactiveBg = await page.getByTestId('settings-tab-general').evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(activeBg).not.toBe('rgba(0, 0, 0, 0)');
    expect(inactiveBg).not.toBe('rgba(0, 0, 0, 0)');
    expect(activeBg).not.toBe(inactiveBg);

    const generalTab = page.getByTestId('settings-tab-general');
    await generalTab.focus();
    await expect(generalTab).toBeFocused();
    const focusStyle = await generalTab.evaluate((el) => ({
      boxShadow: getComputedStyle(el).boxShadow,
      outlineStyle: getComputedStyle(el).outlineStyle
    }));
    expect(focusStyle.boxShadow !== 'none' || focusStyle.outlineStyle !== 'none').toBe(true);

    const profileTab = page.getByTestId('settings-tab-public-profile');
    await page.keyboard.press('Tab');
    await expect(profileTab).toBeFocused();
    await page.keyboard.press('Enter');
    await expect(profileTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();
    await expect(page.getByTestId('settings-section-ogolne')).toHaveCount(0);

    const matingTab = page.getByTestId('settings-tab-mating-apiaries');
    await matingTab.focus();
    await page.keyboard.press('Space');
    await expect(matingTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('settings-section-trutowiska')).toBeVisible();
  });
});
