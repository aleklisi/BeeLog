const { test, expect } = require('@playwright/test');

function localDateString(date = new Date()) {
  const pad = n => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

function localDateOffset(offsetDays) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + offsetDays);
  return localDateString(date);
}

const baseHive = {
  id: 'hive-pollen',
  apiaryId: 'apiary-pollen',
  name: 'Ul Pyłkowy',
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
  queen: { hasOpalit: false, color: 'biały', number: '' },
  pollenTrap: 'dennicowy',
  pollenTrapSince: '',
  lastPollenCollectionDate: '',
  order: 0,
  korpusy: [{ id: 'k1', hasQueen: true, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: false
};

const secondHive = {
  ...baseHive,
  id: 'hive-pollen-2',
  name: 'Ul Drugi',
  order: 1
};

function pollenNote(id, date, grams) {
  return {
    id,
    text: [
      '[BeeLog pylek v1]',
      `[DATA] Data pobrania: ${date}`,
      `[ILOSC] Szacowana ilość: ${grams} g`,
      '[AUTOR] Autor: pollen@beelog.test'
    ].join('\n'),
    authorId: 'pollen-user',
    authorEmail: 'pollen@beelog.test',
    timestamp: date,
    timestampEpoch: 1767264000000,
    timestampDate: date,
    tags: ['pylek'],
    pollenCollection: true
  };
}

function apiaryWith(hives, extra = {}) {
  return {
    id: 'apiary-pollen',
    name: 'Pasieka Pyłkowa',
    apiaryType: 'towarowe',
    adminId: 'pollen-user',
    order: 0,
    pollenTrappingEnabled: true,
    hives,
    uliki: [],
    ...extra
  };
}

async function init(page, hives, notes, apiaryExtra = {}) {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } } };'
  }));
  await page.goto('/');
  const consent = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consent.isVisible()) await consent.click();

  const apiaries = [apiaryWith(hives, apiaryExtra)];
  const today = localDateString();
  const userSettings = {
    frameTypes: ['Wielkopolska'],
    enablePasieczyskaTowarowe: true,
    enableVarroaMonitoring: true,
    enableBreedingEvaluation: false,
    language: 'pl',
    darkMode: false
  };
  await page.evaluate(({ apiaries, hives, notes, today, userSettings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries,
      hives: { [apiaries[0].id]: hives },
      notes: notes || {},
      uliki: {},
      userSettings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
    window.__TODAY__ = today;
  }, { apiaries, hives, notes, today, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'pollen-user', email: 'pollen@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Pyłkowa');
}

async function openApiary(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pyłkowa/ })).toBeVisible();
}

async function openApiarySettings(page) {
  await openApiary(page);
  await page.getByTestId('commercial-hive-view-settings').click();
  await expect(page.getByTestId('apiary-settings-view')).toBeVisible();
}

async function openHive(page, name) {
  await page.getByTestId('commercial-hive-card').filter({ hasText: name }).locator('h3').click();
  await expect(page.getByRole('heading', { name: new RegExp(`Karta ula: Pasieka Pyłkowa\\/${name}`) })).toBeVisible();
}

async function getE2ENotes(page, hiveId) {
  return page.evaluate((id) => {
    const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
    return (state.notes && state.notes[id]) || [];
  }, hiveId);
}

test.describe('Poławianie pyłku w ulu towarowym (polawianie-pylku-ule-towarowe)', { annotation: [{ type: 'openspec', description: 'openspec/changes/polawianie-pylku-ule-towarowe/specs/polawianie-pylku-ule-towarowe/spec.md' }] }, () => {
  test('quick action "Pobrano pyłek" saves a 100 g note without popup, only with a trap set', async ({ page }) => {
    await init(page, [baseHive, { ...secondHive, pollenTrap: 'brak' }], {});
    await openApiary(page);
    await openHive(page, 'Ul Pyłkowy');

    const quick = page.getByTestId('hive-action-pobrano-pylek');
    await expect(quick).toBeVisible();
    await quick.click();

    await expect(page.getByTestId('hive-action-popup')).toHaveCount(0);
    await expect.poll(async () => (await getE2ENotes(page, 'hive-pollen')).length).toBe(1);
    const notes = await getE2ENotes(page, 'hive-pollen');
    expect(notes[0].text).toContain('[BeeLog pylek v1]');
    expect(notes[0].text).toContain(`[DATA] Data pobrania: ${localDateString()}`);
    expect(notes[0].text).toContain('100 g');
    expect(notes[0].tags).toEqual(['pylek']);
    expect(notes[0].pollenCollection).toBe(true);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pyłkowa/ })).toBeVisible();
    await openHive(page, 'Ul Drugi');
    await expect(page.getByTestId('hive-action-pobrano-pylek')).toHaveCount(0);
    await expect(page.getByTestId('hive-detail-tab-pollen')).toHaveCount(0);
  });

  test('pollen tab form saves a collection, validates future date and negative grams', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);
    await openHive(page, 'Ul Pyłkowy');
    await page.getByTestId('hive-detail-tab-pollen').click();

    await expect(page.getByTestId('pollen-form')).toBeVisible();
    await expect(page.getByTestId('pollen-form-date')).toHaveValue(localDateString());

    // Future date is rejected and creates no note.
    await page.getByTestId('pollen-form-date').fill(localDateOffset(1));
    await page.getByTestId('pollen-form-grams').fill('10');
    await page.getByTestId('pollen-form-save').click();
    await expect(page.getByTestId('pollen-form-error')).toContainText('przyszłości');
    expect(await getE2ENotes(page, 'hive-pollen')).toHaveLength(0);

    // Negative grams are rejected and create no note.
    await page.getByTestId('pollen-form-date').fill(localDateString());
    await page.getByTestId('pollen-form-grams').fill('-5');
    await page.getByTestId('pollen-form-save').click();
    await expect(page.getByTestId('pollen-form-error')).toContainText('ujemna');
    expect(await getE2ENotes(page, 'hive-pollen')).toHaveLength(0);

    // Valid collection with comma decimal separator is saved and listed.
    await page.getByTestId('pollen-form-grams').fill('250,5');
    await page.getByTestId('pollen-form-save').click();
    await expect.poll(async () => (await getE2ENotes(page, 'hive-pollen')).length).toBe(1);
    const notes = await getE2ENotes(page, 'hive-pollen');
    expect(notes[0].text).toContain('[BeeLog pylek v1]');
    expect(notes[0].text).toContain('250,5 g');
    expect(notes[0].tags).toEqual(['pylek']);
    expect(notes[0].pollenCollection).toBe(true);
    await expect(page.getByTestId('hive-special-notes')).toContainText('250,5 g');
  });

  test('apiary edit defaults intervals to 2/7, validates >= 1 and saves new values', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('2');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('7');

    await page.getByTestId('apiary-pollen-bottom-interval').fill('0');
    await settings.getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('apiary-pollen-interval-error')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toBeVisible();

    await page.getByTestId('apiary-pollen-bottom-interval').fill('3');
    await page.getByTestId('apiary-pollen-top-interval').fill('9');
    await settings.getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('3');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('9');

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenBottomTrapIntervalDays).toBe(3);
    expect(state.apiaries[0].pollenTopTrapIntervalDays).toBe(9);
  });

  test('overdue bottom trap shows (!) alert on the hive card and a collection clears it', async ({ page }) => {
    const overdueHive = {
      ...baseHive,
      pollenTrapSince: localDateOffset(-3),
      lastPollenCollectionDate: localDateOffset(-3)
    };
    await init(page, [overdueHive], {});
    await openApiary(page);

    await expect(page.getByTestId('commercial-hive-pollen-alert')).toBeVisible();

    await openHive(page, 'Ul Pyłkowy');
    await page.getByTestId('hive-action-pobrano-pylek').click();
    await expect.poll(async () => (await getE2ENotes(page, 'hive-pollen')).length).toBe(1);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pyłkowa/ })).toBeVisible();
    await expect(page.getByTestId('commercial-hive-pollen-alert')).toHaveCount(0);
  });

  test('apiary pollen subview shows chart, whole-season range and per-hive filter', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive, secondHive], {
      'hive-pollen': [pollenNote('p1', `${year}-05-10`, 250), pollenNote('p2', `${year}-06-01`, 100)],
      'hive-pollen-2': [pollenNote('p3', `${year}-05-20`, 80)]
    });
    await openApiary(page);

    await expect(page.getByTestId('commercial-hive-view-pollen')).toBeVisible();
    await page.getByTestId('commercial-hive-view-pollen').click();

    await expect(page.getByTestId('pollen-chart-view')).toBeVisible();
    await expect(page.getByTestId('pollen-chart-svg')).toBeVisible();
    await expect(page.getByTestId('pollen-chart-legend-hive-pollen')).toBeVisible();
    await expect(page.getByTestId('pollen-chart-legend-hive-pollen-2')).toBeVisible();

    // Per-hive filter narrows the series to the selected hive.
    await page.getByTestId('pollen-hive-select').selectOption('hive-pollen');
    await expect(page.getByTestId('pollen-chart-legend-hive-pollen')).toBeVisible();
    await expect(page.getByTestId('pollen-chart-legend-hive-pollen-2')).toHaveCount(0);

    await page.getByTestId('pollen-hive-select').selectOption('');
    await expect(page.getByTestId('pollen-chart-legend-hive-pollen-2')).toBeVisible();

    // Whole season sets 03-01..09-30 of the current year.
    await page.getByTestId('pollen-chart-date-clear').click().catch(() => {});
    await page.getByTestId('pollen-chart-whole-season').click();
    await expect(page.getByTestId('pollen-chart-date-from')).toHaveValue(`${year}-03-01`);
    await expect(page.getByTestId('pollen-chart-date-to')).toHaveValue(`${year}-09-30`);
    await expect(page.getByTestId('pollen-chart-svg')).toBeVisible();
  });

  test('toggle (wlaczanie-polawiania-pylku): disabled apiary hides all pollen surfaces, enabling restores them with data intact', async ({ page }) => {
    const year = new Date().getFullYear();
    const overdueHive = {
      ...baseHive,
      pollenTrapSince: localDateOffset(-3),
      lastPollenCollectionDate: localDateOffset(-3)
    };
    // No pollenTrappingEnabled field at all -> defaults to disabled (opt-in).
    await init(page, [overdueHive], {
      'hive-pollen': [pollenNote('p1', `${year}-05-10`, 250)]
    }, { pollenTrappingEnabled: undefined });
    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      delete state.apiaries[0].pollenTrappingEnabled;
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });

    // Settings tab: toggle unchecked, interval fields hidden; checking reveals them with defaults.
    await openApiarySettings(page);
    const toggle = page.getByTestId('apiary-pollen-trapping-toggle');
    await expect(toggle).not.toBeChecked();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveCount(0);
    await toggle.check();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('2');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('7');
    // Uncheck again before saving: fields hide immediately, validation does not block.
    await toggle.uncheck();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveCount(0);
    await page.getByTestId('apiary-settings-view').getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');

    // All pollen surfaces hidden despite the trap being set and overdue.
    await expect(page.getByTestId('commercial-hive-view-pollen')).toHaveCount(0);
    await page.getByTestId('commercial-hive-view-hives').click();
    await expect(page.getByTestId('commercial-hive-pollen-alert')).toHaveCount(0);
    await openHive(page, 'Ul Pyłkowy');
    await expect(page.getByTestId('hive-detail-tab-pollen')).toHaveCount(0);
    await expect(page.getByTestId('hive-action-pobrano-pylek')).toHaveCount(0);
    await page.getByTestId('hive-detail-tab-settings').click();
    await expect(page.getByTestId('hive-pollen-trap-select')).toHaveCount(0);
    // Historical pollen notes (with the pylek tag) stay visible in the main notes list.
    await page.getByTestId('hive-detail-tab-state').click();
    await expect(page.locator('.note-tag-chip').filter({ hasText: 'Pyłek' }).first()).toBeVisible();

    // Enable the toggle: surfaces and history return.
    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pyłkowa/ })).toBeVisible();
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toBeVisible();
    await openApiarySettings(page);
    await page.getByTestId('apiary-pollen-trapping-toggle').check();
    await page.getByTestId('apiary-settings-view').getByRole('button', { name: 'Zapisz' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);

    await expect(page.getByTestId('commercial-hive-view-pollen')).toBeVisible();
    await page.getByTestId('commercial-hive-view-hives').click();
    await expect(page.getByTestId('commercial-hive-pollen-alert')).toBeVisible();
    await page.getByTestId('commercial-hive-view-pollen').click();
    await expect(page.getByTestId('pollen-chart-svg')).toBeVisible();
    await page.getByTestId('commercial-hive-view-hives').click();
    await openHive(page, 'Ul Pyłkowy');
    await expect(page.getByTestId('hive-detail-tab-pollen')).toBeVisible();
    await expect(page.getByTestId('hive-action-pobrano-pylek')).toBeVisible();
    await page.getByTestId('hive-detail-tab-pollen').click();
    await expect(page.getByTestId('hive-special-notes')).toContainText('250 g');
  });

  test('toggle (wlaczanie-polawiania-pylku): disabling preserves saved intervals 3/5', async ({ page }) => {
    await init(page, [baseHive], {}, {
      pollenTrappingEnabled: true,
      pollenBottomTrapIntervalDays: 3,
      pollenTopTrapIntervalDays: 5
    });

    await openApiarySettings(page);
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toBeChecked();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('3');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('5');

    await page.getByTestId('apiary-pollen-trapping-toggle').uncheck();
    await page.getByTestId('apiary-settings-view').getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).not.toBeChecked();

    let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(false);
    expect(state.apiaries[0].pollenBottomTrapIntervalDays).toBe(3);
    expect(state.apiaries[0].pollenTopTrapIntervalDays).toBe(5);

    // Re-opening and re-enabling shows the preserved intervals again.
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toBeVisible();
    await openApiarySettings(page);
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).not.toBeChecked();
    await page.getByTestId('apiary-pollen-trapping-toggle').check();
    await expect(page.getByTestId('apiary-pollen-bottom-interval')).toHaveValue('3');
    await expect(page.getByTestId('apiary-pollen-top-interval')).toHaveValue('5');
    state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.notes['hive-pollen'] || []).toHaveLength(0);
  });

  test('toggle (wlaczanie-polawiania-pylku): no toggle for trutowisko nor in the create-apiary modal', async ({ page }) => {
    await init(page, [baseHive], {}, { apiaryType: 'trutowisko' });

    await page.getByTestId('apiary-card').locator('h3').click();
    await expect(page.getByRole('heading', { name: /Trutowisko: Pasieka Pyłkowa/ })).toBeVisible();
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByTestId('mating-apiary-settings-view')).toBeVisible();
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toHaveCount(0);
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toBeVisible();

    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await expect(page.getByTestId('apiary-pollen-trapping-toggle')).toHaveCount(0);
  });
});

test.describe('Zbiorcze włączanie poławiania pyłku w pasiece towarowej (zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej)', { annotation: [{ type: 'openspec', description: 'openspec/changes/zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej/specs/zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej/spec.md' }] }, () => {

  test('pusty selektor i nieaktywny przycisk przy otwarciu edycji pasieki towarowej', async ({ page }) => {
    await init(page, [baseHive, secondHive], {}, { hiveCount: 2 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-select')).toHaveValue('');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).toBeDisabled();
  });

  test('brak sekcji zbiorczej w trutowisku', async ({ page }) => {
    await init(page, [baseHive], {}, { apiaryType: 'trutowisko', hiveCount: 1 });
    await page.getByTestId('apiary-card').locator('h3').click();
    await expect(page.getByRole('heading', { name: /Trutowisko: Pasieka Pyłkowa/ })).toBeVisible();
    await page.getByTestId('trutowisko-view-settings').click();

    const settings = page.getByTestId('mating-apiary-settings-view');
    await expect(settings).toBeVisible();
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-select')).toHaveCount(0);
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).toHaveCount(0);
  });

  test('brak sekcji zbiorczej w modalu tworzenia pasieki', async ({ page }) => {
    await init(page, [baseHive], {}, { hiveCount: 2 });
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();

    const dialog = page.getByRole('dialog');
    await expect(dialog.getByTestId('apiary-bulk-pollen-trap-select')).toHaveCount(0);
    await expect(dialog.getByTestId('apiary-bulk-pollen-trap-apply')).toHaveCount(0);
    await dialog.getByRole('button', { name: 'Anuluj' }).click();
  });

  test('pusta pasieka (hiveCount = 0) — przycisk nieaktywny z komunikatem', async ({ page }) => {
    await init(page, [], {}, { hiveCount: 0 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-select')).toHaveValue('');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).toBeDisabled();
    await expect(settings.getByText('Pasieka nie ma jeszcze uli.')).toBeVisible();
  });

  test('Dennicowy → dialog z liczbą uli → potwierdzenie → wszystkie ule dennicowy, daty ustawione, pollenTrappingEnabled = true', async ({ page }) => {
    await init(page, [baseHive, { ...secondHive, pollenTrap: 'brak' }], {}, { hiveCount: 2 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('dennicowy');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).not.toBeDisabled();
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await expect(confirm).toBeVisible();
    await expect(confirm.getByTestId('apiary-bulk-pollen-trap-confirm')).toBeFocused();
    await expect(confirm).toContainText('Pasieka: Pasieka Pyłkowa');
    await expect(confirm).toContainText('Poławiacz: Dennicowy');
    await expect(confirm).toContainText('Liczba uli: 2');
    await confirm.getByRole('button', { name: 'Zastosuj' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);
    const hives = state.hives['apiary-pollen'];
    expect(hives).toHaveLength(2);
    expect(hives[0].pollenTrap).toBe('dennicowy');
    expect(hives[0].pollenTrapSince).toBe('');
    expect(hives[0].lastPollenCollectionDate).toBe('');
    expect(hives[1].pollenTrap).toBe('dennicowy');
    expect(hives[1].pollenTrapSince).toBe(localDateString());
  });

  test('ten sam typ nie resetuje dat (idempotencja)', async ({ page }) => {
    await init(page, [{ ...baseHive, pollenTrap: 'dennicowy', pollenTrapSince: '2026-06-01' }], {}, { hiveCount: 1 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('dennicowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await confirm.getByRole('button', { name: 'Zastosuj' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const hives = state.hives['apiary-pollen'];
    expect(hives[0].pollenTrap).toBe('dennicowy');
    expect(hives[0].pollenTrapSince).toBe('2026-06-01');
  });

  test('zmieniony typ resetuje pollenTrapSince i czyści lastPollenCollectionDate', async ({ page }) => {
    await init(page, [{ ...baseHive, pollenTrap: 'dennicowy', pollenTrapSince: '2026-06-01', lastPollenCollectionDate: '2026-06-05' }], {}, { hiveCount: 1 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('powałkowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await confirm.getByRole('button', { name: 'Zastosuj' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const hives = state.hives['apiary-pollen'];
    expect(hives[0].pollenTrap).toBe('powałkowy');
    expect(hives[0].pollenTrapSince).toBe(localDateString());
    expect(hives[0].lastPollenCollectionDate).toBe('');
  });

  test('Brak → wszystkie ule wyczyszczone, pollenTrappingEnabled = false', async ({ page }) => {
    await init(page, [{ ...baseHive, pollenTrap: 'dennicowy', pollenTrapSince: '2026-06-01', lastPollenCollectionDate: '2026-06-05' }], {}, { hiveCount: 1 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('brak');
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).not.toBeDisabled();
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await expect(confirm).toContainText('Poławiacz: Brak (wyłącz na całej pasiece)');
    await confirm.getByRole('button', { name: 'Wyłącz poławiacz' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(false);
    const hives = state.hives['apiary-pollen'];
    expect(hives[0].pollenTrap).toBe('brak');
    expect(hives[0].pollenTrapSince).toBe('');
    expect(hives[0].lastPollenCollectionDate).toBe('');
  });

  test('Anulowanie w dialogu nie zmienia stanu', async ({ page }) => {
    await init(page, [baseHive], {}, { hiveCount: 1 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('powałkowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await confirm.getByRole('button', { name: 'Anuluj' }).click();
    await expect(confirm).toHaveCount(0);
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).toBeFocused();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);
    expect(state.hives['apiary-pollen'][0].pollenTrap).toBe('dennicowy');
  });

  test('Escape zamyka dialog bez zapisu i przywraca fokus', async ({ page }) => {
    await init(page, [baseHive], {}, { hiveCount: 1 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('powałkowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await expect(confirm).toBeVisible();
    await page.waitForFunction(() => {
      const active = document.activeElement;
      return active !== null && active.closest('[data-testid="apiary-bulk-pollen-trap-confirm-dialog"]') !== null;
    });
    await page.keyboard.press('Escape');
    await expect(confirm).toHaveCount(0);
    await expect(settings.getByTestId('apiary-bulk-pollen-trap-apply')).toBeFocused();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);
    expect(state.hives['apiary-pollen'][0].pollenTrap).toBe('dennicowy');
  });

  test('wszystkie ule są aktualizowane (także poza pierwszą stroną paginacji)', async ({ page }) => {
    const hives = [
      baseHive,
      ...Array.from({ length: 50 }, (_, i) => ({
        ...baseHive,
        id: `hive-${i + 2}`,
        name: `Ul ${i + 2}`,
        order: i + 1,
        pollenTrap: 'brak'
      }))
    ];
    await init(page, hives, {}, { hiveCount: 51 });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('powałkowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await expect(confirm).toContainText('Liczba uli: 51');
    await confirm.getByRole('button', { name: 'Zastosuj' }).click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const hivesState = state.hives['apiary-pollen'];
    expect(hivesState).toHaveLength(51);
    for (const h of hivesState) {
      expect(h.pollenTrap).toBe('powałkowy');
      expect(h.pollenTrapSince).toBe(localDateString());
    }
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);
  });

  test('operacja nie dotyka uli ani bramki innej pasieki', async ({ page }) => {
    await init(page, [baseHive], {}, { hiveCount: 1 });
    await page.evaluate((otherHive) => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      state.apiaries.push({
        id: 'apiary-other',
        name: 'Inna Pasieka',
        apiaryType: 'towarowe',
        adminId: 'pollen-user',
        order: 1,
        pollenTrappingEnabled: false,
        hives: [],
        uliki: []
      });
      state.hives['apiary-other'] = [{ ...otherHive, id: 'hive-other', apiaryId: 'apiary-other', name: 'Ul Inny' }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
      window.app.ports.apiariesReceived.send(state.apiaries);
    }, { ...baseHive, pollenTrap: 'powałkowy', pollenTrapSince: '2026-06-01' });
    await expect(page.getByTestId('apiary-card')).toHaveCount(2);

    await page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Pyłkowa' }).locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pyłkowa/ })).toBeVisible();
    await page.getByTestId('commercial-hive-view-settings').click();
    const settings = page.getByTestId('apiary-settings-view');
    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('dennicowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();
    await page.getByTestId('apiary-bulk-pollen-trap-confirm').click();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const otherApiary = state.apiaries.find(a => a.id === 'apiary-other');
    expect(otherApiary.pollenTrappingEnabled).toBe(false);
    const otherHive = state.hives['apiary-other'][0];
    expect(otherHive.pollenTrap).toBe('powałkowy');
    expect(otherHive.pollenTrapSince).toBe('2026-06-01');
    expect(state.apiaries.find(a => a.id === 'apiary-pollen').pollenTrappingEnabled).toBe(true);
  });

  test('synchronizacja checkboxa po zastosowaniu — późniejszy „Zapisz” nie cofa bramki', async ({ page }) => {
    await init(page, [baseHive], {}, { hiveCount: 1, pollenTrappingEnabled: false });
    await openApiarySettings(page);

    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings.getByTestId('apiary-pollen-trapping-toggle')).not.toBeChecked();

    await settings.getByTestId('apiary-bulk-pollen-trap-select').selectOption('dennicowy');
    await settings.getByTestId('apiary-bulk-pollen-trap-apply').click();

    const confirm = page.getByTestId('apiary-bulk-pollen-trap-confirm-dialog');
    await confirm.getByRole('button', { name: 'Zastosuj' }).click();

    await expect(settings.getByTestId('apiary-pollen-trapping-toggle')).toBeChecked();

    await settings.getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await expect(settings.getByTestId('apiary-pollen-trapping-toggle')).toBeChecked();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.apiaries[0].pollenTrappingEnabled).toBe(true);
  });
});
