const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingView (lista serii)', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing/spec.md — Show batch schedule and next-action urgency' }] }, () => {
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

});
