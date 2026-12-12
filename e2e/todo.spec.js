const { test, expect } = require('@playwright/test');

const commercialApiary = {
  id: 'ap-comm-1',
  name: 'Pasieka Towarowa',
  apiaryType: 'towarowe',
  adminId: 'todo-user',
  order: 0,
  hives: [],
  uliki: []
};

const matingApiary = {
  id: 'ap-mate-1',
  name: 'Trutowisko Todo',
  apiaryType: 'trutowisko',
  adminId: 'todo-user',
  order: 1,
  hives: [],
  uliki: []
};

const hiveNoQueen = {
  id: 'hive-1',
  apiaryId: commercialApiary.id,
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
  korpusy: [{ id: 'k1', hasQueen: false, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }]
};

const ulikHatchOverdue = {
  id: 'ulik-1',
  apiaryId: matingApiary.id,
  name: 'Ulik 1',
  hiveType: 'Mini plus',
  hasQueen: false,
  queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
  state: 'z_matecznikiem',
  expectedHatchDate: new Date().toISOString().slice(0, 10),
  expectedMatingDate: '',
  nfcLink: '',
  order: 0,
  history: []
};

const ulikReadyInfo = {
  id: 'ulik-2',
  apiaryId: matingApiary.id,
  name: 'Ulik 2',
  hiveType: 'Mini plus',
  hasQueen: true,
  queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
  state: 'matka_czerwi',
  expectedHatchDate: '2020-01-01',
  expectedMatingDate: '2020-01-15',
  nfcLink: '',
  order: 1,
  history: []
};

const batchOverdue = {
  id: 'batch-1',
  number: 'S-2026-01',
  status: 'W_STARTERZE',
  breederQueenId: 'bq-1',
  breedingFrameId: 'bf-1',
  starterColonyId: 'st-1',
  finisherColonyId: null,
  graftCount: 20,
  acceptedCount: null,
  emergedCount: null,
  incubatorBar: null,
  graftedAt: '2020-01-01',
  timeZone: 'Europe/Warsaw',
  starterDurationDays: 4,
  isolationDay: 10,
  emergenceDay: 12,
  starterTransferAt: '2020-01-05',
  isolationAt: null,
  emergenceAt: null,
  deadlineEpoch: null,
  trelloCardId: null,
  trelloCardUrl: null,
  trelloListId: null
};

const queenRearingData = {
  breederQueens: [{ id: 'bq-1', breed: 'Carnica', line: 'Galicja', markingColor: 'biały', markingCode: '1', hiveNumber: 1, active: true }],
  starterColonies: [{ id: 'st-1', name: 'Starter 1', hiveNumber: 2, availability: 'ZAREZERWOWANA', completedSeries: 0, activeBatchId: null }],
  finisherColonies: [],
  breedingFrames: [{ id: 'bf-1', number: 'RH-1', larvaeCount: 20, nfcTagId: '', nfcLink: '' }],
  rearingBatches: [batchOverdue],
  sequences: {}
};

async function initApp(page, { language = 'pl', emptyData = false } = {}) {
  await page.addInitScript((lang) => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', lang);
  }, language);

  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } } };'
  }));

  await page.goto('/');
  const consent = page.getByRole('button', { name: /Tylko niezbędne|Essential only/ });
  if (await consent.isVisible()) await consent.click();

  const apiariesPayload = emptyData
    ? []
    : [
        { ...commercialApiary, hives: [hiveNoQueen] },
        { ...matingApiary, uliki: [ulikHatchOverdue, ulikReadyInfo] }
      ];
  const qrPayload = emptyData
    ? { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    : queenRearingData;

  await page.evaluate(({ apiariesPayload, qrPayload }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: apiariesPayload,
      hives: { 'ap-comm-1': apiariesPayload[0] ? apiariesPayload[0].hives : [] },
      notes: {},
      uliki: { 'ap-mate-1': apiariesPayload[1] ? apiariesPayload[1].uliki : [] },
      queenRearing: qrPayload
    }));
  }, { apiariesPayload, qrPayload });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'todo-user', email: 'todo@beelog.test' }));
  await page.evaluate(({ apiariesPayload, qrPayload }) => {
    window.app.ports.apiariesReceived.send(apiariesPayload);
    window.app.ports.queenRearingReceived.send(qrPayload);
  }, { apiariesPayload, qrPayload });
}

test('menu badge, grouped items, navigation to hive/ulik/batch and return to TodoView', async ({ page }) => {
  await initApp(page, { language: 'pl' });

  // Open menu and verify urgent badge = 3 (hive critical + batch critical + ulik warning; info excluded)
  await page.getByRole('button', { name: 'Menu główne' }).click();
  const menuTodo = page.getByTestId('menu-todo');
  await expect(menuTodo).toBeVisible();
  await expect(page.getByTestId('menu-todo-badge')).toHaveText('3');
  await expect(menuTodo).toHaveAttribute('aria-label', /3 pilne/);

  await menuTodo.click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
  await expect(page.getByTestId('todo-summary-bar')).toContainText('3');

  // Verify items exist across all 3 severities
  const hiveItem = page.getByTestId('todo-item-hive:hive-1:no-queen');
  const ulikItem = page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded');
  const batchItem = page.getByTestId('todo-item-batch:batch-1:next-action');
  const infoItem = page.getByTestId('todo-item-ulik:ulik-2:queen-ready');

  await expect(hiveItem).toBeVisible();
  await expect(ulikItem).toBeVisible();
  await expect(batchItem).toBeVisible();
  await expect(infoItem).toBeVisible();

  // Navigate to Hive via keyboard Enter and return to To-Do
  await hiveItem.focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('heading', { name: /Karta Ula: Ul 1/ })).toBeVisible();
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('todo-view')).toBeVisible();

  // Navigate to Ulik and return to To-Do
  await page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded').click();
  await expect(page.getByRole('heading', { name: /Ulik Weselny: Ulik 1/ })).toBeVisible();
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('todo-view')).toBeVisible();

  // Navigate to Queen Rearing Batch and return to To-Do
  await page.getByTestId('todo-item-batch:batch-1:next-action').click();
  await expect(page.getByTestId('queen-rearing-view')).toBeVisible();
  await expect(page.getByText('S-2026-01')).toBeVisible();
  await page.getByRole('button', { name: /Lista serii/ }).click();
  await expect(page.getByTestId('todo-view')).toBeVisible();

  // Direct navigation to Hive outside To-Do should NOT return to To-Do
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByRole('heading', { name: /Pasieczyska/ })).toBeVisible();
  await page.getByText('Pasieka Towarowa').click();
  await page.getByText('Ul 1').click();
  await expect(page.getByRole('heading', { name: /Karta Ula: Ul 1/ })).toBeVisible();
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Towarowa/ })).toBeVisible();
  await expect(page.getByTestId('todo-view')).toHaveCount(0);
});

test('zmiana stanu ulika z poziomu To-Do odświeża listę zadań po powrocie bez przeładowania', async ({ page }) => {
  await initApp(page, { language: 'pl' });

  await page.getByRole('button', { name: 'Menu główne' }).click();
  await page.getByTestId('menu-todo').click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
  await expect(page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded')).toBeVisible();
  await expect(page.getByTestId('todo-summary-bar')).toContainText('3');

  const loadCount = await page.evaluate(() => performance.getEntriesByType('navigation').length);
  await page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded').click();
  await expect(page.getByRole('heading', { name: /Ulik Weselny: Ulik 1/ })).toBeVisible();
  await page.getByText('🦋 Potwierdź wygryzienie (N)').click();
  await expect(page.getByText('Aktualny stan: (N) Matka nieunasienniona')).toBeVisible();

  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
  await expect(page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded')).toHaveCount(0);
  await expect(page.getByTestId('todo-summary-bar')).toContainText('2');
  expect(await page.evaluate(() => performance.getEntriesByType('navigation').length)).toBe(loadCount);
});

test('usunięcie ulika z listy odświeża listę To-Do po przejściu bez przeładowania', async ({ page }) => {
  await initApp(page, { language: 'pl' });

  await page.getByRole('button', { name: 'Menu główne' }).click();
  await page.getByTestId('menu-todo').click();
  await expect(page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded')).toBeVisible();

  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByRole('heading', { name: /Pasieczyska/ })).toBeVisible();
  await page.getByText('Trutowisko Todo').click();
  await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko Todo' })).toBeVisible();

  const loadCount = await page.evaluate(() => performance.getEntriesByType('navigation').length);
  const ulik1Card = page.locator('[data-testid="mating-hive-card"]', { hasText: 'Ulik 1' });
  await ulik1Card.getByTestId('delete-ulik-trigger').click();
  await page.getByTestId('confirm-delete-ulik').click();
  await expect(ulik1Card).toHaveCount(0);

  await page.getByRole('button', { name: 'Menu główne' }).click();
  await page.getByTestId('menu-todo').click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
  await expect(page.getByTestId('todo-item-ulik:ulik-1:hatch-exceeded')).toHaveCount(0);
  await expect(page.getByTestId('todo-summary-bar')).toContainText('2');
  expect(await page.evaluate(() => performance.getEntriesByType('navigation').length)).toBe(loadCount);
});

test('shows empty state when loaded with no issues, and works in English on mobile', async ({ page }) => {
  await page.setViewportSize({ width: 375, height: 667 });
  await initApp(page, { language: 'en', emptyData: true });

  await page.getByRole('button', { name: 'Main menu' }).click();
  const menuTodo = page.getByTestId('menu-todo');
  await expect(menuTodo).toBeVisible();
  await expect(page.getByTestId('menu-todo-badge')).toHaveCount(0);

  await menuTodo.click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
  await expect(page.getByTestId('todo-empty-state')).toBeVisible();
  await expect(page.getByTestId('todo-empty-state')).toContainText('No to-do items');
});
