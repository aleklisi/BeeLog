const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('LoginView', { annotation: [{ type: 'openspec', description: 'openspec/specs/settings-and-user/spec.md — Sectioned Settings and Feature Toggles' }] }, () => {
  test('1. Test logowania - widok początkowy', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      // Page already at '/' from beforeEach, no reload needed
      // Landing page should show tabs and login button
      await expect(page.locator('text=BeeLog 🐝')).toBeVisible();
      await expect(page.getByRole('link', { name: 'O projekcie' })).toBeVisible();
      await expect(page.getByRole('link', { name: 'Nasze pasieki' })).toBeVisible();
      await expect(page.getByTestId('public-login-button')).toBeVisible();
      // Navigate to login page
      await page.getByTestId('public-login-button').click();
      await page.waitForURL('**/login');
      // Wait for login view container to exist in DOM
      await page.locator('#google-signin-button').waitFor({ state: 'attached' });
      // Set up Google mock and manually trigger rendering (MutationObserver may not fire after HMR reload)
      await page.evaluate(() => {
        window.google = window.google || {};
        window.google.accounts = window.google.accounts || {};
        window.google.accounts.id = window.google.accounts.id || {};
        window.google.accounts.id.initialize = () => {};
        window.google.accounts.id.renderButton = (container, config) => {
          const button = document.createElement("button");
          button.type = "button";
          button.dataset.testid = "google-signin-button";
          button.textContent = config.locale === "en" ? "Sign in with Google" : "Zaloguj przez Google";
          container.replaceChildren(button);
        };
        const container = document.getElementById('google-signin-button');
        if (container && window.google?.accounts?.id) {
          window.google.accounts.id.initialize({});
          window.google.accounts.id.renderButton(container, { locale: 'pl' });
        }
      });
      // Wait for login view container and Google button to appear
      await expect(page.locator('#google-signin-button')).toBeVisible({ timeout: 10000 });
      await expect(page.getByTestId('google-signin-button')).toBeVisible({ timeout: 10000 });
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'login-view-test-user', email: 'login@beelog.test' }));
      await expect(page.locator('#google-signin-button')).toHaveCount(0);
    });

  test('logout returns to the landing view and hides protected views (NEW-03)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'logout-user', email: 'logout@beelog.test' }));
    await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: /Wyloguj/ }).click();
    await expect(page.getByRole('heading', { name: 'Witaj w BeeLog' })).toBeVisible();
    await expect(page.getByTestId('main-menu-toggle')).toHaveCount(0);
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'logout-user', email: 'logout@beelog.test' }));
    await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
  });

});
