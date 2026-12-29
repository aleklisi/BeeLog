const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../helpers/session');
const { openApiariesList } = require('../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('MainNavigation', { annotation: [{ type: 'openspec', description: 'openspec/specs/main-navigation/spec.md — Open and operate the main menu' }] }, () => {
  test('disabling one apiary module hides its list and preserves both sets of data', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'preserve-view-user', email: 'preserve@beelog.test' }));
      await openApiariesList(page);

      for (const [name, type] of [['Preserved commercial', 'towarowe'], ['Preserved mating', 'trutowisko']]) {
        await page.getByText('+ Dodaj Pasieczysko').click();
        await page.locator('input[placeholder="Nazwa pasieczyska"]').fill(name);
        await page.locator('div[style*="position: fixed"] select').selectOption(type);
        await page.getByRole('button', { name: 'Zapisz' }).click();
        await expect(page.getByText(name)).toBeVisible();
      }

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-tab-mating-apiaries').click();
      await page.getByTestId('mating-apiaries-toggle').click({ noWaitAfter: true });
      await expect(page.getByRole('heading', { name: '⚙️ Ustawienia' })).toBeVisible();
      await page.getByTestId('main-menu-toggle').click();
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).not.toContainText('Trutowiska');
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('Pasieczyska towarowe');

      const savedApiaries = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries);
      expect(savedApiaries.map(apiary => apiary.name).sort()).toEqual(['Preserved commercial', 'Preserved mating']);

      const settingsBtn = page.getByRole('button', { name: '⚙️ Ustawienia' });
      if (!(await settingsBtn.isVisible())) {
        await page.getByTestId('main-menu-toggle').click();
      }
      await settingsBtn.click();
      await page.getByTestId('settings-tab-mating-apiaries').click();
      const matingToggle = page.getByTestId('mating-apiaries-toggle');
      await expect(matingToggle).toBeVisible();
      await matingToggle.evaluate(element => element.click());
      await expect(matingToggle).toBeChecked();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '🐝 Trutowiska', exact: true }).click();
      await expect(page.getByText('Preserved mating')).toBeVisible();
    });

  test('feature toggles persist independently and disabling the current view falls back', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'settings-test-user', email: 'settings@beelog.test' }));

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await expect(page.getByRole('heading', { name: 'Trutowiska' })).toBeVisible();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();

      await page.getByTestId('settings-tab-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await page.getByTestId('settings-tab-mating-apiaries').click();
      await page.getByTestId('mating-apiaries-toggle').click();
      await expect(page.getByRole('heading', { name: 'Pasieczyska towarowe' })).toBeVisible();

      await page.reload();
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'settings-test-user', email: 'settings@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-tab-queen-rearing').click();
      await expect(page.getByTestId('queen-rearing-toggle')).toBeChecked();
      await page.getByTestId('settings-tab-mating-apiaries').click();
      await expect(page.getByTestId('mating-apiaries-toggle')).not.toBeChecked();
      await page.getByTestId('settings-tab-commercial-apiaries').click();
      await expect(page.getByTestId('commercial-apiaries-toggle')).toBeChecked();

      await page.getByTestId('main-menu-toggle').click();
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).not.toContainText('Trutowiska');
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('Hodowla matek');
      await page.getByRole('button', { name: '🚪 Wyloguj się' }).click();
      await expect(page.getByTestId('google-signin-button')).toBeVisible();
    });

  test('main navigation is keyboard accessible and keeps Settings and Logout available', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'menu-test-user', email: 'menu@beelog.test' }));

      const menuButton = page.getByTestId('main-menu-toggle');
      await menuButton.focus();
      await page.keyboard.press('Enter');
      await expect(menuButton).toHaveAttribute('aria-expanded', 'true');
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('📋 Zadania do zrobienia');
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('⚙️ Ustawienia');
      await expect(page.getByRole('navigation', { name: 'Nawigacja główna' })).toContainText('Wyloguj się');
      const menuItems = page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button');
      const itemBoxes = await menuItems.evaluateAll(items => items.map(item => item.getBoundingClientRect().y));
      expect(itemBoxes.length).toBeGreaterThanOrEqual(4);
      expect(itemBoxes.every((y, index) => index === 0 || y > itemBoxes[index - 1])).toBe(true);

      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-tab-queen-rearing').click();
      await page.getByTestId('queen-rearing-toggle').check();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '👑 Hodowla matek' }).click();
      await expect(page.getByRole('heading', { name: 'Hodowla matek' })).toBeVisible();
    });

  test('menu labels follow the selected language', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'menu-language-user', email: 'language@beelog.test' }));

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-tab-general').click();
      await page.getByTestId('language-select').selectOption('en');
      await page.getByTestId('main-menu-toggle').click();

      await expect(page.getByRole('navigation', { name: 'Main navigation' })).toContainText('Commercial Apiaries');
      await expect(page.getByRole('navigation', { name: 'Main navigation' })).toContainText('⚙️ Settings');
      await expect(page.getByRole('navigation', { name: 'Main navigation' })).toContainText('Log out');
      await expect(page.getByRole('navigation', { name: 'Main navigation' })).not.toContainText('Twoje Pasieczyska');
    });

  test('every route renders exactly one <main> landmark', async ({ page }) => {
      for (const route of ['/', '/nasze-pasieki']) {
        await page.goto(route);
        await expect(page.locator('main')).toHaveCount(1);
      }

      await page.goto('/panel');
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'main-landmark-user', email: 'landmark@beelog.test' }));
      await expect(page.locator('main')).toHaveCount(1);

      for (const route of ['/panel/hodowla', '/todo', '/ustawienia', '/wydajnosc']) {
        await page.goto(route);
        await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'main-landmark-user', email: 'landmark@beelog.test' }));
        await expect(page.locator('main')).toHaveCount(1);
      }
    });

});
