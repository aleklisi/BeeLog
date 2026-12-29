const { test, expect } = require('@playwright/test');
const { openApiariesList } = require('../helpers/navigation');

test.describe('OfflinePwaMode', { annotation: [{ type: 'openspec', description: 'openspec/changes/offline-pwa-mode/specs/offline-pwa-mode/spec.md' }] }, () => {
  test('shows offline banner when browser goes offline and clears it on reconnect', async ({ page, context }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
    });
    await page.goto('/');
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'offline-test-user', email: 'offline@beelog.test' });
    });
    await openApiariesList(page);
    await expect(page.getByTestId('offline-status-banner')).not.toBeVisible();

    await context.setOffline(true);
    await page.evaluate(() => window.dispatchEvent(new Event('offline')));
    await expect(page.getByTestId('offline-status-banner')).toBeVisible();
    await expect(page.getByTestId('offline-status-banner')).toContainText('Tryb offline');

    await context.setOffline(false);
    await page.evaluate(() => window.dispatchEvent(new Event('online')));
    await expect(page.getByTestId('offline-status-banner')).not.toBeVisible();
  });

  test('shows pending writes indicator and SW update banner without force-reloading', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
    });
    await page.goto('/');
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'offline-test-user-2', email: 'offline2@beelog.test' });
      window.app.ports.pendingWritesChanged.send(true);
      window.app.ports.swUpdateAvailable.send(null);
    });

    await expect(page.getByTestId('pending-writes-indicator')).toBeVisible();
    await expect(page.getByTestId('sw-update-banner')).toBeVisible();
    await expect(page.getByTestId('sw-update-refresh')).toBeVisible();

    await page.getByTestId('sw-update-dismiss').click();
    await expect(page.getByTestId('sw-update-banner')).not.toBeVisible();

    await page.evaluate(() => window.app.ports.pendingWritesChanged.send(false));
    await expect(page.getByTestId('pending-writes-indicator')).not.toBeVisible();
  });
});
