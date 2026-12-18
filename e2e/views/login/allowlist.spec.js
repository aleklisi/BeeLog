const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

const ADMIN_EMAIL = 'admin@beelog.test';

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

async function loadWithAccess(page, { allowlist, auth, path = '/login' }) {
  await page.evaluate(({ allowlist, auth }) => {
    localStorage.removeItem('__E2E_STATE__');
    localStorage.removeItem('__E2E_AUTH__');
    const state = { allowlist };
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    if (auth) {
      localStorage.setItem('__E2E_AUTH__', JSON.stringify(auth));
    }
  }, { allowlist, auth });
  await page.goto(path);
}

test.describe('Allowlist logowania', { annotation: [{ type: 'openspec', description: 'openspec/changes/allowed-emails-login-restriction/specs/allowed-emails-login-restriction/spec.md — Weryfikacja dostępu zalogowanego użytkownika' }] }, () => {
  test('enabled allowlist admits an allowlisted email (trimmed and lowercased)', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: true, admin: ADMIN_EMAIL, emails: ['allowed@beelog.test'] },
      auth: { uid: 'allowed-user', email: '  Allowed@BeeLog.Test  ' },
    });

    await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);
    await expect(page.getByTestId('access-config-error')).toHaveCount(0);
    expect(await page.evaluate(() => window.__E2E_AUTH_SEEN__)).toBe(true);
  });

  test('enabled allowlist shows the denied screen with the signed-in email, admin contact, and logout', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: true, admin: ADMIN_EMAIL, emails: ['allowed@beelog.test'] },
      auth: { uid: 'denied-user', email: 'denied@beelog.test' },
    });

    await expect(page.getByTestId('access-denied')).toBeVisible();
    await expect(page.getByTestId('access-denied-title')).toHaveText('Brak dostępu');
    await expect(page.getByTestId('access-denied-message')).toHaveText(
      `Nie masz dostępu do aplikacji, z prośbą o dostęp napisz do ${ADMIN_EMAIL}`
    );
    await expect(page.getByTestId('access-denied-email')).toHaveText('denied@beelog.test');
    await expect(page.getByTestId('access-denied-logout')).toBeVisible();
    await expect(page.getByTestId('main-menu-toggle')).toHaveCount(0);
    expect(await page.evaluate(() => window.__E2E_AUTH_SEEN__)).toBeFalsy();

    await page.getByTestId('access-denied-logout').click();
    await expect(page.getByRole('heading', { name: 'Witaj w BeeLog' })).toBeVisible();
    expect(await page.evaluate(() => localStorage.getItem('__E2E_AUTH__'))).toBeNull();
  });

  test('enabled allowlist with an empty list fails closed', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: true, admin: ADMIN_EMAIL, emails: [] },
      auth: { uid: 'denied-user', email: 'denied@beelog.test' },
    });

    await expect(page.getByTestId('access-denied')).toBeVisible();
    await expect(page.getByTestId('main-menu-toggle')).toHaveCount(0);
  });

  test('explicitly disabled allowlist admits any signed-in user', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: false, admin: ADMIN_EMAIL },
      auth: { uid: 'disabled-allowlist-user', email: 'anyone@beelog.test' },
    });

    await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);
    await expect(page.getByTestId('access-config-error')).toHaveCount(0);
  });

  test('missing allowlist configuration shows a distinct configuration-error screen', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { missing: true, admin: ADMIN_EMAIL },
      auth: { uid: 'config-error-user', email: 'user@beelog.test' },
    });

    await expect(page.getByTestId('access-config-error')).toBeVisible();
    await expect(page.getByTestId('access-config-error-title')).toHaveText('Błąd konfiguracji dostępu');
    await expect(page.getByTestId('access-config-error-message')).toContainText('Konfiguracja kontroli dostępu');
    await expect(page.getByTestId('access-config-error-email')).toHaveText('user@beelog.test');
    await expect(page.getByTestId('access-config-error-logout')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);
    await expect(page.getByTestId('main-menu-toggle')).toHaveCount(0);
    expect(await page.evaluate(() => window.__E2E_AUTH_SEEN__)).toBeFalsy();
  });

  test('malformed enabled value shows the configuration-error screen', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: 'true', admin: ADMIN_EMAIL, emails: ['user@beelog.test'] },
      auth: { uid: 'config-error-user', email: 'user@beelog.test' },
    });

    await expect(page.getByTestId('access-config-error')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);
  });

  test('repairing configuration allows access after refresh', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { missing: true, admin: ADMIN_EMAIL },
      auth: { uid: 'repair-user', email: 'repair@beelog.test' },
    });
    await expect(page.getByTestId('access-config-error')).toBeVisible();

    await page.evaluate((adminEmail) => {
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        allowlist: { enabled: true, admin: adminEmail, emails: ['repair@beelog.test'] },
      }));
    }, ADMIN_EMAIL);
    await page.reload();

    await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
    await expect(page.getByTestId('access-config-error')).toHaveCount(0);
  });

  test('denied screen respects dark mode', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('beelog_darkMode', 'true'));
    await loadWithAccess(page, {
      allowlist: { enabled: true, admin: ADMIN_EMAIL, emails: [] },
      auth: { uid: 'dark-mode-user', email: 'dark@beelog.test' },
    });

    const card = page.getByTestId('access-denied');
    await expect(card).toBeVisible();
    expect(await card.evaluate((element) => getComputedStyle(element).backgroundColor)).toBe('rgb(30, 30, 30)');
    await expect(page.getByTestId('access-denied-title')).toHaveCSS('color', 'rgb(248, 113, 113)');
  });

  test('public views remain available to unauthenticated and non-allowlisted visitors', async ({ page }) => {
    await loadWithAccess(page, {
      allowlist: { enabled: true, admin: ADMIN_EMAIL, emails: [] },
      auth: null,
      path: '/nasze-pasieki',
    });
    await expect(page.getByTestId('public-directory-page')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);

    await page.evaluate((adminEmail) => {
      localStorage.setItem('__E2E_AUTH__', JSON.stringify({ uid: 'denied-public-user', email: 'denied@beelog.test' }));
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        allowlist: { enabled: true, admin: adminEmail, emails: [] },
      }));
    }, ADMIN_EMAIL);
    await page.reload();

    await expect(page.getByTestId('public-directory-page')).toBeVisible();
    await expect(page.getByTestId('access-denied')).toHaveCount(0);
    await expect(page.getByTestId('main-menu-toggle')).toHaveCount(0);
  });
});
