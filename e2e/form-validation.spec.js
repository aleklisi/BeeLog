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

async function signInAndOpenDeletionDialog(page) {
  await page.evaluate(() => {
    localStorage.removeItem('__E2E_STATE__');
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [
        {
          id: 'validation-apiary',
          name: 'Pasieka walidacyjna',
          apiaryType: 'towarowe',
          adminId: 'validation-user',
          order: 0,
          hives: [],
          uliki: []
        }
      ],
      hives: {},
      notes: {},
      queenRearing: {
        breederQueens: [],
        starterColonies: [],
        finisherColonies: [],
        breedingFrames: [],
        rearingBatches: [],
        sequences: {}
      }
    }));
  });
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'validation-user', email: 'validation@beelog.test' }));
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
  await page.getByTestId('settings-section-toggle-ogolne').click();
  await page.getByTestId('delete-account').click();
  await expect(page.getByRole('heading', { name: 'Usuń konto' })).toBeVisible();
}

test('account deletion rejects empty and incorrect confirmation phrases without deleting data', async ({ page }) => {
  await signInAndOpenDeletionDialog(page);

  const confirmButton = page.getByTestId('confirm-delete-account');
  const phraseInput = page.getByTestId('delete-account-phrase');
  const error = page.getByText('Wpisana fraza jest nieprawidłowa.');

  await confirmButton.click();
  await expect(error).toBeVisible();

  await phraseInput.fill('Tak, usuwam konto');
  await confirmButton.click();
  await expect(error).toBeVisible();
  await expect(page.getByRole('heading', { name: 'Usuń konto' })).toBeVisible();

  const stateAfterInvalidAttempts = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
  expect(stateAfterInvalidAttempts.apiaries).toHaveLength(1);
  expect(stateAfterInvalidAttempts.apiaries[0].name).toBe('Pasieka walidacyjna');

  await page.getByRole('button', { name: 'Anuluj' }).click();
  await expect(page.getByRole('heading', { name: 'Usuń konto' })).toBeHidden();
  await expect(page.getByRole('heading', { name: /Ustawienia/ })).toBeVisible();
  await expect(page.getByTestId('main-menu-toggle')).toBeVisible();
});

test('account deletion starts with the exact confirmation phrase and confirms completion', async ({ page }) => {
  await signInAndOpenDeletionDialog(page);

  await page.getByTestId('delete-account-phrase').fill('Tak, usuwam konto!');
  await page.getByTestId('confirm-delete-account').click();

  await expect(page.getByText('Konto i dane zostały usunięte.')).toBeVisible();
  await expect(page.getByRole('heading', { name: 'Usuń konto' })).toBeHidden();
  await expect(page.getByRole('heading', { name: 'Witaj w BeeLog' })).toBeVisible();
  const stateAfterDeletion = await page.evaluate(() => localStorage.getItem('__E2E_STATE__'));
  expect(stateAfterDeletion).toBeNull();
});
