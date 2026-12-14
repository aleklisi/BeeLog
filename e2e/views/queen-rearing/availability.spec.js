const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenAvailabilityView', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-line-daily-availability/spec.md — Widok dostępności matek i domyślny zakres dat' }] }, () => {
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

});
