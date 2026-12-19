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
  id: 'hive-harvest',
  apiaryId: 'apiary-harvest',
  name: 'Ul Zbiory',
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
  id: 'hive-harvest-2',
  name: 'Ul Drugi',
  order: 1
};

function harvestNote(id, date, frames) {
  return {
    id,
    text: [
      '[BeeLog akcja ula]',
      '[AKCJA] Miodobranie',
      `[DATA] ${date}`,
      `[RAMEK] ${frames}`,
      '[AUTOR] Autor: harvest@beelog.test'
    ].join('\n'),
    authorId: 'harvest-user',
    authorEmail: 'harvest@beelog.test',
    timestamp: date,
    timestampEpoch: 1767264000000,
    timestampDate: date,
    tags: [],
    varroaMeasurement: false
  };
}

function apiaryWith(hives, extra = {}) {
  return {
    id: 'apiary-harvest',
    name: 'Pasieka Zbiory',
    apiaryType: 'towarowe',
    adminId: 'harvest-user',
    order: 0,
    hives,
    uliki: [],
    ...extra
  };
}

async function init(page, hives, notes, apiaryExtra = {}) {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    if (!sessionStorage.getItem('__PRESERVE_LANGUAGE__')) localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } };'
  }));
  await page.goto('/');
  const consent = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consent.isVisible()) await consent.click();

  const apiaries = [apiaryWith(hives, apiaryExtra)];
  const today = localDateString();
  const userSettings = {
    frameTypes: ['Wielkopolska'],
    enablePasieczyskaTowarowe: true,
    enableVarroaMonitoring: false,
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

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'harvest-user', email: 'harvest@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Zbiory');
}

async function openApiary(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /(Pasieka|Apiary): Pasieka Zbiory/ })).toBeVisible();
}

async function getE2ENotes(page, hiveId) {
  return page.evaluate((id) => {
    const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
    return (state.notes && state.notes[id]) || [];
  }, hiveId);
}

test.describe('Statystyki zbiorów miodu w pasiece towarowej (commercial-hive-harvest-statistics)', { annotation: [{ type: 'openspec', description: 'openspec/changes/commercial-hive-harvest-statistics/specs/commercial-apiary-harvest-statistics/spec.md' }] }, () => {
  test('Zbiór tab is visible in tab bar with label Zbiór', async ({ page }) => {
    await init(page, [baseHive, secondHive], {});
    await openApiary(page);

    await expect(page.getByTestId('commercial-hive-view-zbor')).toBeVisible();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveAttribute('aria-pressed', 'false');
    await page.getByTestId('commercial-hive-view-zbor').click();
    await expect(page.getByTestId('commercial-hive-view-zbor')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
  });

  test('Zbiór tab label in Polish and English', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);

    await expect(page.getByTestId('commercial-hive-view-zbor')).toContainText('Zbiór');

    // Switch to English
    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      if (state.userSettings) state.userSettings.language = 'en';
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
      sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
      localStorage.setItem('beelog_language', 'en');
    });
    await page.reload();
    const consent = page.getByRole('button', { name: 'Only essential' });
    if (await consent.isVisible().catch(() => false)) await consent.click();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'harvest-user', email: 'harvest@beelog.test' }));
    await page.getByRole('button', { name: '← Back' }).click();
    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      window.app.ports.apiariesReceived.send(state.apiaries);
    });
    await expect(page.getByTestId('apiary-card')).toHaveCount(1);
    await openApiary(page);
    await expect(page.getByTestId('commercial-hive-view-zbor')).toContainText('Harvest');
  });

  test('Harvest chart renders in cumulative mode by default with data', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive, secondHive], {
      'hive-harvest': [harvestNote('h1', `${year}-05-10`, 5), harvestNote('h2', `${year}-06-01`, 3)],
      'hive-harvest-2': [harvestNote('h3', `${year}-05-20`, 8)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();
    await expect(page.getByTestId('harvest-mode-cumulative')).toHaveAttribute('class', /ui-btn-primary/);
    await expect(page.getByTestId('harvest-mode-events')).toHaveAttribute('class', /ui-btn-neutral/);
    await expect(page.getByTestId('harvest-chart-legend-hive-harvest')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-legend-hive-harvest-2')).toBeVisible();
  });

  test('Toggle between Wydarzenia and Skumulowane modes', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive], {
      'hive-harvest': [harvestNote('h1', `${year}-05-10`, 5)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-mode-cumulative')).toHaveAttribute('class', /ui-btn-primary/);
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();

    await page.getByTestId('harvest-mode-events').click();
    await expect(page.getByTestId('harvest-mode-events')).toHaveAttribute('class', /ui-btn-primary/);
    await expect(page.getByTestId('harvest-mode-cumulative')).toHaveAttribute('class', /ui-btn-neutral/);
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();

    await page.getByTestId('harvest-mode-cumulative').click();
    await expect(page.getByTestId('harvest-mode-cumulative')).toHaveAttribute('class', /ui-btn-primary/);
    await expect(page.getByTestId('harvest-mode-events')).toHaveAttribute('class', /ui-btn-neutral/);
  });

  test('Daily aggregation: two harvests same day summed into one bar/point', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive], {
      'hive-harvest': [
        harvestNote('h1', `${year}-07-15`, 5),
        harvestNote('h2', `${year}-07-15`, 3)
      ]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await page.getByTestId('harvest-mode-events').click();
    await expect(page.getByTestId('harvest-mode-events')).toHaveAttribute('class', /ui-btn-primary/);
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();

    // Check that there's one data point with frames=8 (aggregated)
    const points = await page.evaluate(() => {
      const rects = document.querySelectorAll('[data-testid="harvest-chart-svg"] rect[data-frames]');
      return Array.from(rects).map(r => r.getAttribute('data-frames'));
    });
    expect(points).toContain('8');
  });

  test('Legend filtering: click hive name hides/shows series', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive, secondHive], {
      'hive-harvest': [harvestNote('h1', `${year}-05-10`, 5)],
      'hive-harvest-2': [harvestNote('h3', `${year}-06-01`, 8)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-chart-legend-hive-harvest')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-legend-hive-harvest-2')).toBeVisible();

    await page.getByTestId('harvest-chart-legend-hive-harvest').click();
    await expect(page.getByTestId('harvest-chart-legend-hive-harvest')).toHaveAttribute('aria-pressed', 'false');

    await page.getByTestId('harvest-chart-legend-hive-harvest').click();
    await expect(page.getByTestId('harvest-chart-legend-hive-harvest')).toHaveAttribute('aria-pressed', 'true');
  });

  test('Whole season button sets Jan 1 to Dec 31 range', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive], {
      'hive-harvest': [harvestNote('h1', `${year}-05-10`, 5)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await page.getByTestId('harvest-chart-whole-season').click();
    await expect(page.getByTestId('harvest-chart-date-from')).toHaveValue(`${year}-01-01`);
    await expect(page.getByTestId('harvest-chart-date-to')).toHaveValue(`${year}-12-31`);
  });

  test('Empty state shows message when no harvest data', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-chart-empty')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-empty')).toContainText('Brak danych o zbiorach');
  });

  test('Read-only tab: no input fields or save buttons', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive], {
      'hive-harvest': [harvestNote('h1', `${year}-05-10`, 5)]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();
    await expect(page.locator('[data-testid="harvest-chart-view"]')).not.toContainText('Zapisz');
    await expect(page.locator('button[type="submit"]')).toHaveCount(0);
  });

  test('Note without RAMEK is ignored', async ({ page }) => {
    const year = new Date().getFullYear();
    await init(page, [baseHive], {
      'hive-harvest': [
        {
          id: 'h-no-ramek',
          text: [
            '[BeeLog akcja ula]',
            '[AKCJA] Miodobranie',
            `[DATA] ${year}-05-10`,
            '[AUTOR] Autor: harvest@beelog.test'
          ].join('\n'),
          authorId: 'harvest-user',
          authorEmail: 'harvest@beelog.test',
          timestamp: `${year}-05-10`,
          timestampEpoch: 1767264000000,
          timestampDate: `${year}-05-10`,
          tags: []
        },
        harvestNote('h1', `${year}-06-01`, 3)
      ]
    });
    await openApiary(page);
    await page.getByTestId('commercial-hive-view-zbor').click();

    await expect(page.getByTestId('harvest-chart-view')).toBeVisible();
    await expect(page.getByTestId('harvest-chart-svg')).toBeVisible();

    // Should not show error about ignored notes
    await expect(page.getByTestId('harvest-chart-error')).toHaveCount(0);
  });
});
