const { test, expect } = require('@playwright/test');

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://*.tile.openstreetmap.org/**', route => route.abort());
  await page.goto('/');
  const consent = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consent.isVisible()) await consent.click();
});

test('direct profile route renders safe Markdown and hides unpublished profiles', async ({ page }) => {
  const profile = {
    slug: 'public-apiary', displayName: 'Pasieka Testowa',
    descriptionMarkdown: '# Witaj\n\n**Pszczoły** [strona](https://example.com) <img src=x onerror=alert(1)>',
    addressText: 'Kraków', phone: '+48123456789', published: true,
    location: { lat: 50.06, lng: 19.94 }, updatedAt: 2
  };
  await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: [value] })), profile);

  const leafletRequests = [];
  page.on('request', request => { if (request.url().includes('leaflet')) leafletRequests.push(request.url()); });
  await page.goto('/public-apiary');
  await expect(page.getByRole('heading', { name: 'Pasieka Testowa' })).toBeVisible();
  await expect(page.locator('.public-profile-markdown')).toContainText('Pszczoły');
  await expect(page.locator('.public-profile-markdown strong')).toHaveText('Pszczoły');
  await expect(page.locator('.public-profile-markdown img, .public-profile-markdown script')).toHaveCount(0);
  await expect(page.locator('.public-profile-markdown a')).toHaveAttribute('rel', 'noopener noreferrer');
  await expect(page.locator('a[href^="tel:"]')).toHaveAttribute('href', 'tel:+48123456789');
  expect(leafletRequests).toEqual([]);

  await page.evaluate(() => {
    const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
    state.publicProfiles[0].published = false;
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
  });
  await page.reload();
  await expect(page.getByTestId('public-profile-not-found')).toBeVisible();
});

test('directory filters published profiles, shows map markers, and follows browser history', async ({ page }) => {
  const profiles = Array.from({ length: 101 }, (_, index) => ({
    slug: `apiary-${index + 1}`, displayName: `Apiary ${index + 1}`,
    descriptionMarkdown: 'Local honey', published: true, updatedAt: index,
    ...(index === 100 ? { location: { lat: 52.1, lng: 21.0 } } : {})
  }));
  profiles.push({ slug: 'hidden-apiary', displayName: 'Hidden', descriptionMarkdown: '', published: false, updatedAt: 200 });
  await page.evaluate(value => localStorage.setItem('__E2E_STATE__', JSON.stringify({ publicProfiles: value })), profiles);

  await page.goto('/nasze-pasieki');
  await expect(page.getByRole('heading', { name: 'Nasze pasieki' })).toBeVisible();
  await expect(page.getByTestId('public-directory-card')).toHaveCount(100);
  await expect(page.getByText('Hidden')).toHaveCount(0);
  await expect(page.locator('.leaflet-marker-icon')).toHaveCount(1);
  await expect(page.getByText(/maksymalnie 100 profili/)).toBeVisible();

  await page.getByRole('link', { name: /Apiary 101/ }).click();
  await expect(page).toHaveURL(/\/apiary-101$/);
  await expect(page.getByRole('heading', { name: 'Apiary 101' })).toBeVisible();
  await page.goBack();
  await expect(page).toHaveURL(/\/nasze-pasieki$/);
  await expect(page.getByTestId('public-directory-card')).toHaveCount(100);
  await page.goForward();
  await expect(page).toHaveURL(/\/apiary-101$/);
});

test('settings validate, publish, rename with confirmation, and delete only the public profile', async ({ page }) => {
  await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({ apiaries: [{ id: 'keep-apiary', name: 'Keep apiary', adminId: 'profile-owner' }] })));
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'profile-owner', email: 'owner@example.test' }));
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: /Ustawienia/ }).click();

  await page.getByTestId('public-profile-slug').fill('bad--slug');
  await page.getByTestId('public-profile-name').fill('Apiary Owner');
  await page.getByTestId('save-public-profile').click();
  await expect(page.getByRole('alert').filter({ hasText: 'nieprawidłowy' })).toBeVisible();

  await page.getByTestId('public-profile-slug').fill('owner-apiary');
  await page.getByTestId('public-profile-description').fill('## Local honey\n\n**Carefully made**');
  await page.getByTestId('public-profile-address').fill('Gdańsk');
  await page.getByTestId('public-profile-phone').fill('+48500100200');
  await page.getByTestId('public-profile-latitude').fill('54.35');
  await page.getByTestId('public-profile-longitude').fill('18.65');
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
