const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');
const { apiary, userSettings } = require('../../helpers/factories');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

async function seedApiary(page, { breedLines, hives = [] } = {}) {
  const state = {
    apiaries: [apiary({ id: 'commercial-a', name: 'Pasieka Towarowa', apiaryType: 'towarowe', adminId: 'e2e-test-uid' })],
    hives: { 'commercial-a': hives },
    uliki: {},
    notes: {},
    userSettings: userSettings({ breedLines }),
    queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], rearingBatches: [], sequences: {} }
  };
  await page.evaluate((state) => localStorage.setItem('__E2E_STATE__', JSON.stringify(state)), state);
  await page.reload();
  await page.evaluate(() => {
    if (window.app && window.app.ports && window.app.ports.authStateChanged) {
      window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
    }
  });
  await openApiariesList(page);
  await page.click('text=Pasieka Towarowa');
  await expect(page.locator('text=Pasieka: Pasieka Towarowa')).toBeVisible();
}

test.describe('Commercial hive breed line', () => {
  test('creates a hive with a configured breed line and shows it on the card', async ({ page }) => {
    await seedApiary(page, { breedLines: ['Carnianska', 'Buckfast'] });

    await page.click('text=+ Dodaj Nowy Ul');
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul z linii');
    await page.selectOption('[data-testid="new-hive-breed-line"]', 'Buckfast');
    await page.click('button:has-text("Zapisz")');

    const card = page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul z linii' });
    await expect(card).toBeVisible();
    await expect(card).toContainText('Linia: Buckfast');

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const created = state.hives['commercial-a'].find(hive => hive.name === 'Ul z linii');
    expect(created).toBeTruthy();
    expect(created.queen.breedLine).toBe('Buckfast');
  });

  test('creates a hive with a custom line and blocks an empty one', async ({ page }) => {
    await seedApiary(page, { breedLines: ['Carnianska'] });

    await page.click('text=+ Dodaj Nowy Ul');
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul własna');
    await page.selectOption('[data-testid="new-hive-breed-line"]', '__custom__');
    await page.fill('[data-testid="new-hive-custom-breed-line"]', 'Lokalna linia A');
    await page.click('button:has-text("Zapisz")');

    const card = page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul własna' });
    await expect(card).toBeVisible();
    await expect(card).toContainText('Linia: Lokalna linia A');

    let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    let created = state.hives['commercial-a'].find(hive => hive.name === 'Ul własna');
    expect(created).toBeTruthy();
    expect(created.queen.breedLine).toBe('Lokalna linia A');

    await page.click('text=+ Dodaj Nowy Ul');
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul pusta');
    await page.selectOption('[data-testid="new-hive-breed-line"]', '__custom__');
    await expect(page.locator('[data-testid="new-hive-breed-line-error"]')).toContainText('Linia matki jest wymagana');
    await page.click('button:has-text("Zapisz")');

    await expect(page.locator('[data-testid="new-hive-breed-line-error"]')).toBeVisible();
    state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.hives['commercial-a'].some(hive => hive.name === 'Ul pusta')).toBe(false);
  });

  test('edits the breed line of an existing hive', async ({ page }) => {
    await seedApiary(page, {
      breedLines: ['Carnianska', 'Buckfast'],
      hives: [
        {
          id: 'hive-existing',
          apiaryId: 'commercial-a',
          name: 'Ul istniejący',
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
          queen: { hasOpalit: false, color: 'biały', number: '', breedLine: 'Carnianska' },
          pollenTrap: 'brak',
          order: 0,
          korpusy: [],
          usesWorkFrame: false,
          workFrameEnabledAt: '',
          lastWorkFrameSection: 0,
          lastWorkFrameCutDate: ''
        }
      ]
    });

    await page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul istniejący' }).click();
    await expect(page.locator('text=Karta ula: Pasieka Towarowa/Ul istniejący')).toBeVisible();
    await page.click('[data-testid="hive-detail-tab-queen"]');
    await page.selectOption('[data-testid="hive-queen-breed-line"]', 'Buckfast');

    await expect.poll(async () => {
      const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      const hive = state.hives['commercial-a'].find(item => item.id === 'hive-existing');
      return hive && hive.queen.breedLine;
    }).toBe('Buckfast');

    await page.click('text=← Powrót');
    const card = page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul istniejący' });
    await expect(card).toContainText('Linia: Buckfast');
  });
});