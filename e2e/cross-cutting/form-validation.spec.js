const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../helpers/session');
const { openApiariesList } = require('../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('FormValidation', { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-component-standards/spec.md — Spójne role i hierarchia przycisków' }] }, () => {
  test('cancelling apiary creation discards the form and creates nothing (NEW-01)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.click('text=+ Dodaj Pasieczysko');
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Odrzucona Pasieka');
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByText('Odrzucona Pasieka')).toHaveCount(0);
    await expect(page.locator('input[placeholder="Nazwa pasieczyska"]')).toHaveCount(0);
  });

  test('cancelling hive creation discards the form and creates nothing (NEW-01)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-fv', name: 'Pasieka Formularzy', apiaryType: 'towarowe', adminId: 'fv-user', order: 0, hives: [] }],
      hives: { 'ap-fv': [] }, uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Formularzy').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.locator('input[placeholder="np. Ul #04"]').fill('Odrzucony Ul');
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByText('Odrzucony Ul')).toHaveCount(0);
    await expect(page.locator('input[placeholder="np. Ul #04"]')).toHaveCount(0);
  });

  test('submitting empty apiary name shows validation error and preserves form', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.click('text=+ Dodaj Pasieczysko');
    // Wait for modal to open
    await expect(page.locator('input[placeholder="Nazwa pasieczyska"]')).toBeVisible();
    await page.getByRole('button', { name: 'Zapisz' }).click();
    // Form should remain open (modal visible)
    await expect(page.locator('input[placeholder="Nazwa pasieczyska"]')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Anuluj' })).toBeVisible();
  });

  test('submitting empty hive name shows validation error and preserves form', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-fv', name: 'Pasieka Formularzy', apiaryType: 'towarowe', adminId: 'fv-user', order: 0, hives: [] }],
      hives: { 'ap-fv': [] }, uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Formularzy').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.getByRole('button', { name: 'Zapisz' }).click();
    // Form should remain open (modal visible)
    await expect(page.locator('input[placeholder="np. Ul #04"]')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Anuluj' })).toBeVisible();
  });

  test('submitting empty ulik name shows validation error and preserves form', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-fv', name: 'Trutowisko Formularzy', apiaryType: 'trutowisko', adminId: 'fv-user', order: 0, uliki: [] }],
      hives: {}, uliki: { 'ap-fv': [] }, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Trutowisko Formularzy').click();
    await page.getByText('+ Dodaj Ulik').click();
    await page.getByRole('button', { name: 'Zapisz' }).click();
    // Form should remain open (modal visible)
    await expect(page.locator('input[placeholder="np. Ulik #01"]')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Anuluj' })).toBeVisible();
  });

  test('queen rearing batch: emerged count greater than accepted count shows validation error', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [],
      hives: {},
      uliki: {},
      notes: {},
      userSettings: {
        frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
        hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
        enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
      },
      queenRearing: {
        breederQueens: [{ id: 'bq-1', breed: 'Carnica', line: 'Galicja', markingColor: 'biały', markingCode: '1', hiveNumber: 1, active: true }],
        starterColonies: [{ id: 'st-1', name: 'Starter 1', hiveNumber: 2, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'batch-1' }],
        finisherColonies: [{ id: 'fn-1', name: 'Finisher 1', hiveNumber: 3, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'batch-1' }],
        breedingFrames: [{ id: 'bf-1', number: 'RH-1', larvaeCount: 20, nfcTagId: '', nfcLink: '' }],
        rearingBatches: [{
          id: 'batch-1',
          number: 'S-01',
          status: 'W_FINISHERZE',
          breederQueenId: 'bq-1',
          breedingFrameId: 'bf-1',
          starterColonyId: 'st-1',
          finisherColonyId: 'fn-1',
          graftCount: 20,
          acceptedCount: 10,
          emergedCount: null,
          incubatorBar: 'A1',
          graftedAt: '2026-06-10',
          timeZone: 'Europe/Warsaw',
          starterDurationDays: 4,
          isolationDay: 10,
          emergenceDay: 12,
          starterTransferAt: '2026-06-14',
          isolationAt: '2026-06-20',
          emergenceAt: null,
          deadlineEpoch: null,
          trelloCardId: null,
          trelloCardUrl: null,
          trelloListId: null,
          notes: '',
          combinedFrom: [],
          combinedInto: null
        }]
      }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'qr-user', email: 'qr@beelog.test' }));
    // Navigate to queen rearing
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    // Open batch detail
    await page.getByTestId('qr-batch-batch-1').click();
    // Try to complete with emerged > accepted
    await page.getByTestId('qr-input-count').fill('15');
    await page.getByRole('button', { name: 'Zakończ bezpośrednio' }).click();
    // Should show validation error and leave the batch open
    await expect(page.getByText('Liczba wygryzionych matek wykracza poza liczbę przyjętych mateczników.')).toBeVisible();
    await expect(page.getByText('Zakończona')).toHaveCount(0);
  });

  test('queen rearing batch: negative emerged count shows validation error', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [],
      hives: {},
      uliki: {},
      notes: {},
      userSettings: {
        frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
        hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
        enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
      },
      queenRearing: {
        breederQueens: [{ id: 'bq-1', breed: 'Carnica', line: 'Galicja', markingColor: 'biały', markingCode: '1', hiveNumber: 1, active: true }],
        starterColonies: [{ id: 'st-1', name: 'Starter 1', hiveNumber: 2, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'batch-2' }],
        finisherColonies: [{ id: 'fn-1', name: 'Finisher 1', hiveNumber: 3, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'batch-2' }],
        breedingFrames: [{ id: 'bf-1', number: 'RH-1', larvaeCount: 20, nfcTagId: '', nfcLink: '' }],
        rearingBatches: [{
          id: 'batch-2',
          number: 'S-02',
          status: 'W_FINISHERZE',
          breederQueenId: 'bq-1',
          breedingFrameId: 'bf-1',
          starterColonyId: 'st-1',
          finisherColonyId: 'fn-1',
          graftCount: 20,
          acceptedCount: 10,
          emergedCount: null,
          incubatorBar: 'A1',
          graftedAt: '2026-06-10',
          timeZone: 'Europe/Warsaw',
          starterDurationDays: 4,
          isolationDay: 10,
          emergenceDay: 12,
          starterTransferAt: '2026-06-14',
          isolationAt: '2026-06-20',
          emergenceAt: null,
          deadlineEpoch: null,
          trelloCardId: null,
          trelloCardUrl: null,
          trelloListId: null,
          notes: '',
          combinedFrom: [],
          combinedInto: null
        }]
      }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'qr-user2', email: 'qr2@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByTestId('qr-batch-batch-2').click();
    await page.getByTestId('qr-input-count').fill('-5');
    await page.getByRole('button', { name: 'Zakończ bezpośrednio' }).click();
    // Should show validation error and leave the batch open
    await expect(page.getByText('Liczba wygryzionych matek wykracza poza liczbę przyjętych mateczników.')).toBeVisible();
    await expect(page.getByText('Zakończona')).toHaveCount(0);
  });

  test('modal form preserves entered data on validation error (apiary)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.click('text=+ Dodaj Pasieczysko');
    await page.fill('input[placeholder="Nazwa pasieczyska"]', '   ');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    // Whitespace-only name is invalid after trimming; form should stay open with the input preserved
    await expect(page.getByText('Nazwa pasieczyska jest wymagana')).toBeVisible();
    await expect(page.locator('input[placeholder="Nazwa pasieczyska"]')).toHaveValue('   ');
    await expect(page.getByRole('button', { name: 'Anuluj' })).toBeVisible();
  });

  test('modal form creates hive with valid name', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-fv', name: 'Pasieka Formularzy', apiaryType: 'towarowe', adminId: 'fv-user', order: 0, hives: [] }],
      hives: { 'ap-fv': [] }, uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Formularzy').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.locator('input[placeholder="np. Ul #04"]').fill('Ul Testowy');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    // Hive should be created and modal closed
    await expect(page.locator('text=Ul Testowy')).toBeVisible({ timeout: 5000 });
  });
});
