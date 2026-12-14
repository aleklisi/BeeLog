const { test, expect } = require('@playwright/test');

// Po zalogowaniu domyślnym widokiem jest To-Do. Przycisk wstecz na tym
// widoku (pusta historia) prowadzi do połączonej listy pasieczysk.
async function openApiariesList(page) {
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByText('Twoje Pasieczyska')).toBeVisible();
}

test.describe('Firebase Usage Analytics (consent-gated, PII-free)', { annotation: [{ type: 'openspec', description: 'openspec/specs/firebase-usage-analytics/spec.md — Measure user geographic origin and language via Firebase Analytics' }] }, () => {
  test('suppresses all section, feature, and user-property telemetry when analytics consent is false', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
    });
    await page.goto('/');
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'no-consent-uid', email: 'noconsent@beelog.test' });
    });

    await openApiariesList(page);
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Bez Zgody');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await expect(page.getByText('Pasieka Bez Zgody')).toBeVisible();

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await expect(page.getByRole('heading', { name: /Ustawienia/ })).toBeVisible();

    const events = await page.evaluate(() => window.__beelogAnalyticsEvents);
    const userProps = await page.evaluate(() => window.__beelogAnalyticsUserProperties());
    expect(events).toEqual([]);
    expect(userProps).toBeNull();
  });

  test('tracks app_language, module properties, section views without duplicates, and PII-free feature_used events when consent is true', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: true, decidedAt: new Date().toISOString() }));
    });
    await page.goto('/');
    await page.evaluate(() => {
      const state = {
        userSettings: {
          frameTypes: ['Dadant'],
          ulikTypes: ['Mini Plus'],
          breedLines: ['car. Galicja'],
          darkMode: false,
          language: 'pl',
          hatchingToMatingDays: 14,
          maxUlikHistoryLimit: 20,
          enableTrutowiska: true,
          enablePasieczyskaTowarowe: true,
          enableQueenRearing: true,
          defaultGraftCount: 24,
          starterDurationDays: 1,
          isolationDay: 10,
          emergenceDay: 12
        },
        apiaries: [],
        hives: {},
        notes: {},
        queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], rearingBatches: [], sequences: {} }
      };
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });
    await page.reload();
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsState?.collectionEnabled)).toBe(true);

    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'secret-uid-123', email: 'jan.kowalski@beelog.test' });
    });

    await openApiariesList(page);
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsUserProperties())).toEqual({
      app_language: 'pl',
      uses_queen_rearing: 'true',
      uses_mating_hives: 'true',
      uses_commercial_hives: 'true'
    });

    // Commercial Hives Management: create apiary & hive, log inspection
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: 'Pasieczyska Towarowe' }).click();
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsEvents.some(e => e.eventName === 'app_section_view' && e.params.section === 'commercial_hives'))).toBe(true);

    const sectionCountBeforeInput = await page.evaluate(() => window.__beelogAnalyticsEvents.filter(e => e.eventName === 'app_section_view').length);
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Jana #12');
    // Unrelated input typing must NOT emit duplicate app_section_view
    const sectionCountDuringInput = await page.evaluate(() => window.__beelogAnalyticsEvents.filter(e => e.eventName === 'app_section_view').length);
    expect(sectionCountDuringInput).toBe(sectionCountBeforeInput);

    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByText('Pasieka Jana #12').click();
    await page.getByRole('button', { name: '+ Dodaj Nowy Ul' }).click();
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul Jana #1');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByText('Ul Jana #1').click();
    await page.fill('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]', 'Matka czerwi prawidłowo');
    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();

    // Mating Hives Management: navigate to Trutowiska & create mating apiary
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '🐝 Trutowiska' }).click();
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Północ');
    await page.getByRole('button', { name: 'Zapisz' }).click();

    // Queen Rearing: navigate & create planned batch + view analytics + view export
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: '👑 Hodowla matek' }).click();
    await page.getByRole('button', { name: 'Utwórz zaplanowaną serię' }).click();
    await page.getByTestId('qr-view-analytics').click();
    await page.getByTestId('qr-view-export').click();

    // Settings: switch language to EN -> app_language updates, then revoke consent -> stops logging
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-ogolne').click();
    await page.getByTestId('language-select').selectOption('en');
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsUserProperties()?.app_language)).toBe('en');

    const events = await page.evaluate(() => window.__beelogAnalyticsEvents);
    expect(events).toContainEqual({ eventName: 'app_section_view', params: { section: 'commercial_hives', screen_name: 'commercial_apiaries' } });
    expect(events).toContainEqual({ eventName: 'app_section_view', params: { section: 'mating_hives', screen_name: 'mating_apiaries' } });
    expect(events).toContainEqual({ eventName: 'app_section_view', params: { section: 'queen_rearing', screen_name: 'queen_rearing' } });
    expect(events).toContainEqual({ eventName: 'app_section_view', params: { section: 'settings', screen_name: 'settings' } });

    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'commercial_hives', action: 'create_apiary' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'commercial_hives', action: 'create_commercial_hive' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'commercial_hives', action: 'log_inspection' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'mating_hives', action: 'create_apiary' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'queen_rearing', action: 'create_batch' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'queen_rearing', action: 'view_analytics' } });
    expect(events).toContainEqual({ eventName: 'feature_used', params: { section: 'queen_rearing', action: 'view_export' } });

    // Strict PII check across all serialized events and user properties
    const serialized = JSON.stringify({ events, userProps: await page.evaluate(() => window.__beelogAnalyticsUserProperties()) });
    expect(serialized).not.toContain('Pasieka Jana #12');
    expect(serialized).not.toContain('Ul Jana #1');
    expect(serialized).not.toContain('Matka czerwi');
    expect(serialized).not.toContain('Trutowisko Północ');
    expect(serialized).not.toContain('secret-uid-123');
    expect(serialized).not.toContain('jan.kowalski@beelog.test');

    // Revoke consent in Settings -> no more events emitted
    await page.getByTestId('settings-section-toggle-prywatnosc').click();
    await page.getByTestId('analytics-toggle').click();
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsState?.collectionEnabled)).toBe(false);
    const countAfterRevoke = await page.evaluate(() => window.__beelogAnalyticsEvents.length);
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Main navigation' }).getByRole('button', { name: 'Queen Rearing' }).click();
    const countAfterNav = await page.evaluate(() => window.__beelogAnalyticsEvents.length);
    expect(countAfterNav).toBe(countAfterRevoke);
  });
});
