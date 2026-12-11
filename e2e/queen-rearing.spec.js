const { test, expect } = require('@playwright/test');
const fs = require('node:fs/promises');

function parseSemicolonCsv(source) {
  const rows = [];
  let row = [], field = '', quoted = false;
  const input = source.replace(/^\uFEFF/, '');
  for (let i = 0; i < input.length; i++) {
    const ch = input[i];
    if (quoted && ch === '"' && input[i + 1] === '"') { field += '"'; i++; }
    else if (ch === '"') quoted = !quoted;
    else if (!quoted && ch === ';') { row.push(field); field = ''; }
    else if (!quoted && ch === '\n') { row.push(field.replace(/\r$/, '')); rows.push(row); row = []; field = ''; }
    else field += ch;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  return rows;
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
    await page.getByTestId('qr-resource-toggle-breederQueens').click();
    const breederSection = page.getByTestId('qr-resource-section-breederQueens');
    await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
    await page.getByTestId('qr-input-markingColor').selectOption('blue');
    await breederSection.getByTestId('qr-input-breederQueens-markingCode').fill('17');
    await breederSection.getByTestId('qr-input-breederQueens-hiveNumber').fill('1');
    await page.getByTestId('qr-resource-save-breederQueens').click();
    await page.waitForTimeout(500);
    await expect(page.getByText('1 · car. Galicja · 🔵 Niebieski 17')).toBeVisible();

    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    const starterSection = page.getByTestId('qr-resource-section-starterColonies');
    await starterSection.getByTestId('qr-input-starterColonies-hiveNumber').fill('2');
    await starterSection.getByTestId('qr-resource-save-starterColonies').click();
    await expect(page.getByText('2', { exact: true })).toBeVisible();

    await page.getByTestId('qr-resource-toggle-finisherColonies').click();
    const finisherSection = page.getByTestId('qr-resource-section-finisherColonies');
    await finisherSection.getByTestId('qr-input-finisherColonies-hiveNumber').fill('3');
    await finisherSection.getByTestId('qr-resource-save-finisherColonies').click();
    await expect(page.getByText('3', { exact: true })).toBeVisible();

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await expect(frameSection.getByTestId('qr-input-breedingFrames-nfcTagId')).toHaveCount(0);
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-01');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
    await expect(frameSection).toContainText(/RF-01 · 24 larw · NFC: qr-/);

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
    await expect(page.getByText('2', { exact: true })).toBeVisible();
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

test('queen-rearing batches sort by series number and show urgency', async ({ page }) => {
    await page.evaluate(() => {
      const zone = 'Europe/Warsaw';
      const local = (epoch) => {
        const parts = new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date(epoch));
        const value = Object.fromEntries(parts.map(part => [part.type, part.value]));
        return `${value.year}-${value.month}-${value.day}T${value.hour}:${value.minute}`;
      };
      const now = Date.now();
      const batch = (id, number, status, deadline) => ({
        id, number, status, breederQueenId: 'queen', graftCount: 24, acceptedCount: 12,
        emergedCount: null, timeZone: zone, graftedAt: local(now), starterDurationDays: 2, isolationDay: 10, emergenceDay: 11,
        starterTransferAt: status === 'W_STARTERZE' ? local(deadline) : null,
        isolationAt: status === 'W_FINISHERZE' ? local(deadline) : null,
        emergenceAt: status === 'W_CIEPLARCE' ? local(deadline) : null
      });
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, notes: {}, userSettings: {
          frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
          hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
          enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
        },
        queenRearing: {
          breederQueens: [{ id: 'queen', breed: 'Carniolan', line: 'Galicja', hiveNumber: 1, active: true }],
          starterColonies: [], finisherColonies: [], sequences: {},
          rearingBatches: [
            batch('overdue', '2026/01', 'W_STARTERZE', now - 60 * 60 * 1000),
            batch('soon', '2026/02', 'W_FINISHERZE', now + 2 * 60 * 60 * 1000),
            batch('future', '2026/03', 'W_CIEPLARCE', now + 3 * 24 * 60 * 60 * 1000),
            batch('planned', '2026/04', 'ZAPLANOWANA', null),
            batch('completed', '2026/05', 'ZAKONCZONA', null)
          ]
        }
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-alert-user', email: 'alerts@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    const rows = page.locator('[data-testid^="qr-batch-"]');
    await expect(rows).toHaveCount(5);
    await expect(rows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-completed');
    await expect(rows.nth(1)).toHaveAttribute('data-testid', 'qr-batch-planned');
    await expect(rows.nth(2)).toHaveAttribute('data-testid', 'qr-batch-future');
    await expect(rows.nth(3)).toHaveAttribute('data-testid', 'qr-batch-soon');
    await expect(rows.nth(4)).toHaveAttribute('data-testid', 'qr-batch-overdue');
    const overdue = page.getByTestId('qr-batch-overdue');
    await expect(overdue.locator('select')).toHaveCount(0);
    await overdue.click();
    await expect(page.getByTestId('qr-next-action-overdue')).toContainText('Opóźnienie:');
    await expect(page.getByTestId('qr-next-action-overdue')).toContainText('2 h');
    await expect(page.getByTestId('qr-next-action-overdue')).toHaveCSS('background-color', 'rgb(231, 76, 60)');
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await page.getByTestId('qr-batch-soon').click();
    await expect(page.getByTestId('qr-next-action-soon')).toContainText('Termin za 2 h');
    await expect(page.getByTestId('qr-next-action-soon')).toHaveCSS('background-color', 'rgb(241, 196, 15)');
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await page.getByTestId('qr-batch-future').click();
    await expect(page.getByTestId('qr-next-action-future')).toContainText('Termin za 3 d');
    await expect(page.getByTestId('qr-next-action-future')).toHaveCSS('background-color', 'rgb(39, 174, 96)');
  });

test('queen-rearing displays red action alert for overdue and today batches with accessibility and language support', async ({ page }) => {
    let nowIso;
    await page.evaluate(() => {
      const zone = 'Europe/Warsaw';
      const local = (epoch) => {
        const parts = new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date(epoch));
        const value = Object.fromEntries(parts.map(part => [part.type, part.value]));
        return `${value.year}-${value.month}-${value.day}T${value.hour}:${value.minute}`;
      };
      const now = Date.now();
      const todayDate = local(now).slice(0, 10);
      const batch = (id, number, status, deadlineStr) => ({
        id, number, status, breederQueenId: 'queen', graftCount: 24, acceptedCount: 12,
        emergedCount: null, timeZone: zone, graftedAt: `${todayDate}T08:00`, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11,
        starterTransferAt: status === 'W_STARTERZE' ? deadlineStr : null,
        isolationAt: status === 'W_FINISHERZE' ? deadlineStr : null,
        emergenceAt: status === 'W_CIEPLARCE' ? deadlineStr : null
      });
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, notes: {}, userSettings: {
          frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
          hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
          enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
        },
        queenRearing: {
          breederQueens: [{ id: 'queen', breed: 'Carniolan', line: 'Galicja', hiveNumber: 1, active: true }],
          starterColonies: [], finisherColonies: [], sequences: {},
          rearingBatches: [
            batch('overdue', '2026/01', 'W_STARTERZE', local(now - 24 * 60 * 60 * 1000)),
            batch('today', '2026/02', 'W_FINISHERZE', `${todayDate}T23:59`),
            batch('future', '2026/03', 'W_CIEPLARCE', local(now + 3 * 24 * 60 * 60 * 1000)),
            batch('planned', '2026/04', 'ZAPLANOWANA', null),
            batch('completed', '2026/05', 'ZAKONCZONA', null)
          ]
        }
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-alert-user', email: 'alerts@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    // Verify overdue batch alert
    const overdueAlert = page.getByTestId('qr-action-alert-overdue');
    await expect(overdueAlert).toBeVisible();
    await expect(overdueAlert).toHaveText('!');
    await expect(overdueAlert).toHaveCSS('color', 'rgb(231, 76, 60)');
    const overdueTitle = await overdueAlert.getAttribute('title');
    const overdueAria = await overdueAlert.getAttribute('aria-label');
    expect(overdueTitle).toContain('Transfer:');
    expect(overdueAria).toBe(overdueTitle);

    // Verify today batch alert (action scheduled for today even though hour is later)
    const todayAlert = page.getByTestId('qr-action-alert-today');
    await expect(todayAlert).toBeVisible();
    await expect(todayAlert).toHaveText('!');
    await expect(todayAlert).toHaveCSS('color', 'rgb(231, 76, 60)');
    const todayTitle = await todayAlert.getAttribute('title');
    const todayAria = await todayAlert.getAttribute('aria-label');
    expect(todayTitle).toContain('Izolacja:');
    expect(todayAria).toBe(todayTitle);

    // Verify future, planned, and completed batches have NO alert
    await expect(page.getByTestId('qr-action-alert-future')).toHaveCount(0);
    await expect(page.getByTestId('qr-action-alert-planned')).toHaveCount(0);
    await expect(page.getByTestId('qr-action-alert-completed')).toHaveCount(0);

    // Verify clicking alert does not navigate into batch detail view (stops propagation)
    await overdueAlert.click();
    await expect(page.getByTestId('qr-batch-overdue')).toBeVisible();
    await expect(page.getByTestId('qr-next-action-overdue')).toHaveCount(0);

    // Verify keyboard navigation focuses the alert button and exposes aria-label
    await overdueAlert.focus();
    await expect(overdueAlert).toBeFocused();

    // Verify English translations for alert
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-ogolne').click();
    await page.getByTestId('language-select').selectOption('en');
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Main navigation' }).getByRole('button', { name: 'Queen rearing' }).click();

    const enTodayAlert = page.getByTestId('qr-action-alert-today');
    await expect(enTodayAlert).toBeVisible();
    const enTodayTitle = await enTodayAlert.getAttribute('title');
    const enTodayAria = await enTodayAlert.getAttribute('aria-label');
    expect(enTodayTitle).toContain('Isolation:');
    expect(enTodayAria).toBe(enTodayTitle);

    const enOverdueAlert = page.getByTestId('qr-action-alert-overdue');
    await expect(enOverdueAlert).toBeVisible();
    const enOverdueTitle = await enOverdueAlert.getAttribute('title');
    const enOverdueAria = await enOverdueAlert.getAttribute('aria-label');
    expect(enOverdueTitle).toContain('Transfer:');
    expect(enOverdueAria).toBe(enOverdueTitle);
  });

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
    await page.getByTestId('qr-resource-toggle-breederQueens').click();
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
    await page.getByTestId('qr-resource-toggle-breederQueens').click();
    queenRow = page.locator(`[data-testid="qr-resource-${queenId}"]`);
    await expect(queenRow).toContainText('cau. M');

    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    const starterSection = page.getByTestId('qr-resource-section-starterColonies');
    await starterSection.getByTestId('qr-input-starterColonies-hiveNumber').fill('7');
    await starterSection.getByTestId('qr-resource-save-starterColonies').click();
    const starterRow = starterSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: '7' });
    const starterId = await starterRow.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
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
    queenRow = page.locator(`[data-testid="qr-resource-${queenId}"]`);
    await queenRow.getByRole('button', { name: 'Usuń' }).click();
    await expect(page.getByText('Nie można usunąć matki reprodukcyjnej powiązanej z serią. Zamiast tego ją wycofaj.')).toBeVisible();
    await expect(queenRow).toBeVisible();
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
    const releasedStarter = page.locator(`[data-testid="qr-resource-${starterId}"]`);
    const releasedQueen = page.locator(`[data-testid="qr-resource-${queenId}"]`);
    await expect(releasedStarter).toBeVisible();
    await releasedStarter.getByRole('button', { name: 'Usuń' }).click();
    await expect(releasedStarter).toHaveCount(0);
    await releasedQueen.getByRole('button', { name: 'Usuń' }).click();
    await expect(releasedQueen).toHaveCount(0);
  });

test('queen rearing work calendar displays weekly events, visual distinction, navigation and navigation to batch detail', async ({ page }) => {
    await page.evaluate(() => {
      const formatLocalDate = (date) => {
        const pad = (n) => String(n).padStart(2, '0');
        return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
      };
      const now = new Date();
      const today = formatLocalDate(now);
      const sevenDaysAgo = formatLocalDate(new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000));

      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, notes: {}, userSettings: {
          frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
          hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
          enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 1, isolationDay: 10, emergenceDay: 12
        },
        queenRearing: {
          breederQueens: [{ id: 'queen-1', breed: 'Carniolan', line: 'Galicja', hiveNumber: 1, active: true }],
          starterColonies: [], finisherColonies: [], sequences: {},
          rearingBatches: [
            {
              id: 'batch-active',
              number: '2026/01',
              status: 'W_STARTERZE',
              breederQueenId: 'queen-1',
              starterColonyId: null,
              finisherColonyId: null,
              graftCount: 24,
              acceptedCount: 20,
              emergedCount: null,
              incubatorBar: null,
              graftedAt: today,
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 7,
              emergenceDay: 12,
              starterTransferAt: null,
              isolationAt: null,
              emergenceAt: null,
              deadlineEpoch: null
            },
            {
              id: 'batch-active-2',
              number: '2026/02',
              status: 'ZAPLANOWANA',
              breederQueenId: 'queen-1',
              starterColonyId: null,
              finisherColonyId: null,
              graftCount: 20,
              acceptedCount: null,
              emergedCount: null,
              incubatorBar: null,
              graftedAt: today,
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 7,
              emergenceDay: 12,
              starterTransferAt: null,
              isolationAt: null,
              emergenceAt: null,
              deadlineEpoch: null
            },
            {
              id: 'batch-overdue',
              number: '2026/00',
              status: 'W_FINISHERZE',
              breederQueenId: 'queen-1',
              starterColonyId: null,
              finisherColonyId: null,
              graftCount: 24,
              acceptedCount: 18,
              emergedCount: null,
              incubatorBar: null,
              graftedAt: sevenDaysAgo,
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 10,
              emergenceDay: 12,
              starterTransferAt: null,
              isolationAt: null,
              emergenceAt: null,
              deadlineEpoch: null
            },
            {
              id: 'batch-completed',
              number: '2026/99',
              status: 'ZAKONCZONA',
              breederQueenId: 'queen-1',
              starterColonyId: null,
              finisherColonyId: null,
              graftCount: 24,
              acceptedCount: 20,
              emergedCount: 18,
              incubatorBar: null,
              graftedAt: today,
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 10,
              emergenceDay: 12,
              starterTransferAt: null,
              isolationAt: null,
              emergenceAt: null,
              deadlineEpoch: null
            }
          ]
        }
      }));
    });

    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-calendar-user', email: 'calendar@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    // Verify subview switcher buttons exist
    await expect(page.getByTestId('qr-view-list')).toBeVisible();
    await expect(page.getByTestId('qr-view-calendar')).toBeVisible();

    // Switch to calendar subview
    await page.getByTestId('qr-view-calendar').click();
    await expect(page.getByTestId('qr-calendar-week-grid')).toBeVisible();

    // Days are stacked vertically (each day below the previous one)
    const dayBoxes = await page.locator('[data-testid^="qr-calendar-day-"]:not([data-testid="qr-calendar-day-today"])').evaluateAll((els) =>
      els.map((el) => {
        const rect = el.getBoundingClientRect();
        return { x: rect.x, y: rect.y, height: rect.height };
      })
    );
    expect(dayBoxes.length).toBe(7);
    for (let i = 1; i < dayBoxes.length; i++) {
      expect(dayBoxes[i].y).toBeGreaterThanOrEqual(dayBoxes[i - 1].y + dayBoxes[i - 1].height);
    }

    // Today is marked
    await expect(page.getByTestId('qr-calendar-day-today')).toBeVisible();

    // Multiple events on the same day are stacked vertically (one under another)
    const todayDayCard = page.locator('[data-testid^="qr-calendar-day-"]', { has: page.getByTestId('qr-calendar-day-today') });
    const todayEventBoxes = await todayDayCard.locator('[data-testid^="qr-calendar-event-"]').evaluateAll((els) =>
      els.map((el) => {
        const rect = el.getBoundingClientRect();
        return { x: rect.x, y: rect.y, height: rect.height };
      })
    );
    expect(todayEventBoxes.length).toBeGreaterThanOrEqual(2);
    for (let i = 1; i < todayEventBoxes.length; i++) {
      expect(todayEventBoxes[i].y).toBeGreaterThanOrEqual(todayEventBoxes[i - 1].y + todayEventBoxes[i - 1].height);
    }

    // The event for batch-active (grafting today) is shown with series number and stage name
    const activeEvent = page.getByTestId('qr-calendar-event-batch-active').first();
    await expect(activeEvent).toBeVisible();
    await expect(activeEvent).toContainText('2026/01');
    await expect(activeEvent).toContainText('Przekładanie');
    await expect(activeEvent.getByTestId('qr-event-today')).toBeVisible();
    const todayBg = await activeEvent.evaluate((el) => getComputedStyle(el).backgroundColor);

    // Completed batch is omitted
    await expect(page.locator('[data-testid="qr-calendar-event-batch-completed"]')).toHaveCount(0);

    // Navigate to next week: future event is visually distinct
    await page.getByTestId('qr-calendar-next-week').click();
    const futureEvent = page.getByTestId('qr-calendar-event-batch-active').first();
    await expect(futureEvent).toBeVisible();
    await expect(futureEvent.getByTestId('qr-event-future')).toBeVisible();
    const futureBg = await futureEvent.evaluate((el) => getComputedStyle(el).backgroundColor);

    // Navigate to previous week (2x back from next week): overdue event is visually distinct
    await page.getByTestId('qr-calendar-prev-week').click();
    await expect(activeEvent).toBeVisible();
    await page.getByTestId('qr-calendar-prev-week').click();
    const overdueEvent = page.getByTestId('qr-calendar-event-batch-overdue').first();
    await expect(overdueEvent).toBeVisible();
    await expect(overdueEvent.getByTestId('qr-event-overdue')).toBeVisible();
    const overdueBg = await overdueEvent.evaluate((el) => getComputedStyle(el).backgroundColor);

    expect(todayBg).not.toBe(futureBg);
    expect(todayBg).not.toBe(overdueBg);
    expect(futureBg).not.toBe(overdueBg);

    // Navigate further back to an earlier week where no tasks exist
    await page.getByTestId('qr-calendar-prev-week').click();
    await expect(page.getByTestId('qr-calendar-empty')).toBeVisible();
    await expect(page.getByText('Brak zaplanowanych prac w tym tygodniu.')).toBeVisible();

    // Return to current week using the reset button
    await page.getByTestId('qr-calendar-current-week').click();

    const eventCard = page.getByTestId('qr-calendar-event-batch-active').first();
    await expect(eventCard).toBeVisible();

    await eventCard.click();
    await expect(page.getByText('2026/01 · W starterze')).toBeVisible();
    await expect(page.getByRole('button', { name: '← Lista serii' })).toBeVisible();

    // Navigating back returns to calendar view
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await expect(page.getByTestId('qr-calendar-week-grid')).toBeVisible();
  });

test('queen-rearing batch filters: search by series number and breeder queen hive, status filter, and reset', async ({ page }) => {
    await page.evaluate(() => {
      const zone = 'Europe/Warsaw';
      const local = (epoch) => {
        const parts = new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date(epoch));
        const value = Object.fromEntries(parts.map(part => [part.type, part.value]));
        return `${value.year}-${value.month}-${value.day}T${value.hour}:${value.minute}`;
      };
      const now = Date.now();
      const batch = (id, number, status, breederQueenId) => ({
        id, number, status, breederQueenId, graftCount: 24, acceptedCount: 12,
        emergedCount: null, timeZone: zone, graftedAt: local(now), starterDurationDays: 2, isolationDay: 10, emergenceDay: 11,
        starterTransferAt: status === 'W_STARTERZE' ? local(now) : null,
        isolationAt: status === 'W_FINISHERZE' ? local(now) : null,
        emergenceAt: status === 'W_CIEPLARCE' ? local(now) : null
      });
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, notes: {}, userSettings: {
          frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
          hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
          enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
        },
        queenRearing: {
          breederQueens: [
            { id: 'queen-17', breed: 'Carniolan', line: 'Galicja', hiveNumber: 17, active: true },
            { id: 'queen-42', breed: 'Buckfast', line: 'KB', hiveNumber: 42, active: true }
          ],
          starterColonies: [], finisherColonies: [], sequences: {},
          rearingBatches: [
            batch('b-1', '2026/01', 'W_STARTERZE', 'queen-17'),
            batch('b-2', '2026/02', 'W_FINISHERZE', 'queen-42'),
            batch('b-3', '2026/03', 'W_STARTERZE', 'queen-42'),
            batch('b-4', '2026/04', 'ZAPLANOWANA', 'queen-17'),
            batch('b-5', '2026/05', 'ZAKONCZONA', 'queen-17')
          ]
        }
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-filter-user', email: 'filter@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    const searchInput = page.getByTestId('qr-batches-search-input');
    const statusSelect = page.getByTestId('qr-batches-status-filter');
    const resetBtn = page.getByTestId('qr-batches-reset-btn');

    await expect(searchInput).toBeVisible();
    await expect(statusSelect).toBeVisible();
    await expect(resetBtn).toBeVisible();

    // Initial state: all 5 batches visible in urgency order (descending series number)
    const batchRows = page.locator('[data-testid^="qr-batch-"]');
    await expect(batchRows).toHaveCount(5);
    await expect(batchRows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-b-5');
    await expect(batchRows.nth(1)).toHaveAttribute('data-testid', 'qr-batch-b-4');
    await expect(batchRows.nth(2)).toHaveAttribute('data-testid', 'qr-batch-b-3');
    await expect(batchRows.nth(3)).toHaveAttribute('data-testid', 'qr-batch-b-2');
    await expect(batchRows.nth(4)).toHaveAttribute('data-testid', 'qr-batch-b-1');

    // 1. Search by batch number (case-insensitive substring)
    await searchInput.fill('03');
    await expect(batchRows).toHaveCount(1);
    await expect(page.getByTestId('qr-batch-b-3')).toBeVisible();

    // Clear search
    await searchInput.fill('');
    await expect(batchRows).toHaveCount(5);

    // 2. Search by breeder queen hive number
    // Queen with hiveNumber 42 is assigned to b-2 and b-3
    await searchInput.fill('42');
    await expect(batchRows).toHaveCount(2);
    await expect(batchRows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-b-3');
    await expect(batchRows.nth(1)).toHaveAttribute('data-testid', 'qr-batch-b-2');

    // Queen with hiveNumber 17 is assigned to b-1, b-4, b-5
    await searchInput.fill('17');
    await expect(batchRows).toHaveCount(3);
    await expect(batchRows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-b-5');
    await expect(batchRows.nth(1)).toHaveAttribute('data-testid', 'qr-batch-b-4');
    await expect(batchRows.nth(2)).toHaveAttribute('data-testid', 'qr-batch-b-1');

    // 3. Status filter
    await searchInput.fill('');
    await statusSelect.selectOption('W_STARTERZE');
    // Batches in starter: b-1 and b-3
    await expect(batchRows).toHaveCount(2);
    await expect(batchRows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-b-3');
    await expect(batchRows.nth(1)).toHaveAttribute('data-testid', 'qr-batch-b-1');

    // 4. Combined search AND status filter
    // Search '17' AND status 'W_STARTERZE' -> only b-1
    await searchInput.fill('17');
    await expect(batchRows).toHaveCount(1);
    await expect(page.getByTestId('qr-batch-b-1')).toBeVisible();

    // 5. No results state when criteria match nothing
    await searchInput.fill('nonexistent-text');
    await expect(batchRows).toHaveCount(0);
    await expect(page.getByTestId('qr-batches-no-results')).toBeVisible();
    await expect(page.getByText('Brak serii spełniających kryteria.')).toBeVisible();

    // 6. Reset filters from empty results state or filter bar
    await page.getByTestId('qr-batches-no-results-reset').click();
    await expect(searchInput).toHaveValue('');
    await expect(statusSelect).toHaveValue('all');
    await expect(batchRows).toHaveCount(5);
    await expect(batchRows.nth(0)).toHaveAttribute('data-testid', 'qr-batch-b-5');

    // 7. Reset filters using filter bar reset button
    await statusSelect.selectOption('ZAKONCZONA');
    await expect(batchRows).toHaveCount(1);
    await resetBtn.click();
    await expect(statusSelect).toHaveValue('all');
    await expect(batchRows).toHaveCount(5);
  });

test('queen-rearing batch filters distinguishes empty list from empty search results and supports English', async ({ page }) => {
    // Empty batches list
    await page.evaluate(() => {
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, notes: {}, userSettings: {
          frameTypes: ['Dadant'], ulikTypes: ['Apidea'], breedLines: ['Galicja'], darkMode: false,
          hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true,
          enableQueenRearing: true, defaultGraftCount: 24, starterDurationDays: 2, isolationDay: 10, emergenceDay: 11
        },
        queenRearing: {
          breederQueens: [], starterColonies: [], finisherColonies: [], sequences: {}, rearingBatches: []
        }
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-empty-user', email: 'empty@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    // Should show empty state without filter bar
    await expect(page.getByTestId('qr-batches-empty')).toBeVisible();
    await expect(page.getByText('Brak serii.')).toBeVisible();
    await expect(page.getByTestId('qr-batches-filter-bar')).toHaveCount(0);
    await expect(page.getByTestId('qr-batches-no-results')).toHaveCount(0);

    // Switch language to English and add a batch to test English filter labels and placeholders
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-ogolne').click();
    await page.getByTestId('language-select').selectOption('en');

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Main navigation' }).getByRole('button', { name: 'Queen rearing' }).click();

    // Create a planned batch in English
    await page.getByRole('button', { name: 'Create planned batch' }).click();
    await expect(page.getByTestId('qr-batches-filter-bar')).toBeVisible();
    await expect(page.getByTestId('qr-batches-search-input')).toHaveAttribute('placeholder', 'Search series or hive number…');
    await expect(page.getByTestId('qr-batches-reset-btn')).toContainText('Reset filters');

    // Test filter options in English
    const statusSelect = page.getByTestId('qr-batches-status-filter');
    await expect(statusSelect.locator('option[value="all"]')).toContainText('All');
    await expect(statusSelect.locator('option[value="ZAPLANOWANA"]')).toContainText('Planned');
    await expect(statusSelect.locator('option[value="W_STARTERZE"]')).toContainText('In starter');

    // Filter to Completed -> shows English empty results
    await statusSelect.selectOption('ZAKONCZONA');
    await expect(page.getByTestId('qr-batches-no-results')).toBeVisible();
    await expect(page.getByText('No batches match the search criteria.')).toBeVisible();
    await page.getByTestId('qr-batches-no-results-reset').click();
    await expect(statusSelect).toHaveValue('all');
    await expect(page.locator('[data-testid^="qr-batch-"]')).toHaveCount(1);
  });

test('queen-rearing starter and finisher calendar availability: conflict rejection, boundary date reuse, and calendar update on batch deletion', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-calendar-conflict-user', email: 'calendar-conflict@beelog.test' }));

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-queen-rearing').click();
    await page.getByTestId('queen-rearing-toggle').check();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();

    // Setup resources
    await page.getByRole('button', { name: 'Zasoby' }).click();
    await page.getByTestId('qr-resource-toggle-breederQueens').click();
    const breederSection = page.getByTestId('qr-resource-section-breederQueens');
    await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
    await breederSection.getByTestId('qr-input-breederQueens-hiveNumber').fill('10');
    await page.getByTestId('qr-resource-save-breederQueens').click();

    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    const starterSection = page.getByTestId('qr-resource-section-starterColonies');
    await starterSection.getByTestId('qr-input-starterColonies-hiveNumber').fill('20');
    await page.getByTestId('qr-resource-save-starterColonies').click();

    await page.getByTestId('qr-resource-toggle-finisherColonies').click();
    const finisherSection = page.getByTestId('qr-resource-section-finisherColonies');
    await finisherSection.getByTestId('qr-input-finisherColonies-hiveNumber').fill('30');
    await page.getByTestId('qr-resource-save-finisherColonies').click();

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-HANDOVER');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('24');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();

    await page.getByRole('button', { name: '← Hodowla matek' }).click();

    // Create Batch 1: grafted 2026-06-01, transfer 2026-06-02
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    const batch1 = page.locator('[data-testid^="qr-batch-"]').first();
    const batch1Id = await batch1.getAttribute('data-testid');
    await batch1.click();
    await batch1.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '10 · car. Galicja' });
    await batch1.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
    await batch1.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '20' });
    await page.getByTestId('qr-input-graftCount').fill('24');
    await batch1.getByTestId('qr-input-graftedAt').fill('2026-06-01');
    await batch1.getByRole('button', { name: 'Rozpocznij serię' }).click();
    await expect(batch1).toContainText('W starterze');
    await page.getByRole('button', { name: '← Lista serii' }).click();

    // Create Batch 2: propose overlapping date 2026-06-01 for starter 20
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    const batch2 = page.locator('[data-testid^="qr-batch-"]').filter({ hasText: 'Zaplanowana' }).first();
    const batch2Id = await batch2.getAttribute('data-testid');
    await batch2.click();
    await batch2.locator('select[data-testid^="qr-breeder-"]').selectOption({ label: '10 · car. Galicja' });
    await batch2.locator('select[data-testid^="qr-breeding-frame-"]').selectOption({ index: 1 });
    await batch2.locator('select[data-testid^="qr-starter-"]').selectOption({ label: '20' });
    await page.getByTestId('qr-input-graftCount').fill('24');
    await batch2.getByTestId('qr-input-graftedAt').fill('2026-06-01');

    // Check availability display shows Occupied
    const starterAvail = page.locator(`[data-testid^="qr-starter-availability-"]`);
    await expect(starterAvail).toContainText('Zajęty');

    // Attempt to start overlapping batch 2 -> Rejected
    await batch2.getByRole('button', { name: 'Rozpocznij serię' }).click();
    await expect(batch2).toContainText('Zaplanowana');
    await expect(page.getByText('Wybrany starter jest już zarezerwowany.')).toBeVisible();
    await page.getByText('✕').click();

    // Move Batch 1 to finisher 30
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await page.getByTestId(batch1Id).click();
    await page.getByTestId('qr-input-count').fill('18');
    await page.getByTestId('qr-finisher-select').selectOption({ label: '30' });
    await page.getByTestId(batch1Id).getByRole('button', { name: 'Przenieś do finishera' }).click();
    await expect(page.getByTestId(batch1Id)).toContainText('W finisherze');
    await page.getByRole('button', { name: '← Lista serii' }).click();

    // Batch 2: reuse starter 20 starting exactly on previous transfer date 2026-06-02
    await page.getByTestId(batch2Id).click();
    await batch2.getByTestId('qr-input-graftedAt').fill('2026-06-02');
    await expect(starterAvail).toContainText('Wolny');
    await batch2.getByRole('button', { name: 'Rozpocznij serię' }).click();
    await expect(page.getByTestId(batch2Id)).toContainText('W starterze');

    // Finisher conflict check: Batch 1 occupies finisher 30 (2026-06-02 to 2026-06-11)
    // Batch 2 transfer is 2026-06-03 to 2026-06-12 -> overlaps with finisher 30
    await page.getByTestId('qr-input-count').fill('12');
    await page.getByTestId('qr-finisher-select').selectOption({ label: '30' });
    const finisherAvail = page.locator(`[data-testid^="qr-finisher-availability-"]`);
    await expect(finisherAvail).toContainText('Zajęty');
    await page.getByTestId(batch2Id).getByRole('button', { name: 'Przenieś do finishera' }).click();
    await expect(page.getByTestId(batch2Id)).toContainText('W starterze');
    await expect(page.getByText('Wybrany finisher jest już zarezerwowany.')).toBeVisible();
    await page.getByText('✕').click();

    // Delete Batch 1 -> finisher 30 becomes available
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await page.getByTestId(batch1Id).click();
    await page.getByTestId(batch1Id).getByTitle('Usuń serię').click();
    await expect(page.getByTestId(batch1Id)).toHaveCount(0);

    // Now Batch 2 can move to finisher 30
    await page.getByTestId(batch2Id).click();
    await page.getByTestId('qr-input-count').fill('12');
    await page.getByTestId('qr-finisher-select').selectOption({ label: '30' });
    await expect(finisherAvail).toContainText('Wolny');
    await page.getByTestId(batch2Id).getByRole('button', { name: 'Przenieś do finishera' }).click();
    await expect(page.getByTestId(batch2Id)).toContainText('W finisherze');

    // Check resource details calendar and rename
    await page.getByRole('button', { name: 'Zasoby' }).click();
    const finisherToggle = page.getByTestId('qr-resource-toggle-finisherColonies');
    if (await finisherToggle.getAttribute('aria-expanded') === 'false') {
        await finisherToggle.click();
    }
    const finisherCard = finisherSection.locator('[data-testid^="qr-resource-qr-"]').filter({ hasText: '30' });
    const finisherColonyId = await finisherCard.getAttribute('data-testid').then(id => id.replace('qr-resource-', ''));
    await finisherCard.getByTestId(`qr-resource-open-${finisherColonyId}`).click();
    await expect(page.getByText('Kalendarz zajętości')).toBeVisible();
    await expect(page.getByText(/Seria .+\/2/)).toBeVisible();

    // Rename finisher
    await page.getByTestId('qr-resource-edit').click();
    await page.getByTestId('qr-input-finisherColonies-name').fill('Finisher Główny');
    await page.getByTestId('qr-resource-save-finisherColonies').click();
    await expect(page.getByRole('heading', { name: /Finisher Główny/ })).toBeVisible();
  });

  test('queen rearing outcome analytics aggregates completed batches, filters by date and breeder, and opens batch details', async ({ page }) => {
    await page.evaluate(() => {
      const state = {
        userSettings: {
          frameTypes: ['Dadant'],
          ulikTypes: ['Mini Plus'],
          breedLines: ['car. Galicja'],
          darkMode: false,
          language: 'pl',
          hatchingToMatingDays: 14,
          maxUlikHistoryLimit: 20,
          enableTrutowiska: false,
          enablePasieczyskaTowarowe: false,
          enableQueenRearing: true,
          defaultGraftCount: 24,
          starterDurationDays: 1,
          isolationDay: 10,
          emergenceDay: 12
        },
        queenRearing: {
          breederQueens: [
            { id: 'q1', breed: 'Carnica', line: 'Galicja', markingColor: 'blue', markingCode: '11', hiveNumber: 1, active: true },
            { id: 'q2', breed: 'Buckfast', line: 'B21', markingColor: 'green', markingCode: '22', hiveNumber: 2, active: true }
          ],
          starterColonies: [
            { id: 's1', name: 'Starter 1', hiveNumber: 10, availability: 'PUSTY', completedSeries: 3, activeBatchId: null }
          ],
          finisherColonies: [
            { id: 'f1', name: 'Finisher 1', hiveNumber: 20, availability: 'PUSTY', completedSeries: 3, activeBatchId: null }
          ],
          rearingBatches: [
            {
              id: 'b-comp-1',
              number: '2026/01',
              status: 'ZAKONCZONA',
              breederQueenId: 'q1',
              starterColonyId: 's1',
              finisherColonyId: 'f1',
              graftCount: 24,
              acceptedCount: 20,
              emergedCount: 15,
              graftedAt: '2026-05-10',
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 10,
              emergenceDay: 12
            },
            {
              id: 'b-comp-2',
              number: '2026/02',
              status: 'ZAKONCZONA',
              breederQueenId: 'q2',
              starterColonyId: 's1',
              finisherColonyId: null,
              graftCount: 24,
              acceptedCount: 0,
              emergedCount: null,
              graftedAt: '2026-05-20',
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 10,
              emergenceDay: 12
            },
            {
              id: 'b-active-3',
              number: '2026/03',
              status: 'W_STARTERZE',
              breederQueenId: 'q1',
              starterColonyId: 's1',
              finisherColonyId: null,
              graftCount: 24,
              acceptedCount: 24,
              emergedCount: 24,
              graftedAt: '2026-05-15',
              timeZone: 'Europe/Warsaw',
              starterDurationDays: 1,
              isolationDay: 10,
              emergenceDay: 12
            }
          ]
        }
      };
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-analytics-user', email: 'analytics@beelog.test' }));

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await expect(page.getByTestId('queen-rearing-view')).toBeVisible();

    await page.getByTestId('qr-view-analytics').click();
    await expect(page.getByTestId('qr-analytics-batch-count')).toContainText('2');
    await expect(page.getByTestId('qr-analytics-total-grafted')).toContainText('48');
    await expect(page.getByTestId('qr-analytics-total-accepted')).toContainText('20');
    await expect(page.getByTestId('qr-analytics-total-emerged')).toContainText('15');
    // Acceptance: 20 / 48 = 41.7%
    await expect(page.getByTestId('qr-analytics-acceptance-rate')).toContainText('41.7%');
    await expect(page.getByTestId('qr-analytics-acceptance-ratio')).toContainText('20 / 48');
    // Emergence: b-comp-2 has emergedCount = null, so excluded from emergence denominator -> 15 / 20 = 75%
    await expect(page.getByTestId('qr-analytics-emergence-rate')).toContainText('75%');
    await expect(page.getByTestId('qr-analytics-emergence-ratio')).toContainText('15 / 20');

    // Filter to q2 only (zero accepted, null emerged -> emergence shows 'brak danych')
    await page.getByTestId('qr-analytics-breeder-filter').selectOption('q2');
    await expect(page.getByTestId('qr-analytics-batch-count')).toContainText('1');
    await expect(page.getByTestId('qr-analytics-acceptance-rate')).toContainText('0%');
    await expect(page.getByTestId('qr-analytics-acceptance-ratio')).toContainText('0 / 24');
    await expect(page.getByTestId('qr-analytics-emergence-rate')).toContainText('brak danych');

    // Date range filter excluding all batches shows explicit empty message
    await page.getByTestId('qr-analytics-start-date').fill('2026-06-01');
    await page.getByTestId('qr-analytics-end-date').fill('2026-06-30');
    await expect(page.getByTestId('qr-analytics-empty')).toContainText('Brak danych dla wybranego zakresu.');

    // Reset filters, then filter inclusive boundary for q1
    await page.getByTestId('qr-analytics-reset-btn').click();
    await page.getByTestId('qr-analytics-start-date').fill('2026-05-10');
    await page.getByTestId('qr-analytics-end-date').fill('2026-05-10');
    await page.getByTestId('qr-analytics-breeder-filter').selectOption('q1');
    await expect(page.getByTestId('qr-analytics-batch-count')).toContainText('1');
    await expect(page.getByTestId('qr-analytics-acceptance-rate')).toContainText('83.3%');

    // Click included batch to open details, then navigate back
    await page.getByTestId('qr-analytics-batch-b-comp-1').click();
    await expect(page.getByTestId('qr-batch-b-comp-1')).toBeVisible();
    await expect(page.getByTestId('qr-batch-b-comp-1')).toContainText('Wygryzione: 15');
    await page.getByRole('button', { name: '← Lista serii' }).click();
    await expect(page.getByTestId('qr-analytics-summary')).toBeVisible();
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
    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('21');
    await page.getByTestId('qr-resource-save-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('22');
    await page.getByTestId('qr-resource-save-starterColonies').click();

    await page.getByTestId('qr-resource-toggle-finisherColonies').click();
    await page.getByTestId('qr-resource-section-finisherColonies').getByTestId('qr-input-finisherColonies-hiveNumber').fill('31');
    await page.getByTestId('qr-resource-save-finisherColonies').click();

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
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
    await page.getByTestId('qr-resource-toggle-breederQueens').click();
    await page.getByTestId('qr-input-breedLine').selectOption('car. Galicja');
    await page.getByTestId('qr-resource-section-breederQueens').getByTestId('qr-input-breederQueens-hiveNumber').fill('5');
    await page.getByTestId('qr-resource-save-breederQueens').click();

    await page.getByTestId('qr-resource-toggle-starterColonies').click();
    await page.getByTestId('qr-resource-section-starterColonies').getByTestId('qr-input-starterColonies-hiveNumber').fill('6');
    await page.getByTestId('qr-resource-save-starterColonies').click();

    await page.getByTestId('qr-resource-toggle-breedingFrames').click();
    const frameSection = page.getByTestId('qr-resource-section-breedingFrames');
    await expect(frameSection.getByTestId('qr-input-breedingFrames-nfcTagId')).toHaveCount(0);
    await frameSection.getByTestId('qr-input-breedingFrames-number').fill('RF-10');
    await frameSection.getByTestId('qr-input-breedingFrames-larvaeCount').fill('30');
    await frameSection.getByTestId('qr-resource-save-breedingFrames').click();
    await expect(frameSection).toContainText(/RF-10 · 30 larw · NFC: qr-/);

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

  test('queen rearing daily availability subview filters by date range and lines, expands details, and returns to batch list', async ({ page }) => {
    const formatLocalDate = (offsetDays) => {
      const d = new Date();
      d.setDate(d.getDate() + offsetDays);
      const y = d.getFullYear();
      const m = String(d.getMonth() + 1).padStart(2, '0');
      const day = String(d.getDate()).padStart(2, '0');
      return `${y}-${m}-${day}`;
    };

    const graft1 = formatLocalDate(-7);
    const graft2 = formatLocalDate(-5);
    const emergence1 = formatLocalDate(5);
    const mated1 = formatLocalDate(15);
    const emergence2 = formatLocalDate(7);
    const farRangeEnd = formatLocalDate(200);

    await page.evaluate(({ graft1, graft2, emergence1, emergence2 }) => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      userSettings: { frameTypes: [], ulikTypes: [], breedLines: ['car. Galicja', 'cau. Woźnica'], hatchingToMatingDays: 10, darkMode: false, language: 'pl', enableQueenRearing: true },
      queenRearing: {
        breederQueens: [
          { id: 'q1', breed: 'car.', line: 'Galicja', markingColor: 'blue', markingCode: '17', hiveNumber: 101, active: true },
          { id: 'q2', breed: 'cau.', line: 'Woźnica', markingColor: 'white', markingCode: '05', hiveNumber: 102, active: true }
        ],
        starterColonies: [],
        finisherColonies: [],
        breedingFrames: [],
        rearingBatches: [
          { id: 'b1', number: '2026/01', status: 'W_STARTERZE', breederQueenId: 'q1', breedingFrameId: null, starterColonyId: null, finisherColonyId: null, graftCount: 20, acceptedCount: 16, emergedCount: null, incubatorBar: null, graftedAt: graft1, timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: null, isolationAt: null, emergenceAt: emergence1 },
          { id: 'b2', number: '2026/02', status: 'ZAPLANOWANA', breederQueenId: 'q2', breedingFrameId: null, starterColonyId: null, finisherColonyId: null, graftCount: 15, acceptedCount: null, emergedCount: null, incubatorBar: null, graftedAt: graft2, timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: null, isolationAt: null, emergenceAt: emergence2 },
          { id: 'b3', number: '2026/03', status: 'ZAKONCZONA', breederQueenId: 'q1', breedingFrameId: null, starterColonyId: null, finisherColonyId: null, graftCount: 30, acceptedCount: null, emergedCount: null, incubatorBar: null, graftedAt: graft1, timeZone: 'Europe/Warsaw', starterDurationDays: 1, isolationDay: 10, emergenceDay: 12, starterTransferAt: null, isolationAt: null, emergenceAt: emergence1 }
        ]
      }
    })), { graft1, graft2, emergence1, emergence2 });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'avail-user', email: 'avail@beelog.test' }));

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await expect(page.getByTestId('queen-rearing-view')).toBeVisible();

    await page.getByTestId('qr-view-availability').click();
    await expect(page.getByTestId('qr-availability-view')).toBeVisible();
    await expect(page.getByTestId('qr-availability-table')).toBeVisible();

    const rows = page.getByTestId('qr-availability-row');
    await expect(rows).toHaveCount(4);
    await expect(page.getByTestId('qr-availability-table')).toContainText(emergence1);
    await expect(page.getByTestId('qr-availability-table')).toContainText(mated1);
    await expect(page.getByTestId('qr-availability-table')).toContainText('car. Galicja');
    await expect(page.getByTestId('qr-availability-table')).toContainText('cau. Woźnica');

    // Expand first row details
    await rows.first().getByTestId('qr-availability-row-toggle').click();
    await expect(page.getByTestId('qr-availability-details')).toBeVisible();
    await expect(page.getByTestId('qr-availability-details')).toContainText('2026/01');
    await expect(page.getByTestId('qr-availability-details')).toContainText('Ul #101');

    // Filter by line
    await page.locator('[data-testid="qr-availability-line-chip"][data-line="car. Galicja"]').click();
    await expect(rows).toHaveCount(2);
    await expect(page.getByTestId('qr-availability-table')).not.toContainText('cau. Woźnica');

    // Clear line filter
    await page.getByTestId('qr-availability-clear-lines').click();
    await expect(rows).toHaveCount(4);

    // Change end date beyond 120 days -> clamped notice shown
    await page.getByTestId('qr-availability-end-date').fill(farRangeEnd);
    await expect(page.getByTestId('qr-availability-range-notice')).toBeVisible();

    // Return to batch list
    await page.getByTestId('qr-availability-back').click();
    await expect(page.getByTestId('qr-batches-filter-bar')).toBeVisible();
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
