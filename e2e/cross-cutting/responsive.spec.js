const { test, expect } = require('@playwright/test');

const VIEWPORTS = [
  { name: 'mobile', width: 375, height: 812 },
  { name: 'desktop', width: 1280, height: 800 },
];

async function signInAndDismissConsent(page) {
  await page.goto('/');
  const consentButton = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consentButton.isVisible()) {
    await consentButton.click();
  }
  await page.evaluate(() => {
    if (window.app && window.app.ports && window.app.ports.authStateChanged) {
      window.app.ports.authStateChanged.send({
        uid: 'responsive-layout-uid',
        email: 'responsive.user.with.very.long.email@beelog.example.test',
      });
    }
  });
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.locator('text=Twoje Pasieczyska')).toBeVisible({ timeout: 5000 });
}

async function assertNoHorizontalOverflow(page, viewportWidth) {
  const metrics = await page.evaluate(() => ({
    scrollWidth: document.documentElement.scrollWidth,
    clientWidth: document.documentElement.clientWidth,
  }));
  expect(metrics.scrollWidth).toBeLessThanOrEqual(viewportWidth);
  expect(metrics.scrollWidth).toBeLessThanOrEqual(metrics.clientWidth);
}

for (const vp of VIEWPORTS) {
  test.describe(`Responsive layout (${vp.name} ${vp.width}x${vp.height})`, { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-responsive-layout/spec.md — Brak poziomego przepełnienia na ekranach mobilnych' }] }, () => {
    test.beforeEach(async ({ page }) => {
      await page.setViewportSize({ width: vp.width, height: vp.height });
      await signInAndDismissConsent(page);
    });

    test('primary views, navigation, and modals fit viewport without horizontal overflow', async ({ page }) => {
      // 1. Commercial Apiaries view
      await assertNoHorizontalOverflow(page, vp.width);

      const addApiaryBtn = page.getByRole('button', { name: '+ Dodaj Pasieczysko' });
      const addBox = await addApiaryBtn.boundingBox();
      expect(addBox).not.toBeNull();
      expect(addBox.height).toBeGreaterThanOrEqual(44);
      expect(addBox.x + addBox.width).toBeLessThanOrEqual(vp.width);

      // Modal fits within viewport
      await addApiaryBtn.click();
      const modal = page.locator('.ui-modal-panel');
      await expect(modal).toBeVisible();
      const modalBox = await modal.boundingBox();
      expect(modalBox).not.toBeNull();
      expect(modalBox.x).toBeGreaterThanOrEqual(0);
      expect(modalBox.x + modalBox.width).toBeLessThanOrEqual(vp.width);
      expect(modalBox.y).toBeGreaterThanOrEqual(0);
      expect(modalBox.y + modalBox.height).toBeLessThanOrEqual(vp.height);
      await page.getByRole('button', { name: 'Anuluj' }).click();

      // 2. Navigate to Settings, expand Queen Rearing section (contains wide timeline), and enable module
      const menuToggle = page.getByTestId('main-menu-toggle');
      await menuToggle.click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await expect(page.getByRole('heading', { name: /Ustawienia/ })).toBeVisible();
      await page.getByTestId('settings-section-toggle-queen-rearing').click();
      await expect(page.getByTestId('queen-rearing-schedule-timeline')).toBeVisible();
      await page.getByTestId('queen-rearing-toggle').check();
      await assertNoHorizontalOverflow(page, vp.width);

      // 3. Navigate to Queen Rearing
      await menuToggle.click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
      await expect(page.getByRole('heading', { name: 'Hodowla matek' })).toBeVisible();
      await assertNoHorizontalOverflow(page, vp.width);

      // 4. Navigate to Mating Apiaries
      await menuToggle.click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: /Trutowiska/ }).click();
      await expect(page.locator('h2')).toBeVisible();
      await assertNoHorizontalOverflow(page, vp.width);
    });
  });
}
