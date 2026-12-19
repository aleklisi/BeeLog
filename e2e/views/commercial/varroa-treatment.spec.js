const { test, expect } = require('@playwright/test');

const baseHive = {
  id: 'hive-treatment',
  apiaryId: 'apiary-treatment',
  name: 'Ul Leczenia',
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
  varroaMonitoringEnabled: false
};

function apiaryWith(hives) {
  return {
    id: 'apiary-treatment',
    name: 'Pasieka Leczenia',
    apiaryType: 'towarowe',
    adminId: 'treatment-user',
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
    enableVarroaMonitoring: false,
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

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'treatment-user', email: 'treatment@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Leczenia');
}

async function openApiaryAndHive(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Leczenia/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul Leczenia' }).locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Leczenia\/Ul Leczenia/ })).toBeVisible();
  await expect(page.getByTestId('hive-detail-tabs')).toBeVisible();
}

test.describe('Commercial hive varroa treatment tab', () => {
  test('tab is always visible and switches dynamic fields for all 4 treatment types', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiaryAndHive(page);

    const tab = page.getByTestId('hive-detail-tab-varroa-treatment');
    await expect(tab).toBeVisible();
    await tab.click();

    await expect(page.getByTestId('varroa-treatment-form')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-date-from')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-date-to')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-amount')).toHaveCount(0);

    await page.getByTestId('varroa-treatment-type-oxalic_acid').click();
    await expect(page.getByTestId('varroa-treatment-date-from')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-date-to')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-amount')).toBeVisible();

    await page.getByTestId('varroa-treatment-type-formic_acid').click();
    await expect(page.getByTestId('varroa-treatment-date-from')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-date-to')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-amount')).toBeVisible();

    await page.getByTestId('varroa-treatment-type-strips').click();
    await expect(page.getByTestId('varroa-treatment-date-from')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-date-to')).toBeVisible();
    await expect(page.getByTestId('varroa-treatment-amount')).toHaveCount(0);
  });

  test('validates amount and date range and saves Apiwarol and Formic Acid treatments', async ({ page }) => {
    await init(page, [baseHive], {});
    await openApiaryAndHive(page);
    await page.getByTestId('hive-detail-tab-varroa-treatment').click();

    // Validation: oxalic acid with 0 amount
    await page.getByTestId('varroa-treatment-type-oxalic_acid').click();
    await page.getByTestId('varroa-treatment-date-from').fill('2026-08-10');
    await page.getByTestId('varroa-treatment-amount').fill('0');
    await page.getByTestId('varroa-treatment-save').click();
    await expect(page.getByTestId('varroa-treatment-error-amount')).toBeVisible();

    // Validation: formic acid with dateTo < dateFrom
    await page.getByTestId('varroa-treatment-type-formic_acid').click();
    await page.getByTestId('varroa-treatment-date-from').fill('2026-08-10');
    await page.getByTestId('varroa-treatment-date-to').fill('2026-08-09');
    await page.getByTestId('varroa-treatment-amount').fill('150');
    await page.getByTestId('varroa-treatment-save').click();
    await expect(page.getByTestId('varroa-treatment-error-date-to')).toBeVisible();

    // Save Apiwarol
    await page.getByTestId('varroa-treatment-type-apiwarol').click();
    await page.getByTestId('varroa-treatment-date-from').fill('2026-08-12');
    await page.getByTestId('varroa-treatment-save').click();

    const specialNotes = page.getByTestId('hive-special-notes');
    await expect(specialNotes).toContainText('[BeeLog leczenie v1]');
    await expect(specialNotes).toContainText('Odymianie Apiwarolem');
    await expect(specialNotes).toContainText('2026-08-12');

    // Save Formic Acid
    await page.getByTestId('varroa-treatment-type-formic_acid').click();
    await page.getByTestId('varroa-treatment-date-from').fill('2026-08-15');
    await page.getByTestId('varroa-treatment-date-to').fill('2026-08-22');
    await page.getByTestId('varroa-treatment-amount').fill('150');
    await page.getByTestId('varroa-treatment-save').click();

    await expect(specialNotes).toContainText('Odparowywanie kwasu mrówkowego');
    await expect(specialNotes).toContainText('150 ml');

    // Also visible in main Notes tab with Leczenie tag
    await page.getByTestId('hive-detail-tab-state').click();
    await expect(page.getByText('Odymianie Apiwarolem').first()).toBeVisible();
    await expect(page.getByText('Leczenie').first()).toBeVisible();
  });

  test('overdue strips show critical alert (!) on hive card and in To-Do and clear on one-click removal', async ({ page }) => {
    const overdueStripsNote = {
      id: 'note-strips-1',
      text: [
        '[BeeLog leczenie v1]',
        '[ZABIEG] Zastosowanie pasków',
        '[TYP] strips',
        '[DATA-OD] 2020-08-01',
        '[DATA-DO] 2020-09-12'
      ].join('\n'),
      authorId: 'treatment-user',
      authorEmail: 'treatment@beelog.test',
      timestamp: '1.08.2020, 10:00:00',
      timestampEpoch: 1596276000000,
      timestampDate: '2020-08-01',
      tags: ['leczenie'],
      varroaTreatment: true,
      stripsRemoved: false,
      stripsRemovedDate: ''
    };

    await init(page, [baseHive], { [baseHive.id]: [overdueStripsNote] });
    await page.getByTestId('apiary-card').locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Leczenia/ })).toBeVisible();

    // Critical alert (!) on hive card
    await expect(page.getByTestId('commercial-hive-strips-alert')).toBeVisible();

    // Critical alert in To-Do view
    await page.getByTestId('main-menu-toggle').click();
    await page.getByTestId('menu-todo').click();
    await expect(page.getByTestId('todo-view')).toBeVisible();
    await expect(page.getByText('Wyjmij paski na warrozę: Ul Leczenia')).toBeVisible();

    // Open hive -> Varroa Treatment tab -> Mark strips removed
    await page.getByRole('button', { name: 'Otwórz ul' }).first().click();
    await page.getByTestId('hive-detail-tab-varroa-treatment').click();
    await expect(page.getByTestId('varroa-treatment-remove-strips')).toBeVisible();
    await page.getByTestId('varroa-treatment-remove-strips').click();

    await expect(page.getByTestId('varroa-treatment-remove-strips')).toHaveCount(0);
    await expect(page.getByTestId('varroa-treatment-strips-removed')).toBeVisible();

    // Alert is gone from To-Do view and hive card
    await page.getByTestId('main-menu-toggle').click();
    await page.getByTestId('menu-todo').click();
    await expect(page.getByTestId('todo-view')).toBeVisible();
    await expect(page.getByText('Wyjmij paski na warrozę: Ul Leczenia')).toHaveCount(0);
  });
});
