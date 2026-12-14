const { test, expect } = require('@playwright/test');

test.describe('Branding', { annotation: [{ type: 'openspec', description: 'openspec/specs/app-branding/spec.md — Ikona strony z emoji pszczoły' }] }, () => {
  test('strona deklaruje ikonę pszczoły w karcie przeglądarki', async ({ page }) => {
    await page.goto('/');

    const icon = page.locator('link[rel~="icon"]');
    await expect(icon).toHaveCount(1);
    await expect(icon).toHaveAttribute('type', 'image/svg+xml');

    const href = await icon.getAttribute('href');
    expect(href).toBeTruthy();
    expect(href.startsWith('data:image/svg+xml')).toBe(true);
    expect(decodeURIComponent(href)).toContain('🐝');
  });

});
