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

test.describe('PublicProfileView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-public-page-and-directory/spec.md — Model i przechowywanie publicznego profilu' }] }, () => {
  test('direct profile route renders safe Markdown and hides unpublished profiles', async ({ page }) => {
    const profile = {
      slug: 'public-apiary', displayName: 'Pasieka Testowa',
      descriptionMarkdown: '# Witaj\n\n**Pszczoły** [strona](https://example.com) <img src=x onerror=alert(1)>',
      addressText: 'Kraków', phone: '+48123456789', published: true,
      updatedAt: 2
    };
    await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: [value] })), profile);

    await page.goto('/public-apiary');
    await expect(page.getByRole('heading', { name: 'Pasieka Testowa' })).toBeVisible();
    await expect(page.locator('.public-profile-markdown')).toContainText('Pszczoły');
    await expect(page.locator('.public-profile-markdown strong')).toHaveText('Pszczoły');
    await expect(page.locator('.public-profile-markdown img, .public-profile-markdown script')).toHaveCount(0);
    await expect(page.locator('.public-profile-markdown a')).toHaveAttribute('rel', 'noopener noreferrer');
    await expect(page.locator('a[href^="tel:"]')).toHaveAttribute('href', 'tel:+48123456789');

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      state.publicProfiles[0].published = false;
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });
    await page.reload();
    await expect(page.getByTestId('public-profile-not-found')).toBeVisible();
  });

});
