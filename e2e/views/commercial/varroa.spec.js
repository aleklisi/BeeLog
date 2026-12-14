const { test, expect } = require('@playwright/test');

const baseHive = {
  id: 'hive-varroa',
  apiaryId: 'apiary-varroa',
  name: 'Ul Warrozy',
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
  pollenTrap: 'brak',
  order: 0,
  korpusy: [{ id: 'k1', hasQueen: true, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: true
};

const historyHive = {
  ...baseHive,
  id: 'hive-history',
  name: 'Ul Historyczny',
  order: 1,
  varroaMonitoringEnabled: false
};

function dropNote(id, removalDate, result) {
  return {
    id,
    text: [
      '[BeeLog warroza v1]',
      '[METODA] osyp',
      '[DATA-WSADZENIA] 2026-04-30',
      `[DATA-WYJECIA] ${removalDate}`,
      '[DNI] 1',
      `[ROZTOCZE] ${result}`,
      `[WYNIK] ${result}`
    ].join('\n'),
    authorId: 'varroa-user',
    authorEmail: 'varroa@beelog.test',
    timestamp: '1.05.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: '2026-05-01',
    tags: ['varroa'],
    varroaMeasurement: true
  };
}

function apiaryWith(hives) {
  return {
    id: 'apiary-varroa',
    name: 'Pasieka Warrozy',
    apiaryType: 'towarowe',
    adminId: 'varroa-user',
    order: 0,
    varroaMonitoringMethod: 'osyp',
    hives,
    uliki: []
  };
}

async function init(page, hives, notes) {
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

  const apiaries = [apiaryWith(hives)];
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
  await page.evaluate(({ apiaries, hives, notes, userSettings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries,
      hives: { [apiaries[0].id]: hives },
      notes: notes || {},
      uliki: {},
      userSettings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
  }, { apiaries, hives, notes, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'varroa-user', email: 'varroa@beelog.test' }));
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Warrozy');
}

async function openApiary(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
}

async function openHive(page, name) {
  await page.getByTestId('commercial-hive-card').filter({ hasText: name }).locator('h3').click();
  await expect(page.getByRole('heading', { name: new RegExp(`Karta Ula: ${name}`) })).toBeVisible();
}

test.describe('HiveListView (warroza)', { annotation: [{ type: 'openspec', description: 'openspec/specs/varroa-monitoring/spec.md — Per-hive monitoring opt-in' }] }, () => {
  test('apiary chart collects varroa data from all hives, even without the per-hive flag', async ({ page }) => {
    await init(page, [baseHive, historyHive], {
      [historyHive.id]: [dropNote('m1', '2026-05-01', 4), dropNote('m2', '2026-05-15', 8)]
    });
    await openApiary(page);

    await expect(page.getByTestId('commercial-hive-view-varroa')).toBeVisible();
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-save-measurement')).toHaveCount(0);
    await expect(page.getByTestId('varroa-hive-select')).toHaveCount(0);
    await expect(page.getByTestId('varroa-refresh')).toHaveCount(0);

    const chartInfo = page.getByTestId('varroa-chart-info');
    await expect(chartInfo).toBeVisible();
    await expect(chartInfo).toHaveText('i');
    await expect(chartInfo).toHaveAttribute('title', /Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki/);
    await expect(page.locator('text=Wykres zbiera pomiary warrozy ze wszystkich uli')).toHaveCount(0);

    await expect(page.getByTestId('varroa-line-legend')).toBeVisible();
    await expect(page.getByTestId('varroa-legend-measurement')).toContainText('Pojedynczy pomiar warrozy');
    await expect(page.getByTestId('varroa-legend-trend')).toContainText('Trend wykładniczy ula');
    await expect(page.getByTestId('varroa-legend-line-sample')).toHaveCount(1);
    await expect(page.getByTestId('varroa-legend-point-sample').first()).toBeVisible();
    await expect(page.getByTestId('varroa-legend-reference-3w')).toHaveCount(0);
    await expect(page.getByTestId('varroa-legend-reference-4w')).toHaveCount(0);

    await page.getByTestId('varroa-chart-date-from').fill('2026-05-01');
    await page.getByTestId('varroa-chart-date-to').fill('2026-05-31');
    const xTicks = await page.getByTestId('varroa-axis-x-tick').allTextContents();
    expect(xTicks[0]).toBe('1.5.2026');
    expect(xTicks[xTicks.length - 1]).toBe('31.5.2026');

    const legendHive = page.getByTestId('varroa-legend-hive').filter({ hasText: 'Ul Historyczny' });
    await expect(legendHive).toBeVisible();
    await legendHive.click();
    await expect(legendHive).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('varroa-legend-reference-3w')).toContainText('co 3 tygodnie');
    await expect(page.getByTestId('varroa-legend-reference-4w')).toContainText('co 4 tygodnie');
    await page.getByTestId('varroa-legend-all').click();
    await expect(legendHive).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('varroa-legend-reference-3w')).toHaveCount(0);
  });

  test('new measurement is added in the hive card section for that hive only', async ({ page }) => {
    await init(page, [baseHive, historyHive], {});
    await openApiary(page);
    await openHive(page, 'Ul Historyczny');

    await expect(page.getByTestId('hive-section-toggle-varroa')).toHaveCount(0);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await openHive(page, 'Ul Warrozy');

    const sectionToggle = page.getByTestId('hive-section-toggle-varroa');
    await expect(sectionToggle).toBeVisible();
    await expect(sectionToggle).toHaveAttribute('aria-expanded', 'false');
    await sectionToggle.click();
    await expect(sectionToggle).toHaveAttribute('aria-expanded', 'true');

    await expect(page.getByTestId('varroa-monitoring-section')).toBeVisible();
    await expect(page.getByTestId('hive-varroa-method')).toBeVisible();
    await expect(page.getByTestId('hive-varroa-method')).toHaveValue('osyp');
    await expect(page.getByTestId('varroa-removal-date')).toBeVisible();

    await page.getByTestId('varroa-insertion-date').fill('2026-06-01');
    await page.getByTestId('varroa-removal-date').fill('2026-06-06');
    await page.getByTestId('varroa-mite-count').fill('60');
    await page.getByTestId('varroa-save-measurement').click();

    await expect(page.getByTestId('varroa-form-error')).toHaveCount(0);
    await expect(page.getByTestId('varroa-mite-count')).toHaveValue('');
    await expect(page.locator('text=[WYNIK] 12')).toBeVisible();

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await page.getByTestId('commercial-hive-view-varroa').click();
    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-legend-hive').filter({ hasText: 'Ul Warrozy' })).toBeVisible();
  });

  test('powder method can be selected in the apiary edit window and switches the hive form', async ({ page }) => {
    await init(page, [baseHive], {});

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      state.apiaries.push({
        id: 'apiary-mating',
        name: 'Trutowisko Testowe',
        apiaryType: 'trutowisko',
        adminId: 'varroa-user',
        order: 1,
        varroaMonitoringMethod: 'osyp',
        hives: [],
        uliki: []
      });
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
      window.app.ports.apiariesReceived.send(state.apiaries);
    });
    await expect(page.getByTestId('apiary-card').filter({ hasText: 'Trutowisko Testowe' })).toBeVisible();
    await page.getByTestId('apiary-card').filter({ hasText: 'Trutowisko Testowe' }).getByRole('button', { name: 'Edytuj' }).click();
    await expect(page.getByTestId('apiary-varroa-method')).toHaveCount(0);
    await page.getByRole('button', { name: 'Anuluj' }).click();

    await page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Warrozy' }).getByRole('button', { name: 'Edytuj' }).click();
    const methodSelect = page.getByTestId('apiary-varroa-method');
    await expect(methodSelect).toBeVisible();
    await expect(methodSelect).toHaveValue('osyp');
    await methodSelect.selectOption('na100pszczol');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await expect(methodSelect).toBeHidden();

    const savedMethod = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.id === 'apiary-varroa').varroaMonitoringMethod);
    expect(savedMethod).toBe('na100pszczol');

    await page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Warrozy' }).locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await openHive(page, 'Ul Warrozy');
    await page.getByTestId('hive-section-toggle-varroa').click();

    await expect(page.getByTestId('hive-varroa-method')).toHaveValue('na100pszczol');
    await expect(page.getByTestId('varroa-bee-count')).toBeVisible();
    await expect(page.getByTestId('varroa-removal-date')).toHaveCount(0);

    await page.getByTestId('varroa-date').fill('2026-06-01');
    await page.getByTestId('varroa-bee-count').fill('300');
    await page.getByTestId('varroa-mite-count').fill('5');
    await page.getByTestId('varroa-save-measurement').click();

    await expect(page.getByTestId('varroa-form-error')).toHaveCount(0);
    await expect(page.locator('text=[WYNIK] 2')).toBeVisible();
  });

  test('enabling varroa monitoring for a hive persists without a measurement', async ({ page }) => {
    const unmonitoredHive = { ...baseHive, varroaMonitoringEnabled: false };
    await init(page, [unmonitoredHive], {});
    await openApiary(page);
    await openHive(page, 'Ul Warrozy');

    await expect(page.getByTestId('hive-section-toggle-varroa')).toHaveCount(0);
    await page.getByTestId('hive-section-toggle-settings').click();
    const toggle = page.getByTestId('hive-varroa-monitoring-toggle');
    await expect(toggle).not.toBeChecked();
    await toggle.check();

    await expect(page.getByTestId('hive-section-toggle-varroa')).toBeVisible();
    const savedFlag = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).hives['apiary-varroa'].find(h => h.id === 'hive-varroa').varroaMonitoringEnabled);
    expect(savedFlag).toBe(true);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await openHive(page, 'Ul Warrozy');

    await page.getByTestId('hive-section-toggle-settings').click();
    await expect(page.getByTestId('hive-varroa-monitoring-toggle')).toBeChecked();
    await expect(page.getByTestId('hive-section-toggle-varroa')).toBeVisible();

    // Fresh load (as after a restart / new snapshot): the flag must come back
    // from stored state with no measurement note ever created for this hive.
    await page.reload();
    const consentAfterReload = page.getByRole('button', { name: 'Tylko niezbędne' });
    if (await consentAfterReload.isVisible()) await consentAfterReload.click();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'varroa-user', email: 'varroa@beelog.test' }));
    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      window.app.ports.apiariesReceived.send(state.apiaries);
    });
    // Po ponownym zalogowaniu widokiem domyślnym jest To-Do — wróć do listy.
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Warrozy');
    await openApiary(page);
    await openHive(page, 'Ul Warrozy');

    await page.getByTestId('hive-section-toggle-settings').click();
    await expect(page.getByTestId('hive-varroa-monitoring-toggle')).toBeChecked();
    await expect(page.getByTestId('hive-section-toggle-varroa')).toBeVisible();
    const measurementNotes = await page.evaluate(() => (JSON.parse(localStorage.getItem('__E2E_STATE__')).notes['hive-varroa'] || []).filter(n => n.varroaMeasurement === true));
    expect(measurementNotes).toHaveLength(0);
  });

  test('assessment method can be selected directly in the hive (family) card', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);
    await openHive(page, 'Ul Warrozy');
    await page.getByTestId('hive-section-toggle-varroa').click();

    const methodSelect = page.getByTestId('hive-varroa-method');
    await expect(methodSelect).toBeVisible();
    await expect(methodSelect).toHaveValue('osyp');
    await expect(page.getByTestId('varroa-removal-date')).toBeVisible();

    await methodSelect.selectOption('na100pszczol');

    await expect(page.getByTestId('varroa-bee-count')).toBeVisible();
    await expect(page.getByTestId('varroa-removal-date')).toHaveCount(0);
    const savedMethod = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.id === 'apiary-varroa').varroaMonitoringMethod);
    expect(savedMethod).toBe('na100pszczol');

    await page.getByTestId('varroa-date').fill('2026-06-01');
    await page.getByTestId('varroa-bee-count').fill('300');
    await page.getByTestId('varroa-mite-count').fill('5');
    await page.getByTestId('varroa-save-measurement').click();

    await expect(page.getByTestId('varroa-form-error')).toHaveCount(0);
    await expect(page.locator('text=[WYNIK] 2')).toBeVisible();
  });

});
