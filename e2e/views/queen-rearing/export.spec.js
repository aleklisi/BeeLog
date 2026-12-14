const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { parseSemicolonCsv } = require('../../helpers/csv');

const fs = require('node:fs/promises');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingView (eksport)', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing-csv-export/spec.md — Sekcja eksportu z dwiema akcjami CSV' }] }, () => {
  test('configures Free-Tier Trello integration, exports batch without duplicates, and moves card on stage transition', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'trello-user', email: 'trello@beelog.test' }));

    const trelloCalls = [];
    const boardLabels = [];
    const cardChecklists = {};
    let createdCardCount = 0;

    await page.route('https://api.trello.com/1/**', async route => {
      const request = route.request();
      const url = new URL(request.url());
      const path = url.pathname.replace(/^\/1/, '');
      const method = request.method();
      const body = request.postDataJSON ? request.postDataJSON() : null;
      trelloCalls.push({ method, path, body });

      if (method === 'GET' && path === '/members/me/boards') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([{ id: 'board-1', name: 'Hodowla Matek', closed: false }])
        });
      }
      if (method === 'GET' && path === '/boards/board-1/lists') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([
            { id: 'list-planned', name: 'Zaplanowane', closed: false },
            { id: 'list-starter', name: 'Starter', closed: false },
            { id: 'list-finisher', name: 'Finisher', closed: false },
            { id: 'list-incubator', name: 'Cieplarka', closed: false },
            { id: 'list-done', name: 'Zakończone', closed: false }
          ])
        });
      }
      if (method === 'GET' && path === '/boards/board-1/labels') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(boardLabels)
        });
      }
      if (method === 'POST' && path === '/boards/board-1/labels') {
        const label = { id: `lbl-${boardLabels.length + 1}`, name: body.name, color: body.color };
        boardLabels.push(label);
        return route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(label) });
      }
      if (method === 'POST' && path === '/cards') {
        createdCardCount += 1;
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            id: 'card-1',
            shortUrl: 'https://trello.com/c/card-1',
            idList: body.idList
          })
        });
      }
      if (method === 'PUT' && path === '/cards/card-1') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            id: 'card-1',
            shortUrl: 'https://trello.com/c/card-1',
            idList: body.idList || 'list-starter'
          })
        });
      }
      if (method === 'GET' && path === '/cards/card-1/checklists') {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(cardChecklists['card-1'] || [])
        });
      }
      if (method === 'DELETE' && path.startsWith('/checklists/')) {
        const clId = path.split('/')[2];
        cardChecklists['card-1'] = (cardChecklists['card-1'] || []).filter(c => c.id !== clId);
        return route.fulfill({ status: 200, contentType: 'application/json', body: '{}' });
      }
      if (method === 'POST' && path === '/cards/card-1/checklists') {
        const cl = { id: `cl-${Date.now()}`, name: body.name, checkItems: [] };
        cardChecklists['card-1'] = [...(cardChecklists['card-1'] || []), cl];
        return route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(cl) });
      }
      if (method === 'POST' && path.endsWith('/checkItems')) {
        return route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({ id: `ci-${Date.now()}`, name: body.name, state: body.checked ? 'complete' : 'incomplete' })
        });
      }
      return route.fulfill({ status: 404, body: 'Not mocked' });
    });

    // Configure Queen Rearing & Trello in Settings
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-queen-rearing').click();
    await page.getByTestId('queen-rearing-toggle').check();
    await page.getByTestId('trello-api-key').fill('test-api-key');
    await page.getByTestId('trello-token').fill('test-token');
    await page.getByTestId('trello-board-url').fill('https://trello.com/b/board-1/hodowla-matek');
    await expect(page.getByTestId('trello-list-select')).toContainText('Zaplanowane');
    await page.getByTestId('trello-fetch-boards').click();

    await expect(page.getByTestId('trello-board-select')).toContainText('Hodowla Matek');
    await page.getByTestId('trello-list-select').selectOption('list-planned');
    await page.getByTestId('trello-list-starter').selectOption('list-starter');
    await page.getByTestId('trello-list-finisher').selectOption('list-finisher');
    await page.getByTestId('trello-list-incubator').selectOption('list-incubator');
    await page.getByTestId('trello-list-completed').selectOption('list-done');

    // Navigate to Queen Rearing and create resources
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByRole('button', { name: 'Zasoby' }).click();

    await page.getByTestId('qr-resource-toggle-breederQueens').click();
    const breederSection = page.getByTestId('qr-resource-section-breederQueens');
    await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
    await breederSection.getByTestId('qr-input-breederQueens-hiveNumber').fill('104');
    await page.getByTestId('qr-resource-save-breederQueens').click();

    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('5');
    await page.getByTestId('qr-resource-save-starterColonies').click();

    await page.getByTestId('qr-resource-toggle-finisherColonies').click();
    await page.getByTestId('qr-resource-section-finisherColonies').getByTestId('qr-input-finisherColonies-hiveNumber').fill('12');
    await page.getByTestId('qr-resource-save-finisherColonies').click();

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-12');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
    await page.getByTestId('qr-resource-save-breedingFrames').click();

    await page.getByRole('button', { name: '← Hodowla matek' }).click();

    // Create and start a batch
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    const batch = page.locator('[data-testid^="qr-batch-"]').first();
    const batchId = (await batch.getAttribute('data-testid')).replace('qr-batch-', '');
    await batch.click();
    await batch.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '104 · car. Galicja' });
    await batch.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
    await batch.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '5' });
    await batch.getByTestId('qr-input-graftedAt').fill('2027-12-01');
    await batch.getByRole('button', { name: 'Rozpocznij serię' }).click();
    await expect(batch).toContainText('W starterze');

    // Export batch to Trello via blue "Exportuj do Trello" button
    const exportBtn = page.getByTestId(`qr-export-trello-${batchId}`);
    await expect(exportBtn).toContainText('Exportuj do Trello');
    await expect(exportBtn).toHaveCSS('background-color', 'rgb(37, 99, 235)');
    await exportBtn.click();
    await expect(page.getByTestId(`qr-trello-card-link-${batchId}`)).toBeVisible();
    await expect(exportBtn).toContainText('Exportuj do Trello');

    expect(createdCardCount).toBe(1);
    const createCall = trelloCalls.find(c => c.method === 'POST' && c.path === '/cards');
    expect(createCall.body.idList).toBe('list-starter');
    expect(createCall.body.name).toContain('car. Galicja 104');
    expect(createCall.body.desc).toContain('Liczba larw (przełożono): 24');
    expect(createCall.body.due).toBe('2027-12-13T12:00:00.000Z');
    expect(createCall.body.idLabels.length).toBeGreaterThan(0);

    const checkItemCalls = trelloCalls.filter(c => c.method === 'POST' && c.path.endsWith('/checkItems'));
    expect(checkItemCalls.some(c => c.body.name.startsWith('[01/12/2027] - ') && c.body.checked === true)).toBe(true);
    expect(checkItemCalls.some(c => c.body.name.startsWith('[11/12/2027] - ') && c.body.checked === false)).toBe(true);

    // Re-export updates existing card without creating duplicates
    await page.getByText('✕').click();
    await page.getByTestId(`qr-export-trello-${batchId}`).click();
    await expect(page.getByText('Seria została wyeksportowana do Trello.')).toBeVisible();
    expect(createdCardCount).toBe(1);
    const updateCalls = trelloCalls.filter(c => c.method === 'PUT' && c.path === '/cards/card-1');
    expect(updateCalls.length).toBeGreaterThanOrEqual(1);

    // Transition stage to Finisher -> automatically moves Trello card to list-finisher
    await page.getByTestId('qr-input-count').fill('18');
    await page.getByTestId('qr-finisher-select').selectOption({ label: '12' });
    await batch.getByRole('button', { name: 'Przenieś do finishera' }).click();
    await expect(batch).toContainText('W finisherze');

    const moveCall = trelloCalls.filter(c => c.method === 'PUT' && c.path === '/cards/card-1').pop();
    expect(moveCall.body.idList).toBe('list-finisher');
  });

  test('queen rearing exports both localized CSV files with parsed rows', async ({ page }) => {
    await page.evaluate(() => {
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        userSettings: { frameTypes: ['Dadant'], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl', enableQueenRearing: true },
        queenRearing: {
          breederQueens: [{ id: 'q1', breed: 'Carnica', line: 'Łódź', markingColor: 'blue', markingCode: '12', hiveNumber: 7, active: false }],
          starterColonies: [{ id: 's1', name: 'Starter; główny', hiveNumber: 10, availability: 'PUSTY', completedSeries: 3, activeBatchId: 'b1' }],
          finisherColonies: [],
          breedingFrames: [{ id: 'f1', number: 'F-1', larvaeCount: 20, nfcTagId: 'tag-1', nfcLink: 'https://example.test/f1' }],
          rearingBatches: [{ id: 'b1', number: '2026/01', status: 'W_STARTERZE', breederQueenId: 'q1', breedingFrameId: 'f1', starterColonyId: 's1', finisherColonyId: null, graftCount: 24, acceptedCount: 18, emergedCount: null, incubatorBar: 'A-2', graftedAt: '2026-05-10', timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: '2026-05-11', isolationAt: null, emergenceAt: null, trelloCardUrl: 'https://trello.test/card' }]
        }
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'csv-user', email: 'csv@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByTestId('qr-view-export').click();
    await expect(page.getByTestId('qr-export-series')).toBeEnabled();
    await page.evaluate(() => {
      window.__csvRevokedUrls = [];
      const revokeObjectURL = URL.revokeObjectURL.bind(URL);
      URL.revokeObjectURL = url => { window.__csvRevokedUrls.push(url); revokeObjectURL(url); };
    });

    const seriesButton = page.getByTestId('qr-export-series');
    expect((await seriesButton.boundingBox()).height).toBeGreaterThanOrEqual(44);
    const seriesDownloadPromise = page.waitForEvent('download');
    await seriesButton.focus();
    await page.keyboard.press('Enter');
    const seriesDownload = await seriesDownloadPromise;
    expect(seriesDownload.suggestedFilename()).toMatch(/^beelog-hodowla-matek-serie-\d{4}-\d{2}-\d{2}\.csv$/);
    const seriesRows = parseSemicolonCsv(await fs.readFile(await seriesDownload.path(), 'utf8'));
    await expect.poll(() => page.evaluate(() => window.__csvRevokedUrls.length)).toBe(1);
    expect(seriesRows[0]).toHaveLength(16);
    expect(seriesRows[0][0]).toBe('Numer serii');
    expect(seriesRows[1]).toContain('W starterze');
    expect(seriesRows[1].some(value => value.includes('Łódź'))).toBe(true);
    expect(seriesRows[1]).toContain('2026-05-10');
    expect(seriesRows[1]).toContain('https://trello.test/card');

    const resourcesDownloadPromise = page.waitForEvent('download');
    await page.getByTestId('qr-export-resources').click();
    const resourcesDownload = await resourcesDownloadPromise;
    expect(resourcesDownload.suggestedFilename()).toMatch(/^beelog-hodowla-matek-zasoby-\d{4}-\d{2}-\d{2}\.csv$/);
    const resourceRows = parseSemicolonCsv(await fs.readFile(await resourcesDownload.path(), 'utf8'));
    await expect.poll(() => page.evaluate(() => window.__csvRevokedUrls.length)).toBe(2);
    expect(resourceRows[0]).toHaveLength(16);
    expect(resourceRows.some(row => row.includes('Nieaktywna') && row.includes('Łódź'))).toBe(true);
    expect(resourceRows.some(row => row.includes('F-1') && row.includes('https://example.test/f1'))).toBe(true);
    expect(resourceRows.some(row => row.includes('Starter; główny'))).toBe(true);
  });

  test('queen rearing CSV actions are disabled and do not download when their datasets are empty', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      userSettings: { frameTypes: [], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl', enableQueenRearing: true },
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [] }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'csv-empty-user', email: 'csv-empty@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByTestId('qr-view-export').click();
    const downloads = [];
    page.on('download', download => downloads.push(download));
    await expect(page.getByTestId('qr-export-series')).toBeDisabled();
    await expect(page.getByTestId('qr-export-series')).toHaveAttribute('aria-disabled', 'true');
    await expect(page.getByTestId('qr-export-resources')).toBeDisabled();
    await expect(page.getByTestId('qr-export-resources')).toHaveAttribute('aria-disabled', 'true');
    await page.waitForTimeout(100);
    expect(downloads).toHaveLength(0);
  });

});
