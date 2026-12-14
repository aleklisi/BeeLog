const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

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

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('SettingsView (usuwanie konta)', { annotation: [{ type: 'openspec', description: 'openspec/specs/account-deletion/spec.md — Account deletion is available in General Settings' }] }, () => {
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

});
