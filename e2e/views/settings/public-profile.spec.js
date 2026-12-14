const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('SettingsView (profil publiczny)', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-public-page-and-directory/spec.md — Model i przechowywanie publicznego profilu' }] }, () => {
  test('settings validate, publish, rename with confirmation, and delete only the public profile', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({ apiaries: [{ id: 'keep-apiary', name: 'Keep apiary', adminId: 'profile-owner' }] })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'profile-owner', email: 'owner@example.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: /Ustawienia/ }).click();

    await expect(page.getByTestId('settings-section-toggle-public-profile')).toHaveAttribute('aria-expanded', 'false');
    await expect(page.getByTestId('settings-section-public-profile')).toHaveCount(0);

    await page.getByTestId('settings-section-toggle-public-profile').click();
    await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();
    await expect(page.getByTestId('settings-section-toggle-public-profile')).toHaveAttribute('aria-expanded', 'true');
    await expect(page.getByTestId('public-profile-slug-help')).toContainText('pasieka-lisiecka');
    await expect(page.getByTestId('public-profile-latitude')).toHaveCount(0);
    await expect(page.getByTestId('public-profile-longitude')).toHaveCount(0);

    await page.getByTestId('settings-section-toggle-public-profile').click();
    await expect(page.getByTestId('settings-section-public-profile')).toHaveCount(0);
    await expect(page.getByTestId('settings-section-toggle-public-profile')).toHaveAttribute('aria-expanded', 'false');
    await page.getByTestId('settings-section-toggle-public-profile').click();
    await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();

    await page.getByTestId('public-profile-slug').fill('bad--slug');
    await page.getByTestId('public-profile-name').fill('Apiary Owner');
    await page.getByTestId('save-public-profile').click();
    await expect(page.getByRole('alert').filter({ hasText: 'nieprawidłowy' })).toBeVisible();

    await page.getByTestId('public-profile-slug').fill('owner-apiary');
    await page.getByTestId('public-profile-description').fill('## Local honey\n\n**Carefully made**');
    await page.getByTestId('public-profile-address').fill('Gdańsk');
    await page.getByTestId('public-profile-phone').fill('+48500100200');
    await page.getByTestId('public-profile-published').check();
    await page.getByTestId('save-public-profile').click();
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).publicProfiles?.length)).toBe(1);

    await page.getByTestId('public-profile-slug').fill('renamed-apiary');
    await page.getByTestId('save-public-profile').click();
    await expect(page.getByRole('alertdialog')).toContainText('Stary link');
    await page.getByRole('button', { name: 'Potwierdź zmianę adresu' }).click();
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).publicProfiles?.[0]?.slug)).toBe('renamed-apiary');

    await page.getByTestId('delete-public-profile').click();
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).publicProfiles?.length)).toBe(0);
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries?.[0]?.id)).toBe('keep-apiary');
  });

});
