const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('QueenRearingView (kalendarz)', { annotation: [{ type: 'openspec', description: 'openspec/specs/queen-rearing/spec.md — Kalendarz terminów serii hodowlanych' }] }, () => {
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
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-calendar-user', email: 'calendar@beelog.test' }));
      await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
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

  test('queen-rearing starter and finisher calendar availability: conflict rejection, boundary date reuse, and calendar update on batch deletion', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'queen-calendar-conflict-user', email: 'calendar-conflict@beelog.test' }));

      await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-section-toggle-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await expect(page.getByTestId('queen-rearing-toggle')).toBeChecked();
      await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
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

});
