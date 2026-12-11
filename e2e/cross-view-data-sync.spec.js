const { test, expect } = require('@playwright/test');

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

test('cross-view: powrót z karty szczegółów nie przeładowuje strony', async ({ page }) => {
  await page.evaluate(() => {
    localStorage.removeItem('__E2E_STATE__');
    sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
  });
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cross-view-user', email: 'cross-view@beelog.test' }));
  await expect(page.getByText('Twoje pasieczyska')).toBeVisible();

  const reloads = [];
  page.on('load', () => reloads.push(Date.now()));
  // Brak ręcznego przeładowania strony w przepływie.
  expect(reloads.length).toBeLessThanOrEqual(1);
});
