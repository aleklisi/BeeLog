const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingResourcesView', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing-resources/spec.md — Nawigacja do zarządzania zasobami z widoku Hodowli matek' }] }, () => {
  test('queen-rearing resources edit safely, protect active assignments, and delete after release', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-resource-user', email: 'resources@beelog.test' }));
      const year = new Date().getUTCFullYear();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-section-toggle-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

      await page.getByRole('button', { name: 'Zasoby' }).click();
      await expect(page.getByTestId('qr-resources-tab-breederQueens')).toHaveAttribute('aria-pressed', 'true');
      await expect(page.getByTestId('qr-resource-section-breederQueens')).toBeVisible();
      await expect(page.getByTestId('qr-resource-section-starterColonies')).toHaveCount(0);
      await expect(page.locator('[data-testid^="qr-resource-toggle-"]')).toHaveCount(0);
      const breederSection = page.getByTestId('qr-resource-section-breederQueens');
      await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
      await breederSection.getByTestId('qr-input-breederQueens-hiveNumber').fill('7');
      await page.getByTestId('qr-resource-save-breederQueens').click();
      let queenRow = page.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: '7' });
      const queenId = await queenRow.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));
      await queenRow.getByTestId(`qr-resource-open-${queenId}`).click();
      await page.getByTestId('qr-resource-edit').click();
      await page.getByTestId('qr-input-breedLine').selectOption('cau. M');
      await page.getByTestId('qr-resource-save-breederQueens').click();
      await expect(page.getByTestId('qr-breeder-queen-detail')).toContainText('cau. M');
      await page.getByRole('button', { name: /Zasoby/ }).click();

      await page.reload();
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-resource-user', email: 'resources@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-breederQueens').click();
      queenRow = page.locator(`[data-testid="qr-resource-${queenId}"]`);
      await expect(queenRow).toContainText('cau. M');

      await page.getByTestId('qr-resources-tab-starterColonies').click();
      const starterSection = page.getByTestId('qr-resource-section-starterColonies');
      await starterSection.getByTestId('qr-input-starterColonies-hiveNumber').fill('7');
      await starterSection.getByTestId('qr-resource-save-starterColonies').click();
      const starterRow = starterSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: '7' });
      const starterId = await starterRow.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));

      await page.getByTestId('qr-resources-tab-breedingFrames').click();
      const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
      await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-RES');
      await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
      await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
      const frameRow = frameSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: 'RF-RES' });
      const frameId = await frameRow.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));

      await page.getByRole('button', { name: '← Hodowla matek' }).click();
      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batch = page.locator('[data-testid^="qr-batch-"]').nth(0);
      const batchTestId = await batch.getAttribute('data-testid');
      await batch.click();
      await batch.locator('select[data-testid^="qr-breeder-"]').selectOption(queenId);
      await batch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption(frameId);
      await batch.locator('select[data-testid^="qr-starter-"]').selectOption(starterId);
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batchCards = page.locator('[data-testid^="qr-batch-"]');
      await expect(batchCards).toHaveCount(2);
      const conflictingBatchTestId = await batchCards.evaluateAll((cards, existingId) => cards.map(card => card.getAttribute('data-testid')).find(id => id !== existingId), batchTestId);
      const conflictingBatch = page.getByTestId(conflictingBatchTestId);
      await conflictingBatch.click();
      await conflictingBatch.locator('select[data-testid^="qr-breeder-"]').selectOption(queenId);
      await conflictingBatch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption(frameId);
      await conflictingBatch.locator('select[data-testid^="qr-starter-"]').selectOption(starterId);
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByTestId(batchTestId).click();
      await page.getByTestId('qr-input-graftCount').fill('24');
      await batch.getByTestId('qr-input-graftedAt').fill('2026-05-10');
      await batch.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(batch).toContainText('W starterze');
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByTestId(conflictingBatchTestId).click();
      await page.getByTestId('qr-input-graftCount').fill('24');
      await conflictingBatch.getByTestId('qr-input-graftedAt').fill('2026-05-11');
      await conflictingBatch.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(conflictingBatch).toContainText('Zaplanowana');
      await expect(page.getByText('Wybrany starter jest już zarezerwowany.')).toBeVisible();

      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-breederQueens').click();
      queenRow = page.locator(`[data-testid="qr-resource-${queenId}"]`);
      await queenRow.getByRole('button', { name: 'Usuń' }).click();
      await expect(page.getByText('Nie można usunąć matki reprodukcyjnej powiązanej z serią. Zamiast tego ją wycofaj.')).toBeVisible();
      await expect(queenRow).toBeVisible();
      await page.getByTestId('qr-resources-tab-starterColonies').click();
      await starterRow.getByRole('button', { name: 'Usuń' }).click();
      await expect(page.getByText('Ten ulik jest zarezerwowany przez aktywną serię.')).toBeVisible();
      await expect(starterRow).toBeVisible();

      await page.getByRole('button', { name: '← Hodowla matek' }).click();
      // Back returns to the conflicting batch detail that opened the resources.
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByTestId(batchTestId).click();
      await page.getByTestId(batchTestId).getByTitle('Usuń serię').click();
      await expect(page.getByTestId(batchTestId)).toHaveCount(0);
      // Deleting a batch navigates back to the batch list automatically.
      await expect(page.getByRole('button', { name: 'Utwórz zaplanowaną serię' })).toBeVisible();
      await page.getByTestId(conflictingBatchTestId).click();
      await page.getByTestId(conflictingBatchTestId).getByTitle('Usuń serię').click();
      await expect(page.getByTestId(conflictingBatchTestId)).toHaveCount(0);
      await expect(page.getByRole('button', { name: 'Utwórz zaplanowaną serię' })).toBeVisible();
      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-starterColonies').click();
      const releasedStarter = page.locator(`[data-testid="qr-resource-${starterId}"]`);
      await expect(releasedStarter).toBeVisible();
      await releasedStarter.getByRole('button', { name: 'Usuń' }).click();
      await expect(releasedStarter).toHaveCount(0);
      await page.getByTestId('qr-resources-tab-breederQueens').click();
      const releasedQueen = page.locator(`[data-testid="qr-resource-${queenId}"]`);
      await expect(releasedQueen).toBeVisible();
      await releasedQueen.getByRole('button', { name: 'Usuń' }).click();
      await expect(releasedQueen).toHaveCount(0);
    });

  test('breeding frames manage NFC links, block active deletion, require batch assignment, and route NFC scans smartly', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'qr-frame-nfc-user', email: 'frames@beelog.test' }));

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-section-toggle-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

      // Create breeder, starter, and breeding frames
      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-breederQueens').click();
      await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
      await page.getByTestId('qr-resource-section-breederQueens').getByTestId('qr-input-breederQueens-hiveNumber').fill('5');
      await page.getByTestId('qr-resource-save-breederQueens').click();

      await page.getByTestId('qr-resources-tab-starterColonies').click();
      await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('6');
      await page.getByTestId('qr-resource-save-starterColonies').click();

      await page.getByTestId('qr-resources-tab-breedingFrames').click();
      const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
      await expect(frameSection.getByTestId('qr-input-breedingFrames-nfcTagId')).toHaveCount(0);
      await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-10');
      await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('30');
      await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
      await expect(frameSection).toContainText(/RF-10 · 30 larw/);

      // Duplicate frame number is rejected
      await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-10');
      await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('20');
      await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
      await expect(page.getByText('Ramka hodowlana o tym numerze już istnieje.')).toBeVisible();
      await page.getByText('✕').click();

      // Open frame detail, verify NFC link & edit
      const frameRow = frameSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: 'RF-10' });
      const frameId = await frameRow.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));
      await frameRow.locator(`[data-testid="qr-resource-open-${frameId}"]`).click();
      await expect(page.getByTestId('qr-breeding-frame-detail')).toBeVisible();
      await expect(page.getByTestId('qr-frame-nfc-link')).toHaveValue(new RegExp(`#breeding-frame/${frameId}$`));
      await expect(page.getByTestId('qr-frame-copy-nfc')).toBeVisible();

      await page.getByTestId('qr-resource-edit').click();
      await page.getByTestId('qr-input-breedingFrames-larvaeCount').fill('32');
      await page.getByTestId('qr-input-breedingFrames-nfcTagId').fill('TAG-RF-10');
      await page.getByTestId('qr-resource-save-breedingFrames').click();
      await expect(page.getByTestId('qr-breeding-frame-detail')).toContainText('Liczba larw do przełożenia: 32');
      await expect(page.getByTestId('qr-breeding-frame-detail')).toContainText('Kod NFC: TAG-RF-10');

      // Create a second idle frame for fallback routing test
      await page.getByRole('button', { name: '← Zasoby' }).click();
      await expect(page.getByTestId('qr-resources-tab-breedingFrames')).toHaveAttribute('aria-pressed', 'true');
      await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-IDLE');
      await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('18');
      await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
      const idleFrameId = await frameSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: 'RF-IDLE' }).getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));

      await page.getByRole('button', { name: '← Hodowla matek' }).click();

      // Create 2 planned batches for RF-10 (2026-07-20 and 2026-07-10)
      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batch1 = page.locator('[data-testid^="qr-batch-"]').first();
      const batch1Id = (await batch1.getAttribute('data-testid')).replace('qr-batch-', '');
      await batch1.click();
      await page.getByTestId(`qr-assign-graftedAt-${batch1Id}`).fill('2026-07-20');
      await page.getByTestId(`qr-assign-frame-${batch1Id}`).selectOption(frameId);
      await page.getByTestId(`qr-save-resources-${batch1Id}`).click();
      await page.getByRole('button', { name: '← Lista serii' }).click();

      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batch2 = page.locator('[data-testid^="qr-batch-"]').filter({ hasText: '/2' }).first();
      const batch2Id = (await batch2.getAttribute('data-testid')).replace('qr-batch-', '');
      await batch2.click();
      await page.getByTestId(`qr-assign-graftedAt-${batch2Id}`).fill('2026-07-10');
      await page.getByTestId(`qr-assign-frame-${batch2Id}`).selectOption(frameId);
      await page.getByTestId(`qr-save-resources-${batch2Id}`).click();
      await page.getByRole('button', { name: '← Lista serii' }).click();

      // NFC scan for RF-10 with only planned batches -> navigates to earliest scheduled batch (batch2)
      await page.evaluate((id) => { window.location.hash = `#breeding-frame/${id}`; }, frameId);
      await expect(page.getByTestId(`qr-batch-${batch2Id}`)).toContainText('2026/2');
      await expect(page.getByTestId(`qr-batch-frame-${batch2Id}`)).toContainText('RF-10');

      // Starting a batch without selecting a breeding frame is rejected
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batch3 = page.locator('[data-testid^="qr-batch-"]').filter({ hasText: '/3' }).first();
      const batch3Id = (await batch3.getAttribute('data-testid')).replace('qr-batch-', '');
      await batch3.click();
      await batch3.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '5 · car. Galicja' });
      await batch3.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '6' });
      await page.getByTestId('qr-input-graftCount').fill('24');
      await batch3.getByTestId('qr-input-graftedAt').fill('2026-07-05');
      await batch3.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(batch3).toContainText('Zaplanowana');
      await expect(page.getByText('Wybierz ramkę hodowlaną z tagiem NFC.')).toBeVisible();
      await page.getByText('✕').click();

      // Select RF-10 (graftCount auto-fills to 32) and start batch3
      await batch3.locator('select[data-testid^="qr-breeding-frame-"]').selectOption(frameId);
      await expect(page.getByTestId('qr-input-graftCount')).toHaveValue('32');
      await batch3.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(batch3).toContainText('W starterze');

      // Deleting RF-10 while assigned to active batch3 is rejected
      await page.getByRole('button', { name: 'Zasoby' }).click();
      await expect(page.getByTestId('qr-resources-tab-breedingFrames')).toHaveAttribute('aria-pressed', 'true');
      await frameSection.locator(`[data-testid="qr-resource-${frameId}"]`).getByRole('button', { name: 'Usuń' }).click();
      await expect(page.getByText('Nie można usunąć ramki hodowlanej przypisanej do aktywnej serii.')).toBeVisible();
      await page.getByText('✕').click();

      // NFC scan for RF-10 now prioritizes active batch3 over planned batches
      await page.evaluate((tag) => { window.location.hash = `#breeding-frame/${tag}`; }, 'TAG-RF-10');
      await expect(page.getByTestId(`qr-batch-${batch3Id}`)).toContainText('W starterze');
      await expect(page.getByTestId(`qr-batch-frame-${batch3Id}`)).toContainText('RF-10');

      // NFC scan for RF-IDLE (no active or planned batches) -> navigates to series list
      await page.evaluate((id) => { window.location.hash = `#breeding-frame/${id}`; }, idleFrameId);
      await expect(page.getByTestId('queen-rearing-view')).toBeVisible();
      await expect(page.getByRole('button', { name: 'Utwórz zaplanowaną serię' })).toBeVisible();
    });

  test('breeding frame validation: empty number and non-positive larvae count are rejected (NEW-02)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'qr-validation-user', email: 'qrval@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-queen-rearing').click();
    await page.getByTestId('queen-rearing-toggle').check();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByRole('button', { name: 'Zasoby' }).click();
    await page.getByTestId('qr-resources-tab-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('0');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
    await expect(page.getByText('Podaj numer ramki hodowlanej.')).toBeVisible();
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-VAL');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
    await expect(page.getByText('Podaj dodatnią liczbę larw do przełożenia.')).toBeVisible();
  });

});
