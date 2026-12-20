const { test, expect } = require('@playwright/test');

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', 'pl');
  });
  await page.goto('/');
  const consent = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consent.isVisible()) await consent.click();
});

test.describe('PublicLandingView', { annotation: [{ type: 'openspec', description: 'openspec/specs/public-landing-page/spec.md — Public landing page shows project information' }] }, () => {
  test('landing page shows project sections and the login entry (NEW-04)', async ({ page }) => {
    await expect(page.getByTestId('public-login-button')).toBeVisible();
    await expect(page.getByRole('heading', { name: 'O projekcie' })).toBeVisible();
    await expect(page.getByRole('heading', { name: 'Dostępne funkcje' })).toBeVisible();
  });

  test('unknown public slug shows not-found instead of a blank page (NEW-04)', async ({ page }) => {
    await page.goto('/nieznany-slug-new04');
    await expect(page.getByText('Nie znaleziono profilu')).toBeVisible();
  });

  test('unknown hash route falls back to the landing page (NEW-04)', async ({ page }) => {
    await page.goto('/#/zupelnie-nieznana');
    await expect(page.getByTestId('public-login-button')).toBeVisible();
  });
});
