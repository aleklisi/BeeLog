const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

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

  test('varroa threshold changes in settings update chart threshold lines', async ({ page }) => {
    // Setup: commercial apiary with hive and varroa monitoring enabled
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{
        id: 'ap-threshold-test',
        name: 'Pasieka Progowa',
        apiaryType: 'towarowe',
        adminId: 'threshold-test-user',
        order: 0,
        hives: [],
        varroaMonitoringMethod: 'osyp',
        pollenTrappingEnabled: false
      }],
      hives: {
        'ap-threshold-test': [{
          id: 'hive-threshold',
          apiaryId: 'ap-threshold-test',
          name: 'Ul Progowy',
          hiveType: 'korpusowy',
          frameType: 'Wielkopolska',
          varroaMonitoringEnabled: true,
          order: 0
        }]
      },
      uliki: {},
      notes: {
        'hive-threshold': [{
          id: 'note-1',
          text: 'Pomiar warrozy\n[BeeLog warroza v1]\n[METODA] osyp\n[DATA] 2026-06-15\n[WYNIK] 5',
          authorId: 'threshold-test-user',
          authorEmail: 'threshold@beelog.test',
          timestamp: '2026-06-15T10:00:00Z',
          timestampEpoch: 1781604000000,
          timestampDate: '2026-06-15',
          tags: ['varroa'],
          varroaMeasurement: true
        }]
      },
      userSettings: {
        frameTypes: ['Wielkopolska'],
        ulikTypes: ['Mini plus'],
        breedLines: [],
        darkMode: false,
        language: 'pl',
        hatchingToMatingDays: 12,
        maxUlikHistoryLimit: 40,
        enableTrutowiska: true,
        enablePasieczyskaTowarowe: true,
        enableQueenRearing: false,
        enableVarroaMonitoring: true,
        varroaThresholds: {
          version: 1,
          osyp: { safe: [0.5, 0.5, 0.5, 2.5, 2, 2, 0.5, 0.5, 0.5], alarm: [1, 1, 1, 3, 3, 3, 1, 1, 1] },
          na100pszczol: { safe: [1, 1, 1, 2, 2, 2, 1, 1, 1], alarm: [1, 1, 1, 3, 3, 3, 2, 2, 2] }
        }
      }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'threshold-test-user', email: 'threshold@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Progowa').click();
    await page.getByTestId('commercial-hive-view-varroa').click();
    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    // Wait for chart to finish loading (loading message to disappear)
    await expect(page.getByText('Ładowanie pomiarów warrozy…')).toBeHidden({ timeout: 10000 });
    await expect(page.getByTestId('varroa-threshold-alarm-line')).toBeVisible();
    const alarmLineBefore = await page.getByTestId('varroa-threshold-alarm-line').getAttribute('d');

    // Change thresholds in settings to make the measurement exceed alarm level
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-warroza').click();
    await page.getByTestId('varroa-thresholds-toggle-osyp').click();
    // Change June thresholds (keeping safe <= alarm) so the measurement exceeds the alarm level
    const juneSafe = page.getByTestId('varroa-threshold-input-osyp-safe-6');
    const juneAlarm = page.getByTestId('varroa-threshold-input-osyp-alarm-6');
    await juneSafe.fill('1.5');
    await juneAlarm.fill('2');
    await page.getByTestId('varroa-thresholds-save').click();
    // Wait for the save notice to appear
    await expect(page.getByTestId('varroa-thresholds-saved')).toBeVisible({ timeout: 5000 });

    // Return to the apiary chart and verify the threshold lines reflect the saved values
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
    await page.getByText('Pasieka Progowa').click();
    await page.getByTestId('commercial-hive-view-varroa').click();
    await expect(page.getByTestId('varroa-chart-view')).toBeVisible();
    await expect(page.getByTestId('varroa-threshold-alarm-line')).toBeVisible();
    const alarmLineAfter = await page.getByTestId('varroa-threshold-alarm-line').getAttribute('d');
    expect(alarmLineAfter).not.toBe(alarmLineBefore);
  });
});
