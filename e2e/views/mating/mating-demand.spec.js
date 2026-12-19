const { test, expect } = require('@playwright/test');

const apiary = {
  id: 'mating-demand',
  name: 'Trutowisko zapotrzebowania',
  apiaryType: 'trutowisko',
  adminId: 'demand-user',
  order: 0,
  hives: [],
  uliki: []
};

const apiaryNorth = {
  id: 'mating-north',
  name: 'Trutowisko Północ',
  apiaryType: 'trutowisko',
  adminId: 'demand-user',
  order: 1,
  hives: [],
  uliki: []
};

const northUliki = [
  {
    id: 'ulik-north-1',
    apiaryId: apiaryNorth.id,
    name: 'Ulik Północny 1',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '2026-11-02',
    expectedMatingDate: '',
    nfcLink: '',
    order: 0,
    history: []
  }
];

const uliki = [
  {
    id: 'ulik-late',
    apiaryId: apiary.id,
    name: 'Ulik późny',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '2026-11-15',
    expectedMatingDate: '',
    nfcLink: '',
    order: 0,
    history: []
  },
  {
    id: 'ulik-early',
    apiaryId: apiary.id,
    name: 'Ulik wczesny',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '2026-11-01',
    expectedMatingDate: '',
    nfcLink: '',
    order: 1,
    history: []
  },
  {
    id: 'ulik-no-date',
    apiaryId: apiary.id,
    name: 'Ulik bez daty',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'buckfast', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '',
    expectedMatingDate: '',
    nfcLink: '',
    order: 2,
    history: []
  },
  {
    id: 'ulik-mated',
    apiaryId: apiary.id,
    name: 'Ulik unasienniony',
    hiveType: 'Mini plus',
    hasQueen: true,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'matka_czerwi',
    expectedHatchDate: '2026-10-20',
    expectedMatingDate: '2026-11-01',
    nfcLink: '',
    order: 3,
    history: []
  },
  {
    id: 'ulik-empty',
    apiaryId: apiary.id,
    name: 'Ulik pusty',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: 'carnica', hasOpalit: false, color: '', number: '' },
    state: 'pusty_ulik',
    expectedHatchDate: '2026-11-05',
    expectedMatingDate: '',
    nfcLink: '',
    order: 4,
    history: []
  },
  {
    id: 'ulik-punc',
    apiaryId: apiary.id,
    name: 'Ulik PUNC',
    hiveType: 'Mini plus',
    hasQueen: true,
    queen: { breedLine: 'car. Galicja', hasOpalit: false, color: '', number: '' },
    state: 'punc',
    expectedHatchDate: '2026-11-06',
    expectedMatingDate: '',
    nfcLink: '',
    order: 5,
    history: []
  }
];

async function initialize(page) {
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
  await page.evaluate(({ apiary, apiaryNorth, uliki, northUliki }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ ...apiary, uliki }, { ...apiaryNorth, uliki: northUliki }],
      hives: {},
      notes: {},
      uliki: { [apiary.id]: uliki, [apiaryNorth.id]: northUliki },
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
  }, { apiary, apiaryNorth, uliki, northUliki });
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'demand-user', email: 'demand@beelog.test' }));
  await page.evaluate(() => {
    const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
    const enriched = state.apiaries.map(a => ({ ...a, uliki: state.uliki[a.id] || [] }));
    window.app.ports.apiariesReceived.send(enriched);
  });
  await page.getByRole('button', { name: 'Menu główne' }).click();
  await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
  await expect(page.getByRole('heading', { name: 'Trutowiska' })).toBeVisible();
}

test.describe('Mating apiaries list (Trutowiska / Zapotrzebowanie tabs)', { annotation: [{ type: 'openspec', description: 'openspec/specs/trutowsk-zapotrzebowanie/spec.md — Trutowiska / Zapotrzebowanie tabs on mating apiaries list' }] }, () => {
  test('calculates demand on mating apiaries list and sorts mating hives in detail view', async ({ page }) => {
    await initialize(page);

    const trutowskaTab = page.getByTestId('trutowsk-tab-trutowiska');
    const zapotrzebowanieTab = page.getByTestId('trutowsk-tab-zapotrzebowanie');
    const addApiaryBtn = page.getByRole('button', { name: 'Dodaj pasieczysko' });
    const firstApiaryCard = page.getByTestId('apiary-card').first();
    const addBtnBox = await addApiaryBtn.boundingBox();
    const firstCardBox = await firstApiaryCard.boundingBox();
    const tabBox = await trutowskaTab.boundingBox();
    expect(tabBox.y).toBeGreaterThan(addBtnBox.y);
    expect(tabBox.y).toBeLessThan(firstCardBox.y);

    await expect(trutowskaTab).toHaveAttribute('aria-selected', 'true');
    await expect(zapotrzebowanieTab).toHaveAttribute('aria-selected', 'false');
    await expect(firstApiaryCard).toBeVisible();
    await expect(page.getByTestId('zapotrzebowanie-search')).toHaveCount(0);

    await zapotrzebowanieTab.click();
    await expect(trutowskaTab).toHaveAttribute('aria-selected', 'false');
    await expect(zapotrzebowanieTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('zapotrzebowanie-search')).toBeVisible();
    await expect(page.getByTestId('apiary-card')).toHaveCount(0);
    await expect(page.getByTestId('zapotrzebowanie-line')).toHaveCount(0);

    await trutowskaTab.click();
    await expect(trutowskaTab).toHaveAttribute('aria-selected', 'true');
    await expect(zapotrzebowanieTab).toHaveAttribute('aria-selected', 'false');
    await expect(firstApiaryCard).toBeVisible();
    await expect(page.getByTestId('zapotrzebowanie-search')).toHaveCount(0);

    await zapotrzebowanieTab.click();
    const search = page.getByTestId('zapotrzebowanie-search');
    const error = page.getByTestId('zapotrzebowanie-error');

    await search.click();
    await expect(error).toHaveText('Liczba matek jest wymagana');

    await page.getByTestId('zapotrzebowanie-count').fill('2');
    await search.click();
    await expect(error).toHaveText('Wybierz tryb wyszukiwania');

    await page.getByTestId('zapotrzebowanie-mode').selectOption('szukajUliki');
    await search.click();
    const results = page.getByTestId('zapotrzebowanie-results');
    await expect(results).toBeVisible();
    await expect(results).toContainText('Ulik wczesny');
    await expect(results).toContainText('Trutowisko: Trutowisko zapotrzebowania');
    await expect(results).toContainText('Ulik pusty');
    await expect(results).toContainText('Ulik Północny 1');
    await expect(results).toContainText('Trutowisko: Trutowisko Północ');
    await expect(results).not.toContainText('Ulik unasienniony');

    await page.getByTestId('zapotrzebowanie-group').check();
    await search.click();
    await expect(results).toContainText('Razem: 4');
    await expect(results).toContainText('Razem: 1');
    await expect(results).toContainText('Trutowisko zapotrzebowania');
    await expect(results).toContainText('Trutowisko Północ');
    await expect(results).not.toContainText('Grupa:');

    await page.getByTestId('zapotrzebowanie-mode').selectOption('szukajMatkiCzerwi');
    await expect(page.getByTestId('zapotrzebowanie-punc')).toBeVisible();
    await search.click();
    await expect(results).toContainText('Ulik unasienniony');
    await expect(results).toContainText('Rasa i linia matki: carnica');
    await expect(results).not.toContainText('Ulik wczesny');

    await page.getByTestId('zapotrzebowanie-punc').check();
    await search.click();
    await expect(results).toContainText('Ulik PUNC');
    await expect(results).toContainText('Rasa i linia matki: car. Galicja');
    await expect(results).not.toContainText('Ulik pusty');
    await expect(results).toContainText('Razem: 2');

    const hasOverflow = await page.evaluate(() => document.documentElement.scrollWidth > document.documentElement.clientWidth);
    expect(hasOverflow).toBe(false);

    await trutowskaTab.click();
    await expect(page.getByTestId('apiary-card').first()).toBeVisible();
    await expect(page.getByTestId('zapotrzebowanie-results')).toHaveCount(0);
    await zapotrzebowanieTab.click();
    await expect(page.getByTestId('zapotrzebowanie-results')).toBeVisible();
    await expect(page.getByTestId('apiary-card')).toHaveCount(0);

    await results.getByTestId('zapotrzebowanie-result-item').filter({ hasText: 'Ulik PUNC' }).click();
    await expect(page.getByRole('heading', { name: 'Karta ula: Trutowisko zapotrzebowania/Ulik PUNC' })).toBeVisible();
    await page.getByRole('button', { name: '← Powrót' }).click();
    // Back returns to the previous view (the Mating Apiaries list), not the projection.
    await expect(page.getByRole('heading', { name: 'Trutowiska' })).toBeVisible();
    await trutowskaTab.click();
    await expect(page.getByTestId('apiary-card').filter({ hasText: 'Trutowisko zapotrzebowania' })).toBeVisible();
    await page.getByTestId('apiary-card').filter({ hasText: 'Trutowisko zapotrzebowania' }).click();
    await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko zapotrzebowania' })).toBeVisible();
    await expect(page.getByTestId('trutowsk-tab-trutowiska')).toHaveCount(0);

    const cardIds = page.locator('[data-testid="mating-hive-card"]');
    await expect.poll(async () => cardIds.evaluateAll(cards => cards.map(card => card.dataset.ulikId)))
      .toEqual(['ulik-mated', 'ulik-early', 'ulik-empty', 'ulik-punc', 'ulik-late', 'ulik-no-date']);
  });

});
