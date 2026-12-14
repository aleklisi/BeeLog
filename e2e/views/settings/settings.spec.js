const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('SettingsView', { annotation: [{ type: 'openspec', description: 'openspec/specs/settings-and-user/spec.md — Sectioned Settings and Feature Toggles' }] }, () => {
  test('settings actions keep semantic colors and keyboard focus in both themes', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'settings-colors-user', email: 'colors@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();

      const backButton = page.getByRole('button', { name: '← Powrót' });
      await expect(backButton).toHaveClass(/ui-btn-secondary/);
      const generalToggle = page.getByTestId('settings-section-toggle-ogolne');
      await expect(generalToggle).toHaveClass(/settings-secondary-action/);
      // Section toggle must have a lime (light-green) surface in light mode
      const lightBg = await generalToggle.evaluate(el => getComputedStyle(el).backgroundColor);
      expect(lightBg).not.toBe('rgba(0, 0, 0, 0)');
      expect(lightBg).not.toBe('transparent');
      // The public-profile form precedes the collapsible sections in tab order (expand it first; collapsed by default).
      await page.getByTestId('settings-section-toggle-public-profile').click();
      await expect(page.getByTestId('settings-section-public-profile')).toBeVisible();
      await page.getByRole('button', { name: 'Kopiuj link publiczny' }).focus();
      await page.keyboard.press('Tab');
      await expect(generalToggle).toBeFocused();
      expect(await generalToggle.evaluate(element => getComputedStyle(element).outlineStyle)).toBe('solid');

      await generalToggle.click();
      const themeButton = page.getByRole('button', { name: '✨ Zmień na tryb ciemny' });
      await expect(themeButton).toHaveClass(/settings-preference-action/);
      await page.getByTestId('settings-section-toggle-pasieczyska').click();
      const addButton = page.getByRole('button', { name: 'Dodaj' }).first();
      await expect(addButton).toHaveClass(/settings-primary-action/);

      for (const darkMode of [false, true]) {
        if (darkMode) {
          await themeButton.click();
          await expect(page.getByRole('button', { name: '☀️ Zmień na tryb jasny' })).toBeVisible();
          await expect(page.locator('html')).toHaveClass(/dark/);
        }
        expect(await addButton.evaluate(element => getComputedStyle(element).color)).toBe('rgb(255, 255, 255)');
        // Section toggle must have a non-transparent lime surface in both themes
        const sectionToggleBg = await generalToggle.evaluate(el => getComputedStyle(el).backgroundColor);
        expect(sectionToggleBg).not.toBe('rgba(0, 0, 0, 0)');
        expect(sectionToggleBg).not.toBe('transparent');
        const frameTypeInput = page.getByPlaceholder('Nowy rodzaj ramki (np. Dadant)');
        await frameTypeInput.focus();
        await page.keyboard.press('Tab');
        await expect(addButton).toBeFocused();
        expect(await addButton.evaluate(element => getComputedStyle(element).outlineStyle)).toBe('solid');
        if (darkMode) {
          await expect(page.locator('html')).toHaveClass(/dark/);
        } else {
          await expect(page.locator('html')).not.toHaveClass(/dark/);
        }

        await page.getByTestId('delete-account').click();
        const cancelButton = page.getByRole('button', { name: 'Anuluj' });
        await expect(cancelButton).toHaveClass(/destructive-action/);
        expect(await cancelButton.evaluate(element => getComputedStyle(element).color)).toBe('rgb(255, 255, 255)');
        await cancelButton.click();
      }
    });

  test('language selection persists across refresh and sign in', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'language-persistence-user', email: 'language@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
      await page.getByTestId('settings-section-toggle-ogolne').click();
      await page.getByTestId('language-select').selectOption('en');
      await expect(page.getByRole('heading', { name: '⚙️ Settings' })).toBeVisible();
      await page.evaluate(() => {
        sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
        localStorage.removeItem('__E2E_AUTH__');
      });
      await page.reload();
      // URL is the source of truth: refresh restores the settings route,
      // which shows the (English) login screen while signed out.
      await expect(page).toHaveURL(/\/panel\/ustawienia$/);
      await expect(page.getByRole('heading', { name: 'Welcome to BeeLog' })).toBeVisible();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'language-persistence-user', email: 'language@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await expect(page.getByRole('navigation', { name: 'Main navigation' })).toContainText('Commercial Apiaries');
    });

  test('10. Trwałość ustawień (tryb ciemny) po odświeżeniu', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Przejdź do ustawień
      await page.getByTestId('main-menu-toggle').click();
      await page.click('button:has-text("⚙️ Ustawienia")');
      await expect(page.locator('text=⚙️ Ustawienia')).toBeVisible();
      await page.getByTestId('settings-section-toggle-ogolne').click();
      await expect(page.locator('[data-testid="user-email"]')).toHaveText('e2e@beelog.test');

      // Włącz tryb ciemny
      await page.click('button:has-text("✨ Zmień na tryb ciemny")');
      await expect(page.locator('button:has-text("☀️ Zmień na tryb jasny")')).toBeVisible();

      // Odśwież stronę
      await page.reload();
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });
      await page.waitForTimeout(300);
      await openApiariesList(page);

      // Przejdź ponownie do ustawień i sprawdź czy tryb ciemny nadal jest aktywny
      await page.getByTestId('main-menu-toggle').click();
      await page.click('button:has-text("⚙️ Ustawienia")');
      await expect(page.locator('text=⚙️ Ustawienia')).toBeVisible();
      await page.getByTestId('settings-section-toggle-ogolne').click();
      await expect(page.locator('button:has-text("☀️ Zmień na tryb jasny")')).toBeVisible();
    });

  test('Collapsible Settings — domyślnie wszystkie sekcje zwinięte', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Przejdź do ustawień
      await page.getByTestId('main-menu-toggle').click();
      await page.click('text=⚙️ Ustawienia');
      // Wszystkie sekcje powinny być domyślnie zwinięte
      await expect(page.locator('[data-testid="settings-section-public-profile"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-ogolne"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-pasieczyska"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-warroza"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-trutowiska"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-queen-rearing"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-prywatnosc"]')).not.toBeVisible();

      // Przyciski nagłówków mają aria-expanded="false"
      await expect(page.locator('[data-testid="settings-section-toggle-public-profile"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-ogolne"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-pasieczyska"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-warroza"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-trutowiska"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-queen-rearing"]')).toHaveAttribute('aria-expanded', 'false');
      await expect(page.locator('[data-testid="settings-section-toggle-prywatnosc"]')).toHaveAttribute('aria-expanded', 'false');
    });

  test('Collapsible Settings — zwijanie i rozwijanie sekcji', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      await page.getByTestId('main-menu-toggle').click();
      await page.click('text=⚙️ Ustawienia');

      // Rozwiń sekcję Ogólne
      await page.click('[data-testid="settings-section-toggle-ogolne"]');
      await expect(page.locator('[data-testid="settings-section-ogolne"]')).toBeVisible();
      await expect(page.locator('[data-testid="settings-section-toggle-ogolne"]')).toHaveAttribute('aria-expanded', 'true');
      // Ikona ∧ powinna być widoczna w rozwiniętym nagłówku
      await expect(page.locator('[data-testid="settings-section-toggle-ogolne"]')).toContainText('∧');

      // Rozwiń sekcję Trutowiska bez wpływu na pozostałe sekcje
      await page.click('[data-testid="settings-section-toggle-trutowiska"]');
      await expect(page.locator('[data-testid="settings-section-trutowiska"]')).toBeVisible();
      await expect(page.locator('[data-testid="settings-section-pasieczyska"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-ogolne"]')).toBeVisible();
      // Zwiń sekcję Trutowiska
      await page.click('[data-testid="settings-section-toggle-trutowiska"]');
      await expect(page.locator('[data-testid="settings-section-trutowiska"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-pasieczyska"]')).not.toBeVisible();
      await expect(page.locator('[data-testid="settings-section-ogolne"]')).toBeVisible();
    });

  test('hatching-to-mating threshold from settings propagates to transition dates (NEW-07)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-threshold', name: 'Trutowisko Progowe', apiaryType: 'trutowisko', adminId: 'threshold-user', order: 0, uliki: [] }],
      uliki: { 'ap-threshold': [{ id: 'ulik-threshold', apiaryId: 'ap-threshold', name: 'Ulik Progowy', hiveType: 'Mini plus', hasQueen: false, queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, state: 'bezmatek', expectedHatchDate: '', expectedMatingDate: '', queenIntroducedAt: null, nfcLink: '', order: 0, history: [] }] },
      hives: {}, notes: {},
      userSettings: { frameTypes: [], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 20, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'threshold-user', email: 'threshold@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-trutowiska').click();
    const hatchInput = page.locator('xpath=//h3[contains(.,"Liczba dni od spodziewanego wygryzienia")]/following::input[@type="number"][1]');
    await expect(hatchInput).toHaveValue('20');
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: /Trutowiska/ }).click();
    await page.getByText('Trutowisko Progowe').click();
    await page.getByText('Ulik Progowy').click();
    await page.click('text=➕ Poddano matecznik (M)');
    await page.getByTestId('modal-queen-introduced-at').fill('2026-06-10');
    await page.locator('div[style*="position: fixed"] input[type="date"]').first().fill('2026-06-14');
    await page.click('button:has-text("Zapisz")');
    await expect(page.getByText('Spodziewany termin unasiennienia: 2026-07-04')).toBeVisible();
  });

  test('adding a frame type in settings propagates to the hive create form (NEW-09)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-frames', name: 'Pasieka Ramek', apiaryType: 'towarowe', adminId: 'frames-user', order: 0, hives: [] }],
      hives: { 'ap-frames': [] }, uliki: {}, notes: {},
      userSettings: { frameTypes: ['Wielkopolska'], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'frames-user', email: 'frames@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-pasieczyska').click();
    await page.locator('input[placeholder="Nowy rodzaj ramki (np. Dadant)"]').fill('Ramka NEW09');
    await page.getByRole('button', { name: 'Dodaj', exact: true }).click();
    await expect(page.getByText('Ramka NEW09')).toBeVisible();
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
    await page.getByText('Pasieka Ramek').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    const frameSelect = page.locator('div[style*="position: fixed"] select').nth(1);
    await expect(frameSelect.locator('option', { hasText: 'Ramka NEW09' })).toHaveCount(1);
  });

  test('varroa monitoring is a separate settings section', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [], hives: {}, uliki: {}, notes: {},
      userSettings: { frameTypes: ['Wielkopolska'], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language: 'pl', hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false, enableVarroaMonitoring: false }
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'varroa-section-user', email: 'varroa-section@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();

    const varroaToggleHeader = page.getByTestId('settings-section-toggle-warroza');
    await expect(varroaToggleHeader).toContainText('Monitorowanie warrozy');
    await expect(varroaToggleHeader).toHaveAttribute('aria-expanded', 'false');
    await expect(page.getByTestId('settings-section-warroza')).toHaveCount(0);
    await expect(page.getByTestId('varroa-monitoring-toggle')).toHaveCount(0);

    // Rozwinięcie sekcji pasieczysk towarowych nie pokazuje przełącznika warrozy.
    await page.getByTestId('settings-section-toggle-pasieczyska').click();
    await expect(page.getByTestId('settings-section-pasieczyska')).toBeVisible();
    await expect(page.getByTestId('varroa-monitoring-toggle')).toHaveCount(0);

    // Dopiero własna sekcja zawiera przełącznik.
    await varroaToggleHeader.click();
    await expect(page.getByTestId('settings-section-warroza')).toBeVisible();
    await expect(varroaToggleHeader).toHaveAttribute('aria-expanded', 'true');
    const toggle = page.getByTestId('varroa-monitoring-toggle');
    await expect(toggle).not.toBeChecked();
    await expect(toggle).toBeEnabled();
    await toggle.check();
    await expect(toggle).toBeChecked();
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__'))?.userSettings?.enableVarroaMonitoring)).toBe(true);
  });

  const defaultThresholds = {
    version: 1,
    osyp: { safe: [0.5, 0.5, 0.5, 2.5, 2, 2, 0.5, 0.5, 0.5], alarm: [1, 1, 1, 3, 3, 3, 1, 1, 1] },
    na100pszczol: { safe: [1, 1, 1, 2, 2, 2, 1, 1, 1], alarm: [1, 1, 1, 3, 3, 3, 2, 2, 2] }
  };

  async function openThresholdSettings(page, { enableVarroaMonitoring = true, language = 'pl' } = {}) {
    await page.evaluate(({ thresholds, enableVarroaMonitoring, language }) => {
      if (language === 'en') {
        sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
        localStorage.setItem('beelog_language', 'en');
      }
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [], hives: {}, uliki: {}, notes: {},
        userSettings: { frameTypes: ['Wielkopolska'], ulikTypes: ['Mini plus'], breedLines: [], darkMode: false, language, hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: true, enablePasieczyskaTowarowe: true, enableQueenRearing: false, enableVarroaMonitoring, varroaThresholds: thresholds }
      }));
    }, { thresholds: defaultThresholds, enableVarroaMonitoring, language });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'thresholds-user', email: 'thresholds@beelog.test' }));
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: language === 'en' ? '⚙️ Settings' : '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-warroza').click();
    await expect(page.getByTestId('varroa-thresholds-editor')).toBeVisible();
  }

  test('varroa thresholds editor saves a valid draft once and persists after reload', async ({ page }) => {
    await openThresholdSettings(page);

    await page.getByTestId('varroa-thresholds-toggle-osyp').click();
    const juneSafe = page.getByTestId('varroa-threshold-input-osyp-safe-6');
    await expect(juneSafe).toHaveValue('2,5');
    await expect(juneSafe).toHaveAttribute('aria-label', /Naturalny osyp.*Czerwiec.*Poziom bezpieczny/);

    await juneSafe.fill('2,7');
    // Szkic nie zapisuje nic do czasu kliknięcia „Zapisz progi”.
    expect(await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings.varroaThresholds.osyp.safe[3])).toBe(2.5);

    await page.getByTestId('varroa-thresholds-save').click();
    await expect(page.getByTestId('varroa-thresholds-saved')).toBeVisible();
    await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings.varroaThresholds.osyp.safe[3])).toBe(2.7);
    expect(await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings.varroaThresholds.na100pszczol.alarm[3])).toBe(3);

    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'thresholds-user', email: 'thresholds@beelog.test' }));
    await openApiariesList(page);
    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-section-toggle-warroza').click();
    await page.getByTestId('varroa-thresholds-toggle-osyp').click();
    await expect(page.getByTestId('varroa-threshold-input-osyp-safe-6')).toHaveValue('2,7');
  });

  test('varroa thresholds validation rejects safe above alarm and reset restores draft defaults only', async ({ page }) => {
    await openThresholdSettings(page);

    await page.getByTestId('varroa-thresholds-toggle-osyp').click();
    const juneSafe = page.getByTestId('varroa-threshold-input-osyp-safe-6');
    await juneSafe.fill('9');
    await page.getByTestId('varroa-thresholds-save').click();

    await expect(page.getByTestId('varroa-thresholds-error')).toBeVisible();
    await expect(juneSafe).toHaveAttribute('aria-invalid', 'true');
    expect(await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings.varroaThresholds.osyp.safe[3])).toBe(2.5);

    await page.getByTestId('varroa-thresholds-reset').click();
    await expect(juneSafe).toHaveValue('2');
    await expect(page.getByTestId('varroa-thresholds-error')).toHaveCount(0);
    expect(await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings.varroaThresholds.osyp.safe[3])).toBe(2.5);
  });

  test('varroa thresholds are disabled with help when monitoring is off and labelled in English', async ({ page }) => {
    await openThresholdSettings(page, { enableVarroaMonitoring: false });

    await expect(page.getByTestId('varroa-thresholds-disabled-help')).toContainText('Włącz monitorowanie warrozy');
    await page.getByTestId('varroa-thresholds-toggle-pudrowy').click();
    await expect(page.getByTestId('varroa-threshold-input-pudrowy-safe-3')).toBeDisabled();
    await expect(page.getByTestId('varroa-thresholds-save')).toBeDisabled();

    await openThresholdSettings(page, { enableVarroaMonitoring: true, language: 'en' });
    await expect(page.getByTestId('varroa-thresholds-save')).toContainText('Save thresholds');
    await expect(page.getByTestId('varroa-thresholds-toggle-osyp')).toContainText('Natural mite drop');
  });

});
