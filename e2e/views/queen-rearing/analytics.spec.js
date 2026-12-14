const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingView (zestawienia)', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing/spec.md — Configure queen-rearing defaults' }] }, () => {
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

});
