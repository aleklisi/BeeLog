const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../helpers/session');
const { openApiariesList } = require('../helpers/navigation');
const { apiary, userSettings } = require('../helpers/factories');

const queenRearing = { breederQueens: [], starterColonies: [], finisherColonies: [], rearingBatches: [], sequences: {} };

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

async function seedAndSignIn(page, state) {
  await page.evaluate((state) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
  }, state);
  await page.reload();
  await page.evaluate(() => {
    window.app.ports.authStateChanged.send({ uid: 'e2e-emoji-user', email: 'emoji@beelog.test' });
  });
  await openApiariesList(page);
}

async function readState(page) {
  return page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
}

test.describe('Hive name emoji colors', {
  annotation: [{ type: 'openspec', description: 'openspec/changes/hive-name-emoji-colors/specs/hive-name-emoji-colors/spec.md — Emotikony kolorowe w nazwie uli i Zachowanie emotikon w zrzucie stanu ula' }]
}, () => {
  test('creates and renames a commercial hive with circle emojis and keeps them in the snapshot note', async ({ page }) => {
    await seedAndSignIn(page, {
      apiaries: [apiary({ id: 'emoji-commercial', name: 'Pasieka Emoji', apiaryType: 'towarowe', adminId: 'e2e-emoji-user' })],
      hives: { 'emoji-commercial': [] },
      uliki: {},
      notes: {},
      userSettings: userSettings(),
      queenRearing
    });

    await page.getByText('Pasieka Emoji', { exact: true }).click();
    await expect(page.getByRole('heading', { name: 'Pasieka: Pasieka Emoji' })).toBeVisible();

    await page.click('text=+ Dodaj Nowy Ul');
    await page.fill('input[placeholder="np. Ul #04"]', '🔴 Mój ul');
    await page.click('button:has-text("Zapisz")');
    const card = page.locator('[data-testid="commercial-hive-card"]', { hasText: '🔴 Mój ul' });
    await expect(card).toBeVisible();
    await expect.poll(async () => {
      const state = await readState(page);
      return state.hives['emoji-commercial'].some((hive) => hive.name === '🔴 Mój ul');
    }).toBe(true);

    await page.click('text=+ Dodaj Nowy Ul');
    await page.fill('input[placeholder="np. Ul #04"]', '🔴🟡🟢 Ul testowy');
    await page.click('button:has-text("Zapisz")');
    await expect(page.locator('[data-testid="commercial-hive-card"]', { hasText: '🔴🟡🟢 Ul testowy' })).toBeVisible();

    await card.click();
    await expect(page.getByRole('heading', { name: 'Karta ula: Pasieka Emoji/🔴 Mój ul' })).toBeVisible();
    await page.getByTestId('hive-detail-tab-settings').click();
    const nameInput = page.locator('div:has-text("Dane Techniczne") input[type="text"]').first();
    await expect(nameInput).toHaveValue('🔴 Mój ul');
    await nameInput.fill('Ul 🟢 zmieniony');
    await expect.poll(async () => {
      const state = await readState(page);
      return state.hives['emoji-commercial'].some((hive) => hive.name === 'Ul 🟢 zmieniony');
    }).toBe(true);
    await expect(page.getByRole('heading', { name: 'Karta ula: Pasieka Emoji/Ul 🟢 zmieniony' })).toBeVisible();

    await page.getByTestId('hive-detail-tab-state').click();
    await page.getByRole('button', { name: /Zrzut Ula/ }).click();
    await expect.poll(async () => {
      const state = await readState(page);
      const hive = state.hives['emoji-commercial'].find((item) => item.name === 'Ul 🟢 zmieniony');
      const notes = hive ? state.notes[hive.id] || [] : [];
      return notes.map((note) => note.text).find((text) => text.includes('Zrzut Stanu Ula')) || '';
    }).toContain('Nazwa: Ul 🟢 zmieniony');
  });

  test('creates and renames a mating hive with circle emojis', async ({ page }) => {
    await seedAndSignIn(page, {
      apiaries: [apiary({ id: 'emoji-mating', name: 'Trutowisko Emoji', apiaryType: 'trutowisko', adminId: 'e2e-emoji-user' })],
      hives: {},
      uliki: { 'emoji-mating': [] },
      notes: {},
      userSettings: userSettings(),
      queenRearing
    });

    await page.getByText('Trutowisko Emoji', { exact: true }).click();
    await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko Emoji' })).toBeVisible();

    await page.click('text=+ Dodaj Ulik Weselny');
    await page.fill('input[placeholder="np. Ulik #01"]', '🔵 Ulik testowy');
    await page.click('button:has-text("Zapisz")');
    await expect(page.getByText('🔵 Ulik testowy', { exact: true })).toBeVisible();
    await expect.poll(async () => {
      const state = await readState(page);
      return state.uliki['emoji-mating'].some((ulik) => ulik.name === '🔵 Ulik testowy');
    }).toBe(true);

    await page.getByText('🔵 Ulik testowy', { exact: true }).click();
    await expect(page.getByRole('heading', { name: 'Karta ula: Trutowisko Emoji/🔵 Ulik testowy' })).toBeVisible();
    await page.getByTestId('ulik-detail-tab-settings').click();
    const nameInput = page.locator('label:has-text("Nazwa / Numer uliku:") + input');
    await expect(nameInput).toHaveValue('🔵 Ulik testowy');
    await nameInput.fill('Ul 🟢 weselny nr 1');
    await expect.poll(async () => {
      const state = await readState(page);
      return state.uliki['emoji-mating'].some((ulik) => ulik.name === 'Ul 🟢 weselny nr 1');
    }).toBe(true);
    await expect(page.getByRole('heading', { name: 'Karta ula: Trutowisko Emoji/Ul 🟢 weselny nr 1' })).toBeVisible();
  });
});
