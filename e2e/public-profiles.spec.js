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

test('settings validate, publish, rename with confirmation, and delete only the public profile', async ({ page }) => {
  await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({ apiaries: [{ id: 'keep-apiary', name: 'Keep apiary', adminId: 'profile-owner' }] })));
  await page.reload();
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'profile-owner', email: 'owner@example.test' }));
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: /Ustawienia/ }).click();

  await expect(page.getByTestId('settings-section-toggle-public-profile')).toHaveAttribute('aria-expanded', 'true');
  await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();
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
