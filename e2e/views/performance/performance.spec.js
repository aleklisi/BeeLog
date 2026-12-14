const { test, expect } = require('@playwright/test');

const matingApiary = {
  id: 'mating-performance', name: 'Performance mating apiary', apiaryType: 'trutowisko', adminId: 'performance-user'
};

async function initialize(page, language = 'pl', enableModules = false, emptyApiaries = false, includeSeries = false) {
  await page.addInitScript(({ language, matingApiary }) => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', language);
  }, { language, matingApiary });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({ status: 200, contentType: 'application/javascript', body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } } };' }));
  await page.goto('/');
  await page.evaluate(({ language, matingApiary, enableModules, emptyApiaries, includeSeries }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: emptyApiaries ? [] : [matingApiary, { ...matingApiary, id: 'commercial-performance', name: 'Commercial performance apiary', apiaryType: 'towarowe', uliki: [] }],
      hives: {}, notes: {},
      userSettings: { frameTypes: [], ulikTypes: [], breedLines: [], darkMode: false, language, hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: enableModules, enablePasieczyskaTowarowe: enableModules, enableQueenRearing: enableModules, defaultGraftCount: 24, starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, trelloApiKey: '', trelloToken: '', trelloBoardUrl: '', trelloBoardId: '', trelloListId: '', trelloListStarterId: '', trelloListFinisherId: '', trelloListIncubatorId: '', trelloListCompletedId: '' },
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], sequences: {}, rearingBatches: includeSeries ? [{ id: 'performance-batch', number: '1', status: 'ZAKONCZONA', breederQueenId: 'missing-queen', graftCount: 10, acceptedCount: 5, emergedCount: 4, graftedAt: '2026-10-01', emergenceAt: '2026-10-13', emergenceDay: 12 }] : [] }
    }));
  }, { language, matingApiary, enableModules, emptyApiaries, includeSeries });
  const consent = page.getByRole('button', { name: /Tylko niezbędne|Only necessary/ });
  if (await consent.isVisible()) await consent.click();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'performance-user', email: 'performance@beelog.test' }));
  await page.waitForTimeout(200);
  await page.evaluate(() => window.app.ports.userSettingsReceived.send(JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings));
  await page.waitForTimeout(200);
  await page.evaluate(() => window.app.ports.apiariesReceived.send(JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries));
  await page.evaluate(() => window.app.ports.queenRearingReceived.send(JSON.parse(localStorage.getItem('__E2E_STATE__')).queenRearing));
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: language === 'en' ? '← Back' : '← Powrót' }).click();
  await expect(page.getByText(language === 'en' ? 'Your Apiaries' : 'Twoje Pasieczyska')).toBeVisible();
  if (enableModules) await expect(page.getByTestId('apiary-card')).toHaveCount(2);
}

test.describe('PerformanceView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-and-series-performance/spec.md — Widok wydajności i nawigacja' }] }, () => {
  test('menu entry is always available, filters work, and apiary header preselects the apiary', async ({ page }) => {
    await initialize(page, 'pl', true);
    await page.getByTestId('main-menu-toggle').click();
    const navigation = page.getByRole('navigation', { name: 'Nawigacja główna' });
    await expect(navigation.getByRole('button', { name: 'Wydajność' })).toBeVisible();
    await navigation.getByRole('button', { name: 'Wydajność' }).click();
    await expect(page.getByTestId('performance-view')).toBeVisible();
    await expect(page.getByLabel('Okres analizy')).toHaveValue('last90');
    await page.getByLabel('Okres analizy').selectOption('last30');
    await page.getByTestId('performance-tab-series').click();
    await expect(page.getByText('Brak serii hodowlanych do analizy.')).toBeVisible();
    await page.getByTestId('performance-tab-apiaries').click();
    await page.getByRole('button', { name: 'Powrót' }).click();
    await page.locator('[data-testid="apiary-card"][data-apiary-id="mating-performance"] h3').click();
    await expect(page.getByRole('heading', { name: /Trutowisko:/ })).toBeVisible();
    await page.getByRole('button', { name: 'Wydajność' }).click();
    await expect(page.locator('[data-apiary-id="mating-performance"]')).toBeVisible();
    await expect(page.locator('[data-apiary-id="commercial-performance"]')).toHaveCount(0);
    await page.getByRole('button', { name: 'Powrót' }).click();
  });

  test('back from Settings and Performance returns to the projection that opened them', async ({ page }) => {
    await initialize(page, 'pl', true);
    await page.locator('[data-testid="apiary-card"][data-apiary-id="mating-performance"] h3').click();
    await expect(page.getByRole('heading', { name: 'Trutowisko: Performance mating apiary' })).toBeVisible();

    await page.getByRole('button', { name: 'Wydajność unasienniania' }).click();
    await expect(page.getByTestId('performance-view')).toBeVisible();
    await page.getByRole('button', { name: 'Powrót' }).click();
    await expect(page.getByRole('heading', { name: 'Trutowisko: Performance mating apiary' })).toBeVisible();

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await expect(page.getByRole('heading', { name: '⚙️ Ustawienia' })).toBeVisible();
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByRole('heading', { name: 'Trutowisko: Performance mating apiary' })).toBeVisible();
  });

  test('performance tables and empty states support English, dark mode and narrow screens', async ({ page }) => {
    await initialize(page, 'en');
    await page.setViewportSize({ width: 375, height: 812 });
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Main navigation' }).getByRole('button', { name: 'Performance' }).click();
    await expect(page.locator('[data-testid="performance-view"] h2')).toHaveText('Performance');
    await expect(page.getByText('Notes are partial and include only notes already loaded for mating apiaries.')).toBeVisible();
    await expect(page.getByTestId('performance-period-empty')).toBeVisible();
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > document.documentElement.clientWidth);
    expect(overflow).toBe(false);
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Settings' }).click();
    await page.getByTestId('settings-section-toggle-ogolne').click();
    await page.getByRole('button', { name: /dark mode/i }).click();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Main navigation' }).getByRole('button', { name: 'Performance' }).click();
    await expect.poll(() => page.evaluate(() => document.documentElement.classList.contains('dark'))).toBe(true);
    await page.getByTestId('performance-tab-series').click();
    await expect(page.getByText('No queen rearing series to analyze.')).toBeVisible();
    await expect(page.getByTestId('performance-export-csv')).toHaveCount(0);
  });

  test('CSV export uses the active tab and shared CSV encoding', async ({ page }) => {
    await initialize(page, 'pl', false, false, true);
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: 'Wydajność' }).click();
    const downloadPromise = page.waitForEvent('download');
    await page.getByTestId('performance-export-csv').click();
    const download = await downloadPromise;
    expect(download.suggestedFilename()).toMatch(/^beelog-performance-apiaries-\d{4}-\d{2}-\d{2}\.csv$/);
    const bytes = await require('node:fs/promises').readFile(await download.path());
    const csv = bytes.toString('utf8');
    expect(csv.charCodeAt(0)).toBe(0xFEFF);
    expect(csv).toContain('Pasieczysko;Ule;Uliki');
    expect(csv).toContain('Performance mating apiary');

    await page.getByTestId('performance-tab-series').click();
    const seriesDownloadPromise = page.waitForEvent('download');
    await page.getByTestId('performance-export-csv').click();
    const seriesDownload = await seriesDownloadPromise;
    const seriesCsv = (await require('node:fs/promises').readFile(await seriesDownload.path())).toString('utf8');
    expect(seriesCsv).toContain('Okres;Serie;Przełożone');
    expect(seriesCsv).toContain('10;5;4');
  });

  test('empty apiary data has a clear message and retains the period filter', async ({ page }) => {
    await initialize(page, 'pl', false, true);
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: 'Wydajność' }).click();
    await expect(page.getByTestId('performance-empty')).toContainText('Brak trutowisk do analizy.');
    await expect(page.getByLabel('Okres analizy')).toBeVisible();
  });

  test('insemination time analysis displays buckets, average time, completeness, and CSV columns', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
    });
    await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({ status: 200, contentType: 'application/javascript', body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } } };' }));
    await page.goto('/');
    await page.evaluate(() => {
      const uliki = [
        {
          id: 'u-mated',
          apiaryId: 'mating-time-apiary',
          name: 'Ulik Mated',
          hiveType: 'Mini plus',
          hasQueen: true,
          queen: { breedLine: 'Carnica', hasOpalit: false, color: '', number: '' },
          state: 'matka_czerwi',
          expectedHatchDate: '2026-11-10',
          expectedMatingDate: '2026-11-22',
          queenIntroducedAt: '2026-11-05',
          nfcLink: '',
          order: 0,
          history: [{ timestamp: '2026-11-17', prevState: 'matka_wygryziona', state: 'matka_czerwi', description: 'Unasienniona', breedLine: 'Carnica', expectedHatchDate: '2026-11-10', expectedMatingDate: '2026-11-22', hasOpalit: false, color: '', number: '' }]
        },
        {
          id: 'u-no-intro',
          apiaryId: 'mating-time-apiary',
          name: 'Ulik No Intro',
          hiveType: 'Mini plus',
          hasQueen: true,
          queen: { breedLine: 'Carnica', hasOpalit: false, color: '', number: '' },
          state: 'matka_wygryziona',
          expectedHatchDate: '2026-11-10',
          expectedMatingDate: '2026-11-22',
          queenIntroducedAt: null,
          nfcLink: '',
          order: 1,
          history: []
        }
      ];
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [{ id: 'mating-time-apiary', name: 'Trutowisko Czas', apiaryType: 'trutowisko', adminId: 'performance-user', uliki, hives: [] }],
        hives: {},
        notes: {},
        userSettings: { frameTypes: [], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: false, enableQueenRearing: false }
      }));
    });
    const consent = page.getByRole('button', { name: /Tylko niezbędne|Only necessary/ });
    if (await consent.isVisible()) await consent.click();
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'performance-user', email: 'performance@beelog.test' });
      window.app.ports.todayReceived.send('2026-12-05');
      window.app.ports.apiariesReceived.send(JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries);
    });

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: 'Wydajność' }).click();

    await expect(page.getByTestId('insemination-analysis-section')).toBeVisible();
    await expect(page.getByTestId('avg-time-to-insemination')).toContainText('12 dni');
    await expect(page.getByTestId('intro-date-completeness')).toContainText('1 / 2 (50%)');
    await expect(page.getByTestId('insemination-buckets-table')).toContainText('21-30 dni');

    const downloadPromise = page.waitForEvent('download');
    await page.getByTestId('performance-export-csv').click();
    const download = await downloadPromise;
    const csv = (await require('node:fs/promises').readFile(await download.path())).toString('utf8');
    expect(csv).toContain('Z datą podłożenia;Średni czas do unasiennienia (dni);Skuteczność 0-7d %');
    expect(csv).toContain('Podsumowanie (Czas unasienniania)');
  });

});
