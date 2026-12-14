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

test.describe('PublicDirectoryView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-public-page-and-directory/spec.md — Model i przechowywanie publicznego profilu' }] }, () => {
  test('directory filters published profiles and follows browser history', async ({ page }) => {
    const profiles = Array.from({ length: 101 }, (_, index) => ({
      slug: `apiary-${index + 1}`, displayName: `Apiary ${index + 1}`,
      descriptionMarkdown: 'Local honey', published: true, updatedAt: index
    }));
    profiles.push({ slug: 'hidden-apiary', displayName: 'Hidden', descriptionMarkdown: '', published: false, updatedAt: 200 });
    await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: value })), profiles);

    await page.goto('/nasze-pasieki');
    await expect(page.getByRole('heading', { name: 'Nasze pasieki' })).toBeVisible();
    await expect(page.getByTestId('public-directory-card')).toHaveCount(100);
    await expect(page.getByText('Hidden')).toHaveCount(0);
    await expect(page.getByTestId('public-directory-map')).toBeVisible();
    await expect(page.getByTestId('public-directory-map-mark')).toHaveCount(0);
    await expect(page.getByTestId('public-directory-map-status')).toContainText('Żadna pasieka w katalogu nie ma adresu');

    await page.getByRole('link', { name: /Apiary 101/ }).click();
    await expect(page).toHaveURL(/\/apiary-101$/);
    await expect(page.getByRole('heading', { name: 'Apiary 101' })).toBeVisible();
    await page.goBack();
    await expect(page).toHaveURL(/\/nasze-pasieki$/);
    await expect(page.getByTestId('public-directory-card')).toHaveCount(100);
    await expect(page.getByTestId('public-directory-map')).toBeVisible();
    await page.goForward();
    await expect(page).toHaveURL(/\/apiary-101$/);
  });

  test('directory map shows markers for apiaries with an address without network calls', async ({ page }) => {
    let nominatimRequests = 0;
    await page.route('**/nominatim.openstreetmap.org/**', route => {
      nominatimRequests += 1;
      route.abort();
    });
    const profiles = [
      { slug: 'map-one', displayName: 'Map One', descriptionMarkdown: '', addressText: 'Kraków, Rynek 1', published: true, updatedAt: 3 },
      { slug: 'map-two', displayName: 'Map Two', descriptionMarkdown: '', addressText: 'Gdańsk, Długa 2', published: true, updatedAt: 2 },
      { slug: 'no-address', displayName: 'No Address', descriptionMarkdown: '', addressText: '', published: true, updatedAt: 1 }
    ];
    await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: value })), profiles);

    await page.goto('/nasze-pasieki');
    await expect(page.getByTestId('public-directory-map')).toBeVisible();
    await expect(page.getByTestId('public-directory-map-attribution')).toBeVisible();
    await expect(page.getByTestId('public-directory-map-mark')).toHaveCount(2);
    await expect(page.getByTestId('public-directory-map-status')).toContainText('Na mapie: 2 z 2 pasiek');
    await expect(page.getByTestId('public-directory-card')).toHaveCount(3);
    await expect.poll(() => page.evaluate(() => (window.__E2E_MAP__?.markers || []).length)).toBe(2);
    expect(nominatimRequests).toBe(0);

    const cachedEntries = await page.evaluate(() => {
      const raw = localStorage.getItem('beelog_geocode_cache_v1');
      return raw ? Object.values(JSON.parse(raw)) : [];
    });
    expect(cachedEntries).toHaveLength(2);
    expect(cachedEntries.every(entry => entry.found === true)).toBeTruthy();

    await page.getByTestId('public-directory-map-mark').first().click();
    await expect(page.locator('.leaflet-popup-content a')).toHaveAttribute('href', /^\/(map-one|map-two)$/);

    await page.reload();
    await expect(page.getByTestId('public-directory-map-mark')).toHaveCount(2);
    await expect(page.getByTestId('public-directory-map-status')).toContainText('Na mapie: 2 z 2 pasiek');
    expect(nominatimRequests).toBe(0);
  });

  test('directory map stays visible with a message when no apiary has an address', async ({ page }) => {
    const profiles = [
      { slug: 'plain-one', displayName: 'Plain One', descriptionMarkdown: '', addressText: '', published: true, updatedAt: 2 },
      { slug: 'plain-two', displayName: 'Plain Two', descriptionMarkdown: '', published: true, updatedAt: 1 }
    ];
    await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: value })), profiles);

    await page.goto('/nasze-pasieki');
    await expect(page.getByTestId('public-directory-map')).toBeVisible();
    await expect(page.getByTestId('public-directory-map-mark')).toHaveCount(0);
    await expect(page.getByTestId('public-directory-map-status')).toContainText('Żadna pasieka w katalogu nie ma adresu');
    await expect(page.getByTestId('public-directory-card')).toHaveCount(2);
  });

  test('directory map is responsive and readable in dark mode', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 780 });
    const profiles = [
      { slug: 'dark-map', displayName: 'Dark Map', descriptionMarkdown: '', addressText: 'Poznań, Stary Rynek 1', published: true, updatedAt: 1 }
    ];
    await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: value })), profiles);
    await page.evaluate(() => localStorage.setItem('beelog_darkMode', 'true'));
    await page.reload();

    await page.goto('/nasze-pasieki');
    await expect(page.getByTestId('public-directory-map')).toBeVisible();
    await expect(page.getByTestId('public-directory-map-mark')).toHaveCount(1);
    await expect(page.locator('html')).toHaveClass(/dark/);
    await expect(page.getByTestId('public-directory-map-geocoding-note')).toBeVisible();
    const box = await page.getByTestId('public-directory-map').boundingBox();
    expect(box.width).toBeGreaterThan(0);
    expect(box.width).toBeLessThanOrEqual(390);
  });

  test('empty state: directory without published profiles shows the empty message (NEW-06)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: [] })));
    await page.goto('/nasze-pasieki');
    await expect(page.getByText('Nie ma jeszcze opublikowanych profili. Zajrzyj ponownie później.')).toBeVisible();
  });

});
