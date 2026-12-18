const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingBatchView', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing/spec.md — Progress and complete a rearing batch' }] }, () => {
  test('queen rearing completes a batch directly and completes a zero-acceptance batch', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-cycle-user', email: 'queen@beelog.test' }));
      const year = new Date().getUTCFullYear();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-section-toggle-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await page.getByTestId('main-menu-toggle').click();
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('Hodowla matek');
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
      await expect(page.getByTestId('queen-rearing-view')).toBeVisible();

      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-breederQueens').click();
      const breederSection = page.getByTestId('qr-resource-section-breederQueens');
      await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
      await page.getByTestId('qr-input-markingColor').selectOption('blue');
      await breederSection.getByTestId('qr-input-breederQueens-markingCode').fill('17');
      await breederSection.getByTestId('qr-input-breederQueens-hiveNumber').fill('1');
      await page.getByTestId('qr-resource-save-breederQueens').click();
      await page.waitForTimeout(500);
      await expect(page.getByText('1 · car. Galicja · 🔵 Niebieski 17')).toBeVisible();

      await page.getByTestId('qr-resources-tab-starterColonies').click();
      const starterSection = page.getByTestId('qr-resource-section-starterColonies');
      await starterSection.getByTestId('qr-input-starterColonies-hiveNumber').fill('2');
      await starterSection.getByTestId('qr-resource-save-starterColonies').click();
      await expect(page.getByText('2', { exact: true })).toBeVisible();

      await page.getByTestId('qr-resources-tab-finisherColonies').click();
      const finisherSection = page.getByTestId('qr-resource-section-finisherColonies');
      await finisherSection.getByTestId('qr-input-finisherColonies-hiveNumber').fill('3');
      await finisherSection.getByTestId('qr-resource-save-finisherColonies').click();
      await expect(page.getByText('3', { exact: true })).toBeVisible();

      await page.getByTestId('qr-resources-tab-breedingFrames').click();
      const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
      await expect(frameSection.getByTestId('qr-input-breedingFrames-nfcTagId')).toHaveCount(0);
      await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-01');
      await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
      await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
      await expect(frameSection).toContainText(/RF-01 · 24 larw/);

      await page.getByRole('button', { name: '← Hodowla matek' }).click();

      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const batch = page.locator('[data-testid^="qr-batch-"]').first();
      await expect(batch).toContainText('1 · Zaplanowana');
      await expect(batch).toContainText('Data przełożenia larw:');
      await expect(batch).toContainText('Planowane wygryzienie:');
      await expect(batch.locator('select')).toHaveCount(0);
      await batch.click();
      await batch.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '1 · car. Galicja' });
      await batch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
      await expect(batch.locator('select[data-testid^="qr-starter-"]')).toBeVisible();
      await batch.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '2' });
      await page.getByTestId('qr-input-graftCount').fill('24');
      await batch.getByTestId('qr-input-graftedAt').fill('2026-05-10');
      await batch.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(batch).toContainText('W starterze');
      await expect(batch).toContainText('Przeniesienie do startera: 2026-05-11');

      await page.getByTestId('qr-input-count').fill('10.5');
      await page.getByTestId('qr-finisher-select').selectOption({ label: '3' });
      await batch.getByRole('button', { name: 'Przenieś do finishera' }).click();
      await expect(batch).toContainText('W starterze');
      await expect(page.getByText('Podaj całkowitą liczbę dla tego etapu.')).toBeVisible();
      await page.getByText('✕').click();
      await page.getByTestId('qr-input-count').fill('25');
      await batch.getByRole('button', { name: 'Przenieś do finishera' }).click();
      await expect(batch).toContainText('W starterze');
      await expect(page.getByText('Liczba przyjętych mateczników musi wynosić od 1 do liczby przełożonych larw.')).toBeVisible();
      await page.getByText('✕').click();

      await page.getByTestId('qr-input-count').fill('20');
      await batch.getByRole('button', { name: 'Przenieś do finishera' }).click();
      await expect(batch).toContainText('W finisherze');
      await page.getByTestId('qr-input-count').fill('5');
      await batch.getByRole('button', { name: 'Zakończ bezpośrednio' }).click();
      await expect(batch).toContainText('Zakończona');
      await expect(batch).toContainText('Wygryzione: 5');
      await page.getByRole('button', { name: 'Zasoby' }).click();
      await page.getByTestId('qr-resources-tab-starterColonies').click();
      await expect(page.getByText('2', { exact: true })).toBeVisible();
      await page.getByTestId('qr-resources-tab-finisherColonies').click();
      await expect(page.getByText('3', { exact: true })).toBeVisible();
      await page.getByRole('button', { name: '← Hodowla matek' }).click();
      // Back returns to the batch detail that opened the resources, not straight to the list.
      await page.getByRole('button', { name: '← Lista serii' }).click();

      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const plannedBatches = () => page.locator('[data-testid^="qr-batch-"]').filter({ hasText: 'Zaplanowana' });
      const zeroBatchId = await plannedBatches().first().getAttribute('data-testid');
      const zeroBatch = page.getByTestId(zeroBatchId);
      await expect(zeroBatch).toContainText('Zaplanowana');
      await zeroBatch.click();
      await zeroBatch.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '1 · car. Galicja' });
      await zeroBatch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
      await zeroBatch.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '2' });
      await page.getByTestId('qr-input-graftCount').fill('24');
      await page.getByTestId('qr-input-graftedAt').fill('2026-05-11');
      await zeroBatch.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await expect(zeroBatch).toContainText('W starterze');
      await page.getByTestId('qr-input-count').fill('0');
      await zeroBatch.getByRole('button', { name: 'Zakończ bez przyjętych mateczników' }).click();
      await expect(zeroBatch).toContainText('Zakończona');
      await page.getByRole('button', { name: '← Lista serii' }).click();

      await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
      const incubatorBatchId = await plannedBatches().first().getAttribute('data-testid');
      const incubatorBatch = page.getByTestId(incubatorBatchId);
      await incubatorBatch.click();
      await incubatorBatch.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '1 · car. Galicja' });
      await incubatorBatch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
      await incubatorBatch.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '2' });
      await page.getByTestId('qr-input-graftCount').fill('24');
      await page.getByTestId('qr-input-graftedAt').fill('2026-05-12');
      await incubatorBatch.getByRole('button', { name: 'Rozpocznij serię' }).click();
      await page.getByTestId('qr-input-count').fill('10');
      await page.getByTestId('qr-finisher-select').selectOption({ label: '3' });
      await incubatorBatch.getByRole('button', { name: 'Przenieś do finishera' }).click();
      await page.getByTestId('qr-input-incubatorBar').fill('B-4');
      await incubatorBatch.getByRole('button', { name: 'Przenieś do inkubatora' }).click();
      await expect(incubatorBatch).toContainText('W inkubatorze');
      await expect(incubatorBatch).toContainText('Listwa inkubatorowa: B-4');
      await page.getByTestId('qr-input-count').fill('7');
      await incubatorBatch.getByRole('button', { name: 'Zakończ serię' }).click();
      await expect(incubatorBatch).toContainText('Zakończona');
      await expect(incubatorBatch).toContainText('Wygryzione: 7');
      await expect(incubatorBatch).toContainText('Listwa inkubatorowa: B-4');
    });

  test('queen-rearing independent starter and finisher assignment without status change, conflict warning, and same-day handover', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-assign-user', email: 'assign@beelog.test' }));

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-queen-rearing').click();
    await page.getByTestId('queen-rearing-toggle').check();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    // Setup resources: starter 21, starter 22, finisher 31
    await page.getByRole('button', { name: 'Zasoby' }).click();
    await page.getByTestId('qr-resources-tab-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('21');
    await page.getByTestId('qr-resource-save-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('22');
    await page.getByTestId('qr-resource-save-starterColonies').click();

    await page.getByTestId('qr-resources-tab-finisherColonies').click();
    await page.getByTestId('qr-resource-section-finisherColonies').getByTestId('qr-input-finisherColonies-hiveNumber').fill('31');
    await page.getByTestId('qr-resource-save-finisherColonies').click();

    await page.getByTestId('qr-resources-tab-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-ASSIGN');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
    await page.getByRole('button', { name: '← Hodowla matek' }).click();

    // Create Planned Batch 1 (2026-12-01 -> starter ends 2026-12-02, finisher 2026-12-02..2026-12-11)
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    const batch1 = page.locator('[data-testid^="qr-batch-"]').first();
    const batch1IdAttr = await batch1.getAttribute('data-testid');
    const batch1Id = batch1IdAttr.replace('qr-batch-', '');
    await batch1.click();

    // Assign starter 21, finisher 31, and breeding frame independently without changing status (remains Zaplanowana)
    await page.getByTestId(`qr-assign-graftedAt-${batch1Id}`).fill('2026-12-01');
    await page.getByTestId(`qr-assign-starter-${batch1Id}`).selectOption({ label: '21' });
    await page.getByTestId(`qr-assign-finisher-${batch1Id}`).selectOption({ label: '31' });
    await page.getByTestId(`qr-assign-frame-${batch1Id}`).selectOption({ index: 1 });
    await page.getByTestId(`qr-save-resources-${batch1Id}`).click();
    await expect(batch1).toContainText('Zaplanowana');
    await expect(batch1).toContainText('Starter: 21');
    await expect(batch1).toContainText('Finisher: 31');

    // Change starter to 22 and remove finisher, still Zaplanowana
    await page.getByTestId(`qr-assign-starter-${batch1Id}`).selectOption({ label: '22' });
    await page.getByTestId(`qr-assign-finisher-${batch1Id}`).selectOption('');
    await page.getByTestId(`qr-save-resources-${batch1Id}`).click();
    await expect(batch1).toContainText('Zaplanowana');
    await expect(batch1).toContainText('Starter: 22');
    await expect(batch1).toContainText('Finisher: —');

    // Restore starter 21 and finisher 31 for conflict & handover checks
    await page.getByTestId(`qr-assign-starter-${batch1Id}`).selectOption({ label: '21' });
    await page.getByTestId(`qr-assign-finisher-${batch1Id}`).selectOption({ label: '31' });
    await page.getByTestId(`qr-save-resources-${batch1Id}`).click();
    await page.getByRole('button', { name: '← Lista serii' }).click();

    // Create Planned Batch 2: overlapping date 2026-12-01 -> conflict warning
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    const batch2 = page.locator('[data-testid^="qr-batch-"]').filter({ hasText: '/2' }).first();
    const batch2IdAttr = await batch2.getAttribute('data-testid');
    const batch2Id = batch2IdAttr.replace('qr-batch-', '');
    await batch2.click();

    await page.getByTestId(`qr-assign-graftedAt-${batch2Id}`).fill('2026-12-01');
    await page.getByTestId(`qr-assign-starter-${batch2Id}`).selectOption({ label: '21' });
    await page.getByTestId(`qr-assign-frame-${batch2Id}`).selectOption({ index: 1 });
    await expect(page.getByTestId('qr-assignment-conflict-warning')).toBeVisible();
    await expect(page.getByTestId('qr-assignment-conflict-warning')).toContainText('Konflikt startera');

    // Trying to save conflicting assignment is rejected
    await page.getByTestId(`qr-save-resources-${batch2Id}`).click();
    await expect(page.getByText('Wybrany starter jest już zarezerwowany.')).toBeVisible();
    await page.getByText('✕').click();

    // Same-day handover: Batch 2 starts starter on 2026-12-02 (exact end date of Batch 1 starter) -> allowed!
    await page.getByTestId(`qr-assign-graftedAt-${batch2Id}`).fill('2026-12-02');
    await expect(page.getByTestId('qr-assignment-conflict-warning')).toHaveCount(0);
    await expect(page.getByTestId('qr-assignment-handover-info')).toBeVisible();
    await page.getByTestId(`qr-save-resources-${batch2Id}`).click();
    await expect(batch2).toContainText('Zaplanowana');
    await expect(batch2).toContainText('Starter: 21');
  });

  test('queen rearing combines same-day starter series, releases resources, and persists notes', async ({ page }) => {
      await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
        userSettings: { frameTypes: [], ulikTypes: [], breedLines: ['car. Galicja'], hatchingToMatingDays: 10, darkMode: false, language: 'pl', enableQueenRearing: true },
        queenRearing: {
          breederQueens: [
            { id: 'q1', breed: 'car.', line: 'Galicja', markingColor: 'blue', markingCode: '17', hiveNumber: 101, active: true }
          ],
          starterColonies: [
            { id: 's1', name: 'Starter 1', hiveNumber: 2, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'b1' }
          ],
          finisherColonies: [
            { id: 'f1', name: 'Finisher 1', hiveNumber: 3, availability: 'ZAJETY', completedSeries: 0, activeBatchId: 'b2' }
          ],
          breedingFrames: [
            { id: 'bf1', number: 'RF-01', larvaeCount: 24, nfcTagId: 'qr-1', nfcLink: '' },
            { id: 'bf2', number: 'RF-02', larvaeCount: 24, nfcTagId: 'qr-2', nfcLink: '' }
          ],
          rearingBatches: [
            { id: 'b1', number: '2026/01', status: 'W_STARTERZE', breederQueenId: 'q1', breedingFrameId: 'bf1', starterColonyId: 's1', finisherColonyId: null, graftCount: 10, acceptedCount: null, emergedCount: null, incubatorBar: null, graftedAt: '2026-05-10', timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: '2026-05-11', isolationAt: '2026-05-20', emergenceAt: '2026-05-22', notes: '' },
            { id: 'b2', number: '2026/02', status: 'W_FINISHERZE', breederQueenId: 'q1', breedingFrameId: 'bf2', starterColonyId: null, finisherColonyId: 'f1', graftCount: 10, acceptedCount: 10, emergedCount: null, incubatorBar: null, graftedAt: '2026-05-10', timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: '2026-05-11', isolationAt: '2026-05-20', emergenceAt: '2026-05-22', notes: '' },
            { id: 'b3', number: '2026/03', status: 'ZAPLANOWANA', breederQueenId: 'q1', breedingFrameId: 'bf1', starterColonyId: null, finisherColonyId: null, graftCount: 10, acceptedCount: null, emergedCount: null, incubatorBar: null, graftedAt: '2026-05-10', timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: '2026-05-11', isolationAt: '2026-05-20', emergenceAt: '2026-05-22', notes: '' },
            { id: 'b4', number: '2026/04', status: 'W_STARTERZE', breederQueenId: 'q1', breedingFrameId: 'bf1', starterColonyId: null, finisherColonyId: null, graftCount: 10, acceptedCount: null, emergedCount: null, incubatorBar: null, graftedAt: '2026-05-11', timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: '2026-05-12', isolationAt: '2026-05-21', emergenceAt: '2026-05-23', notes: '' }
          ]
        }
      })));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'combine-user', email: 'combine@beelog.test' }));

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
      await expect(page.getByTestId('queen-rearing-view')).toBeVisible();

      // Different-day starter batch b4 has no combine button
      await page.getByTestId('qr-batch-b4').click();
      await expect(page.getByTestId('qr-combine-btn-b4')).toHaveCount(0);
      await page.getByRole('button', { name: '← Lista serii' }).click();

      // Finisher batch b2 has no combine button
      await page.getByTestId('qr-batch-b2').click();
      await expect(page.getByTestId('qr-combine-btn-b2')).toHaveCount(0);
      await page.getByRole('button', { name: '← Lista serii' }).click();

      // Starter batch b1 with same-day peer b2 has combine button
      await page.getByTestId('qr-batch-b1').click();
      await expect(page.getByTestId('qr-combine-btn-b1')).toBeVisible();
      await page.getByTestId('qr-combine-btn-b1').click();

      const modal = page.getByTestId('qr-combine-modal');
      await expect(modal).toBeVisible();
      await expect(modal.getByTestId('qr-combine-target-b2')).toBeVisible();
      await expect(modal.getByTestId('qr-combine-target-b1')).toHaveCount(0);
      await expect(modal.getByTestId('qr-combine-target-b3')).toHaveCount(0);
      await expect(modal.getByTestId('qr-combine-target-b4')).toHaveCount(0);

      await modal.getByTestId('qr-combine-accepted-count').fill('8');
      await modal.getByTestId('qr-combine-target-b2').click();
      await expect(modal.getByTestId('qr-combine-preview')).toContainText('Nowa liczba przyjętych mateczników: 18');
      await expect(modal.getByTestId('qr-combine-preview')).toContainText('Skomasowano z serią');
      await expect(modal.getByTestId('qr-combine-preview')).toContainText('2026/01');
      await expect(modal.getByTestId('qr-combine-preview')).toContainText('Skomasowano do serii');
      await expect(modal.getByTestId('qr-combine-preview')).toContainText('2026/02');
      await modal.getByTestId('qr-combine-confirm').click();

      await expect(modal).toHaveCount(0);
      await expect(page.getByTestId('qr-batch-b1')).toContainText('Zakończona');
      await expect(page.getByTestId('qr-combined-into-b1-b2')).toHaveText('2026/02');

      // Verify starter s1 released and completedSeries incremented
      const e2eState = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      const starter1 = e2eState.queenRearing.starterColonies.find(c => c.id === 's1');
      expect(starter1.availability).toBe('PUSTY');
      expect(starter1.activeBatchId).toBeNull();
      expect(starter1.completedSeries).toBe(1);

      // Navigate to target batch b2 and verify summed accepted count and clickable record
      await page.getByRole('button', { name: '← Lista serii' }).click();
      await page.getByTestId('qr-batch-b2').click();
      await expect(page.getByTestId('qr-batch-b2')).toContainText('Przełożone larwy: 18');
      await expect(page.getByTestId('qr-batch-b2')).toContainText('Przyjęte: 18');
      await expect(page.getByTestId('qr-combined-from-b2-b1')).toHaveText('2026/01');

      // Clicking the series number navigates to the other series
      await page.getByTestId('qr-combined-from-b2-b1').click();
      await expect(page.getByTestId('qr-batch-b1')).toContainText('Zakończona');
      await page.getByTestId('qr-combined-into-b1-b2').click();
      await expect(page.getByTestId('qr-batch-b2')).toContainText('Przyjęte: 18');

      // Edit user notes and save, then reload to verify persistence
      await page.getByTestId('qr-input-notes-b2').fill('Dodatkowa uwaga');
      await page.getByTestId('qr-save-notes-b2').click();
      await expect(page.getByTestId('qr-batch-notes-display-b2')).toContainText('Dodatkowa uwaga');

      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'combine-user', email: 'combine@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
      await page.getByTestId('qr-batch-b2').click();
      await expect(page.getByTestId('qr-batch-notes-display-b2')).toContainText('Dodatkowa uwaga');
    });

});
