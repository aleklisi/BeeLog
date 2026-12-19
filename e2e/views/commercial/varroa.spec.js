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

function powderNote(id, date, result) {
  return {
    id,
    text: [
      '[BeeLog warroza v1]',
      '[METODA] na100pszczol',
      `[DATA] ${date}`,
      '[PSZCZOLY] 300',
      '[ROZTOCZE] 5',
      `[WYNIK] ${result}`
    ].join('\n'),
    authorId: 'varroa-user',
    authorEmail: 'varroa@beelog.test',
    timestamp: '1.06.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: date,
    tags: ['varroa'],
    varroaMeasurement: true
  };
}

function apiaryWith(hives, method = 'osyp') {
  return {
    id: 'apiary-varroa',
    name: 'Pasieka Warrozy',
    apiaryType: 'towarowe',
    adminId: 'varroa-user',
    order: 0,
    varroaMonitoringMethod: method,
    hives,
    uliki: []
  };
}

async function init(page, hives, notes, method = 'osyp') {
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

  const apiaries = [apiaryWith(hives, method)];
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
  await expect(page.getByRole('heading', { name: new RegExp(`Karta ula: Pasieka Warrozy\\/${name}`) })).toBeVisible();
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

    await expect(page.getByTestId('varroa-data-table')).toHaveCount(1);
    const hiddenTableWrapper = page.getByTestId('varroa-data-table-wrapper');
    await expect(hiddenTableWrapper).toHaveCSS('position', 'absolute');
    await expect(hiddenTableWrapper).toHaveCSS('width', '1px');
    await expect(hiddenTableWrapper).toHaveCSS('height', '1px');
    await expect(hiddenTableWrapper).toHaveCSS('overflow', 'hidden');
    await expect(hiddenTableWrapper).toHaveCSS('clip', 'rect(0px, 0px, 0px, 0px)');

    const chartInfo = page.getByTestId('varroa-chart-info');
    await expect(chartInfo).toBeVisible();
    await expect(chartInfo).toHaveText('i');
    await expect(chartInfo).toHaveAttribute('title', /Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki/);
    await expect(chartInfo).toHaveAttribute('title', /Wszystkie serie widoczne\. Oczekiwane podwojenie populacji to 3–4 tygodnie\. Kliknij nazwę ula w legendzie, aby filtrować\./);
    await expect(chartInfo).toHaveAttribute('title', /Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień \(wspólne dla wszystkich pasieczysk\), interpolowane między miesiącami\./);
    await expect(page.locator('text=Wykres zbiera pomiary warrozy ze wszystkich uli')).toHaveCount(0);

    await expect(page.getByTestId('varroa-line-legend')).toBeVisible();
    await expect(page.getByTestId('varroa-legend-measurement')).toContainText('Pojedynczy pomiar warrozy');
    await expect(page.getByTestId('varroa-legend-trend')).toContainText('Trend wykładniczy ula');
    const lineSampleCount = await page.getByTestId('varroa-legend-line-sample').count();
    expect(lineSampleCount).toBeGreaterThan(1);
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

    await expect(page.getByTestId('hive-detail-tab-varroa')).toHaveCount(0);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await openHive(page, 'Ul Warrozy');

    const varroaTab = page.getByTestId('hive-detail-tab-varroa');
    await expect(varroaTab).toBeVisible();
    await expect(varroaTab).toHaveAttribute('aria-selected', 'false');
    await varroaTab.click();
    await expect(varroaTab).toHaveAttribute('aria-selected', 'true');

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

  test('treatment efficacy is calculated from closest existing measurements', async ({ page }) => {
    test.info().annotations.push({ type: 'openspec', description: 'openspec/changes/skutecznosc-leczenia-warrozy/specs/skutecznosc-leczenia-warrozy/spec.md — Automatyczny dobór najbliższych pomiarów tej samej metody przed i po zabiegu' });
    await init(page, [baseHive], {
      [baseHive.id]: [
        {
          id: 'm-before',
          text: [
            '[BeeLog warroza v1]',
            '[METODA] osyp',
            '[DATA-WSADZENIA] 2026-05-01',
            '[DATA-WYJECIA] 2026-05-08',
            '[DNI] 7',
            '[ROZTOCZE] 84',
            '[WYNIK] 12'
          ].join('\n'),
          authorId: 'varroa-user',
          authorEmail: 'varroa@beelog.test',
          timestamp: '1.05.2026, 10:00:00',
          timestampEpoch: 1767264000000,
          timestampDate: '2026-05-08',
          tags: ['varroa'],
          varroaMeasurement: true
        },
        {
          id: 'm-after',
          text: [
            '[BeeLog warroza v1]',
            '[METODA] osyp',
            '[DATA-WSADZENIA] 2026-05-15',
            '[DATA-WYJECIA] 2026-05-22',
            '[DNI] 7',
            '[ROZTOCZE] 21',
            '[WYNIK] 3'
          ].join('\n'),
          authorId: 'varroa-user',
          authorEmail: 'varroa@beelog.test',
          timestamp: '15.05.2026, 10:00:00',
          timestampEpoch: 1768464000000,
          timestampDate: '2026-05-22',
          tags: ['varroa'],
          varroaMeasurement: true
        },
        {
          id: 'treatment-1',
          text: [
            '[BeeLog leczenie v1]',
            '[ZABIEG] Sublimacja kwasu szczawiowego',
            '[TYP] oxalic_acid',
            '[DATA] 2026-05-10'
          ].join('\n'),
          authorId: 'varroa-user',
          authorEmail: 'varroa@beerlog.test',
          timestamp: '10.05.2026, 10:00:00',
          timestampEpoch: 1768032000000,
          timestampDate: '2026-05-10',
          tags: ['leczenie'],
          varroaMeasurement: false
        }
      ]
    });
    await openApiary(page);
    await openHive(page, 'Ul Warrozy');
    await page.getByTestId('hive-detail-tab-varroa').click();

    // No manual before/after treatment measurement forms
    await expect(page.getByTestId('varroa-treatment-section')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-before-summary')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-after-summary')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-before-save')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-after-save')).toHaveCount(0);

    // Standard measurement form is present
    await expect(page.getByTestId('varroa-monitoring-section')).toBeVisible();
    await expect(page.getByTestId('varroa-save-measurement')).toBeVisible();

    // Efficacy computed from closest measurements of the same method
    await expect(page.getByText('Skuteczność: 75%')).toBeVisible();
  });

  test('chart marks one-day and multi-day varroa treatments within the selected date range', async ({ page }) => {
    test.info().annotations.push({ type: 'openspec', description: 'openspec/changes/skutecznosc-leczenia-warrozy/specs/skutecznosc-leczenia-warrozy/spec.md — Zaznaczenie zabiegów leczenia na wykresie monitorowania warrozy' });
    await init(page, [baseHive], {
      [baseHive.id]: [
        dropNote('m1', '2026-06-01', 2),
        dropNote('m2', '2026-06-25', 4),
        {
          id: 'treatment-one-day',
          text: [
            '[BeeLog leczenie v1]',
            '[ZABIEG] Sublimacja kwasu szczawiowego',
            '[TYP] oxalic_acid',
            '[DATA] 2026-06-10'
          ].join('\n'),
          authorId: 'varroa-user',
          authorEmail: 'varroa@beelog.test',
          timestamp: '10.06.2026, 10:00:00',
          timestampEpoch: 1781085600000,
          timestampDate: '2026-06-10',
          tags: ['leczenie'],
          varroaTreatment: true,
          stripsRemoved: false,
          stripsRemovedDate: ''
        },
        {
          id: 'treatment-range',
          text: [
            '[BeeLog leczenie v1]',
            '[ZABIEG] Zastosowanie pasków',
            '[TYP] strips',
            '[DATA-OD] 2026-06-05',
            '[DATA-DO] 2026-06-20'
          ].join('\n'),
          authorId: 'varroa-user',
          authorEmail: 'varroa@beelog.test',
          timestamp: '5.06.2026, 10:00:00',
          timestampEpoch: 1780653600000,
          timestampDate: '2026-06-05',
          tags: ['leczenie'],
          varroaTreatment: true,
          stripsRemoved: false,
          stripsRemovedDate: ''
        }
      ]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-marker')).toHaveCount(1);
    await expect(page.getByTestId('varroa-treatment-marker')).toHaveAttribute('data-date', '2026-06-10');
    await expect(page.getByTestId('varroa-treatment-range')).toHaveCount(1);
    await expect(page.getByTestId('varroa-treatment-range')).toHaveAttribute('data-start', '2026-06-05');
    await expect(page.getByTestId('varroa-treatment-range')).toHaveAttribute('data-end', '2026-06-20');
    await expect(page.getByTestId('varroa-legend-treatment-marker')).toContainText('Zabieg leczenia warrozy (jednodniowy)');
    await expect(page.getByTestId('varroa-legend-treatment-range')).toContainText('Zabieg leczenia warrozy (okres od–do)');

    await page.getByTestId('varroa-chart-date-from').fill('2026-06-25');
    await page.getByTestId('varroa-chart-date-to').fill('2026-06-30');
    await expect(page.getByTestId('varroa-treatment-marker')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-range')).toHaveCount(0);
    await expect(page.getByTestId('varroa-legend-treatment-marker')).toHaveCount(0);
    await expect(page.getByTestId('varroa-legend-treatment-range')).toHaveCount(0);
  });

  test('powder method can be selected in the apiary settings tab and switches the hive form', async ({ page }) => {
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
    await page.getByTestId('apiary-card').filter({ hasText: 'Trutowisko Testowe' }).locator('h3').click();
    await expect(page.getByRole('heading', { name: /Trutowisko: Trutowisko Testowe/ })).toBeVisible();
    await page.getByTestId('trutowisko-view-settings').click();
    await expect(page.getByTestId('mating-apiary-settings-view')).toBeVisible();
    await expect(page.getByTestId('apiary-varroa-method')).toHaveCount(0);
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Warrozy' })).toBeVisible();

    await page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Warrozy' }).locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await page.getByTestId('commercial-hive-view-settings').click();
    const methodSelect = page.getByTestId('apiary-varroa-method');
    await expect(methodSelect).toBeVisible();
    await expect(methodSelect).toHaveValue('osyp');
    await methodSelect.selectOption('na100pszczol');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByTestId('commercial-hive-view-settings')).toHaveAttribute('aria-pressed', 'true');
    await expect(methodSelect).toHaveValue('na100pszczol');

    const savedMethod = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.id === 'apiary-varroa').varroaMonitoringMethod);
    expect(savedMethod).toBe('na100pszczol');

    await page.getByTestId('commercial-hive-view-hives').click();
    await expect(page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul Warrozy' })).toBeVisible();
    await openHive(page, 'Ul Warrozy');
    await page.getByTestId('hive-detail-tab-varroa').click();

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

    await expect(page.getByTestId('hive-detail-tab-varroa')).toHaveCount(0);
    await page.getByTestId('hive-detail-tab-settings').click();
    const toggle = page.getByTestId('hive-varroa-monitoring-toggle');
    await expect(toggle).not.toBeChecked();
    await toggle.check();

    await expect(page.getByTestId('hive-detail-tab-varroa')).toBeVisible();
    const savedFlag = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).hives['apiary-varroa'].find(h => h.id === 'hive-varroa').varroaMonitoringEnabled);
    expect(savedFlag).toBe(true);

    await page.getByRole('button', { name: /Powrót/ }).click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Warrozy/ })).toBeVisible();
    await openHive(page, 'Ul Warrozy');

    await page.getByTestId('hive-detail-tab-settings').click();
    await expect(page.getByTestId('hive-varroa-monitoring-toggle')).toBeChecked();
    await expect(page.getByTestId('hive-detail-tab-varroa')).toBeVisible();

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

    await page.getByTestId('hive-detail-tab-settings').click();
    await expect(page.getByTestId('hive-varroa-monitoring-toggle')).toBeChecked();
    await expect(page.getByTestId('hive-detail-tab-varroa')).toBeVisible();
    const measurementNotes = await page.evaluate(() => (JSON.parse(localStorage.getItem('__E2E_STATE__')).notes['hive-varroa'] || []).filter(n => n.varroaMeasurement === true));
    expect(measurementNotes).toHaveLength(0);
  });

  test('assessment method can be selected directly in the hive (family) card', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);
    await openHive(page, 'Ul Warrozy');
    await page.getByTestId('hive-detail-tab-varroa').click();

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

  test('chart draws configured threshold lines and zones for the apiary method', async ({ page }) => {
    await init(page, [baseHive], {
      [baseHive.id]: [dropNote('t1', '2026-06-01', 1), dropNote('t2', '2026-06-15', 2)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-threshold-safe-line')).toBeVisible();
    await expect(page.getByTestId('varroa-threshold-alarm-line')).toBeVisible();
    await expect(page.getByTestId('varroa-threshold-zone-safe')).toHaveCount(1);
    await expect(page.getByTestId('varroa-threshold-zone-warning')).toHaveCount(1);
    await expect(page.getByTestId('varroa-threshold-zone-danger')).toHaveCount(1);

    await expect(page.getByTestId('varroa-legend-threshold-safe')).toContainText('Bezpieczny próg porażenia (szt./dzień)');
    await expect(page.getByTestId('varroa-legend-threshold-alarm')).toContainText('Próg alarmowy (szt./dzień)');
    await expect(page.getByTestId('varroa-legend-zone-safe')).toContainText('Strefa bezpieczna');
    await expect(page.getByTestId('varroa-legend-zone-warning')).toContainText('Strefa ostrzegawcza');
    await expect(page.getByTestId('varroa-legend-zone-danger')).toContainText('Strefa ryzyka');
    await expect(page.getByTestId('varroa-chart-description')).toContainText('wspólne dla wszystkich pasieczysk');

    const yTicks = await page.getByTestId('varroa-axis-y-tick').allTextContents();
    expect(yTicks).toContain('4');
  });

  test('chart threshold legend follows the powder test unit of the apiary', async ({ page }) => {
    await init(page, [baseHive], {
      [baseHive.id]: [powderNote('p1', '2026-06-01', 2), powderNote('p2', '2026-06-15', 2)]
    }, 'na100pszczol');
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-legend-threshold-safe')).toContainText('Bezpieczny próg porażenia (%)');
    await expect(page.getByTestId('varroa-legend-threshold-alarm')).toContainText('Próg alarmowy (%)');
    await expect(page.getByTestId('varroa-threshold-alarm-line')).toBeVisible();

    const yTicks = await page.getByTestId('varroa-axis-y-tick').allTextContents();
    expect(yTicks).toContain('4');
  });

  test('chart method preview selector switches method without changing the apiary method', async ({ page }) => {
    await init(page, [baseHive], {
      [baseHive.id]: [
        dropNote('t1', '2026-06-01', 1),
        dropNote('t2', '2026-06-15', 2),
        powderNote('p1', '2026-06-01', 2),
        powderNote('p2', '2026-06-15', 4)
      ]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    // Domyślny widok to metoda pasieki (osyp) – bez opcji „Obie metody”.
    await expect(page.getByTestId('varroa-method-option-osyp')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('varroa-method-option-na100pszczol')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('varroa-method-option-wszystkie')).toHaveCount(0);

    const selectorBeforeHiveLegend = await page.evaluate(() => {
      const selector = document.querySelector('[data-testid="varroa-method-selector"]');
      const allHives = document.querySelector('[data-testid="varroa-legend-all"]');
      return !!selector && !!allHives && (selector.compareDocumentPosition(allHives) & Node.DOCUMENT_POSITION_FOLLOWING) !== 0;
    });
    expect(selectorBeforeHiveLegend).toBe(true);

    const dataTable = page.getByTestId('varroa-data-table');
    await expect(dataTable).toContainText('2 szt./dzień');
    await expect(dataTable).not.toContainText('4 %');
    await expect(page.getByTestId('varroa-ignored-count')).toHaveCount(0);
    await expect(page.getByTestId('varroa-point-osyp')).toHaveCount(2);
    await expect(page.getByTestId('varroa-point-na100pszczol')).toHaveCount(0);
    await expect(page.getByTestId('varroa-trend-line')).toHaveCount(1);

    await page.getByTestId('varroa-method-option-na100pszczol').click();

    await expect(page.getByTestId('varroa-method-option-na100pszczol')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('varroa-method-option-osyp')).toHaveAttribute('aria-pressed', 'false');
    await expect(page.getByTestId('varroa-legend-threshold-safe')).toContainText('(%)');
    await expect(dataTable).toContainText('4 %');
    await expect(dataTable).not.toContainText('szt./dzień');
    await expect(page.getByTestId('varroa-ignored-count')).toHaveCount(0);
    await expect(page.getByTestId('varroa-point-osyp')).toHaveCount(0);
    await expect(page.getByTestId('varroa-point-na100pszczol')).toHaveCount(2);
    await expect(page.getByTestId('varroa-trend-line')).toHaveCount(1);

    await page.getByTestId('varroa-method-option-osyp').click();

    await expect(page.getByTestId('varroa-method-option-osyp')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('varroa-legend-threshold-safe')).toContainText('(szt./dzień)');
    await expect(dataTable).toContainText('2 szt./dzień');
    await expect(dataTable).not.toContainText('4 %');
    await expect(page.getByTestId('varroa-ignored-count')).toHaveCount(0);
    await expect(page.getByTestId('varroa-point-osyp')).toHaveCount(2);
    await expect(page.getByTestId('varroa-point-na100pszczol')).toHaveCount(0);
    await expect(page.getByTestId('varroa-trend-line')).toHaveCount(1);

    const savedMethod = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.id === 'apiary-varroa').varroaMonitoringMethod);
    expect(savedMethod).toBe('osyp');
  });

  test('threshold entries are hidden when the chart has no data', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-varroa').click();

    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-legend-threshold-safe')).toHaveCount(0);
    await expect(page.getByTestId('varroa-threshold-safe-line')).toHaveCount(0);
  });

});
