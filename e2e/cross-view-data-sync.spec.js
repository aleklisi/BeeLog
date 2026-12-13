const { test, expect } = require('@playwright/test');

// Po zalogowaniu domyślnym widokiem jest To-Do. Przycisk wstecz na tym
// widoku (pusta historia) prowadzi do połączonej listy pasieczysk.
async function openApiariesList(page) {
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByText('Twoje Pasieczyska')).toBeVisible();
}

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    if (!sessionStorage.getItem('__PRESERVE_LANGUAGE__')) localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton(container, config) { const button = document.createElement("button"); button.type = "button"; button.dataset.testid = "google-signin-button"; button.textContent = config.locale === "en" ? "Sign in with Google" : "Zaloguj przez Google"; container.replaceChildren(button); } } } };'
  }));
  await page.goto('/');
  const consentButton = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consentButton.isVisible()) await consentButton.click();
});

test('cross-view: zmiana stanu uliku jest widoczna po powrocie do listy bez przeładowania', async ({ page }) => {
  await page.evaluate(() => {
    const ulik = {
      id: 'sync-ulik', apiaryId: 'sync-apiary', name: 'Ulik synchronizacji', hiveType: 'Mini plus',
      hasQueen: true, queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
      state: 'z_matecznikiem', expectedHatchDate: '2099-01-01', expectedMatingDate: '2099-01-13',
      queenIntroducedAt: null, order: 0, history: []
    };
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'sync-apiary', name: 'Trutowisko synchronizacji', apiaryType: 'trutowisko', adminId: 'cross-view-user', order: 0, uliki: [ulik], hives: [] }],
      uliki: { 'sync-apiary': [ulik] }, hives: {}, notes: {},
      userSettings: { frameTypes: [], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Trutowisko synchronizacji').click();
  await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko synchronizacji' })).toBeVisible();
  await page.getByText('Ulik synchronizacji').click();
  await expect(page.getByText('Aktualny stan: (M) Matecznik')).toBeVisible();

  const loadCount = await page.evaluate(() => performance.getEntriesByType('navigation').length);
  await page.getByText('🦋 Matka się wygryzła (N)').click();
  await expect(page.getByText('Aktualny stan: (N) Matka nieunasienniona')).toBeVisible();
  await page.getByRole('button', { name: 'Powrót' }).click();
  await expect(page.getByText('Trutowisko: Trutowisko synchronizacji')).toBeVisible();
  await expect(page.getByText('Stan: (N) Matka nieunasienniona')).toBeVisible();
  expect(await page.evaluate(() => performance.getEntriesByType('navigation').length)).toBe(loadCount);
});

test('cross-view: dane matki ula i pozostałe ule pasieczyska są zachowane po powrocie z karty', async ({ page }) => {
  await page.evaluate(() => {
    const makeHive = (id, name, order) => ({
      id, apiaryId: 'queen-sync-apiary', name, hiveType: 'korpusowy', frameType: 'Wielkopolska',
      broodFrameType: 'Wielkopolska', broodFrameCount: 10, maxBroodFrames: 24, hasSuper: false,
      superFrameType: 'Wielkopolska 1/2', superCount: 1, superFrameCount: 10, maxSuperFrames: 18,
      nfcLink: '', queen: { hasOpalit: false, color: 'Biały', number: '' }, pollenTrap: 'brak', order,
      korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '', lastWorkFrameSection: 0, lastWorkFrameCutDate: ''
    });
    const hives = [makeHive('queen-sync-hive', 'Ul do edycji', 0), makeHive('queen-sync-other', 'Drugi ul', 1)];
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'queen-sync-apiary', name: 'Pasieka matki', apiaryType: 'towarowe', adminId: 'cross-view-user', order: 0, hiveCount: 2, frameTypeCounts: { Wielkopolska: 2 }, hives, uliki: [] }],
      hives: { 'queen-sync-apiary': hives }, uliki: {}, notes: {},
      userSettings: { frameTypes: ['Wielkopolska'], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Pasieka matki').click();
  await expect(page.getByRole('heading', { name: 'Pasieka: Pasieka matki' })).toBeVisible();
  await page.getByText('Ul do edycji').click();
  await page.getByTestId('hive-section-toggle-settings').click();
  await page.getByTestId('hive-queen-has-opalit').selectOption('true');
  await page.getByTestId('hive-queen-color').selectOption('Żółty');
  await page.getByTestId('hive-queen-number').fill('17');
  await page.getByRole('button', { name: 'Powrót' }).click();

  const editedHive = page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul do edycji' });
  await expect(editedHive).toContainText('Opalitek Żółty #17');
  await expect(page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Drugi ul' })).toBeVisible();
});

test('cross-view: dane matki ulika i pozostałe uliki są zachowane po powrocie z karty', async ({ page }) => {
  await page.evaluate(() => {
    const makeUlik = (id, name, order) => ({
      id, apiaryId: 'ulik-sync-apiary', name, hiveType: 'Mini plus', hasQueen: true,
      queen: { breedLine: 'Carnica', hasOpalit: false, color: '', number: '' },
      state: 'matka_czerwi', expectedHatchDate: '', expectedMatingDate: '', queenIntroducedAt: null,
      nfcLink: '', order, history: []
    });
    const uliki = [makeUlik('ulik-sync-one', 'Ulik do edycji', 0), makeUlik('ulik-sync-two', 'Drugi ulik', 1)];
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ulik-sync-apiary', name: 'Trutowisko matki', apiaryType: 'trutowisko', adminId: 'cross-view-user', order: 0, ulikCount: 2, ulikStateCounts: { matka_czerwi: 2 }, hives: [], uliki }],
      hives: {}, uliki: { 'ulik-sync-apiary': uliki }, notes: {},
      userSettings: { frameTypes: [], ulikTypes: ['Mini plus'], breedLines: ['Carnica'], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Trutowisko matki').click();
  await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko matki' })).toBeVisible();
  await page.getByText('Ulik do edycji').click();
  await page.getByTestId('ulik-section-toggle-settings').click();
  await page.getByTestId('ulik-queen-has-opalit').selectOption('true');
  await page.getByTestId('ulik-queen-color').selectOption('Żółty');
  await page.getByTestId('ulik-queen-number').fill('23');
  await page.getByRole('button', { name: 'Powrót' }).click();

  const editedUlik = page.locator('[data-testid="mating-hive-card"]', { hasText: 'Ulik do edycji' });
  await expect(editedUlik).toContainText('Opalit Żółty #23');
  await expect(page.locator('[data-testid="mating-hive-card"]', { hasText: 'Drugi ulik' })).toBeVisible();
});

test('nowy ulik jest od razu widoczny po przekroczeniu granicy stronicowania', async ({ page }) => {
  await page.evaluate(() => {
    const uliki = Array.from({ length: 50 }, (_, index) => ({
      id: `page-ulik-${index + 1}`, apiaryId: 'page-ulik-apiary', name: `Ulik ${index + 1}`,
      hiveType: 'Mini plus', hasQueen: false, queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
      state: 'bezmatek', expectedHatchDate: '', expectedMatingDate: '', queenIntroducedAt: null,
      nfcLink: '', order: index, history: []
    }));
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'page-ulik-apiary', name: 'Trutowisko stronicowania', apiaryType: 'trutowisko', adminId: 'cross-view-user', order: 0, ulikCount: 0, ulikStateCounts: {}, hives: [], uliki }],
      hives: {}, uliki: { 'page-ulik-apiary': uliki }, notes: {},
      userSettings: { frameTypes: [], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Trutowisko stronicowania').click();
  await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko stronicowania' })).toBeVisible();
  await page.getByText('+ Dodaj Ulik Weselny').click();
  await page.getByPlaceholder('np. Ulik #01').fill('Nowy ulik po granicy strony');
  await page.getByRole('button', { name: 'Zapisz' }).click();
  await expect(page.getByText('Nowy ulik po granicy strony')).toBeVisible();
  await expect(page.getByTestId('load-more-uliki')).toHaveCount(0);

  const createdUlikCard = page.locator('[data-testid="mating-hive-card"]', { hasText: 'Nowy ulik po granicy strony' });
  await createdUlikCard.getByTestId('delete-ulik-trigger').click();
  await page.getByTestId('confirm-delete-ulik').click();
  await expect(page.getByText('Nowy ulik po granicy strony')).toHaveCount(0);
  await expect(page.getByTestId('load-more-uliki')).toHaveCount(0);
});

test('nowy ul jest od razu widoczny także po przekroczeniu granicy stronicowania', async ({ page }) => {
  await page.evaluate(() => {
    const hives = Array.from({ length: 50 }, (_, index) => ({
      id: `page-hive-${index + 1}`, apiaryId: 'page-apiary', name: `Ul ${index + 1}`,
      hiveType: 'korpusowy', frameType: 'Wielkopolska', broodFrameType: 'Wielkopolska',
      broodFrameCount: 10, maxBroodFrames: 24, hasSuper: false, superFrameType: 'Wielkopolska 1/2',
      superCount: 1, superFrameCount: 10, maxSuperFrames: 18, nfcLink: '',
      queen: { hasOpalit: false, color: 'Biały', number: '' }, pollenTrap: 'brak', order: index,
      korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '', lastWorkFrameSection: 0, lastWorkFrameCutDate: ''
    }));
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'page-apiary', name: 'Pasieka stronicowania', apiaryType: 'towarowe', adminId: 'cross-view-user', order: 0, hiveCount: 0, frameTypeCounts: {}, hives, uliki: [] }],
      hives: { 'page-apiary': hives }, uliki: {}, notes: {},
      userSettings: { frameTypes: ['Wielkopolska'], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Pasieka stronicowania').click();
  await expect(page.getByRole('heading', { name: 'Pasieka: Pasieka stronicowania' })).toBeVisible();
  await page.getByText('+ Dodaj Nowy Ul').click();
  await page.getByPlaceholder('np. Ul #04').fill('Nowy ul po granicy strony');
  await page.getByRole('button', { name: 'Zapisz' }).click();
  await expect(page.getByText('Nowy ul po granicy strony')).toBeVisible();
  await expect(page.getByTestId('load-more-hives')).toHaveCount(0);

  const createdHiveCard = page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Nowy ul po granicy strony' });
  await createdHiveCard.getByTestId('delete-hive-trigger').click();
  await page.getByTestId('confirm-delete-hive').click();
  await expect(page.getByText('Nowy ul po granicy strony')).toHaveCount(0);
  await expect(page.getByTestId('load-more-hives')).toHaveCount(0);
});

test('ulik weselny jest od razu widoczny po dodaniu i znika od razu po usunięciu', async ({ page }) => {
  await page.evaluate(() => {
    const makeUlik = (id, name, order) => ({
      id, apiaryId: 'add-del-ulik-apiary', name, hiveType: 'Mini plus', hasQueen: false,
      queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
      state: 'bezmatek', expectedHatchDate: '', expectedMatingDate: '', queenIntroducedAt: null,
      nfcLink: '', order, history: []
    });
    const uliki = [makeUlik('add-del-ulik-1', 'Ulik istniejący', 0)];
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'add-del-ulik-apiary', name: 'Trutowisko dodaj usuń', apiaryType: 'trutowisko', adminId: 'cross-view-user', order: 0, ulikCount: 1, ulikStateCounts: { bezmatek: 1 }, hives: [], uliki }],
      hives: {}, uliki: { 'add-del-ulik-apiary': uliki }, notes: {},
      userSettings: { frameTypes: [], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    }));
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await openApiariesList(page);
  await page.getByText('Trutowisko dodaj usuń').click();
  await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko dodaj usuń' })).toBeVisible();

  const loadCount = await page.evaluate(() => performance.getEntriesByType('navigation').length);
  await page.getByText('+ Dodaj Ulik Weselny').click();
  await page.getByPlaceholder('np. Ulik #01').fill('Nowy ulik do usunięcia');
  await page.getByRole('button', { name: 'Zapisz' }).click();
  await expect(page.locator('[data-testid="mating-hive-card"]', { hasText: 'Nowy ulik do usunięcia' })).toBeVisible();

  const createdUlikCard = page.locator('[data-testid="mating-hive-card"]', { hasText: 'Nowy ulik do usunięcia' });
  await createdUlikCard.getByTestId('delete-ulik-trigger').click();
  await page.getByTestId('confirm-delete-ulik').click();
  await expect(page.getByText('Nowy ulik do usunięcia')).toHaveCount(0);
  await expect(page.locator('[data-testid="mating-hive-card"]', { hasText: 'Ulik istniejący' })).toBeVisible();
  expect(await page.evaluate(() => performance.getEntriesByType('navigation').length)).toBe(loadCount);
});
