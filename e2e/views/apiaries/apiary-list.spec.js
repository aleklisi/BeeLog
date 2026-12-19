const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('ApiariesView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-views/spec.md — Show apiaries in separate type-specific views' }] }, () => {
  test('menu opens separate apiary lists in English', async ({ page }) => {
      await page.evaluate(() => {
        localStorage.removeItem('__E2E_STATE__');
        localStorage.setItem('beelog_language', 'en');
        sessionStorage.setItem('__PRESERVE_LANGUAGE__', 'true');
      });
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'split-view-user-en', email: 'split-en@beelog.test' }));
      await openApiariesList(page, true);

      await page.getByText('+ Add Apiary').click();
      await page.locator('input[placeholder="Apiary name"]').fill('Commercial sample');
      await page.locator('div[style*="position: fixed"] select').selectOption('towarowe');
      await page.getByRole('button', { name: 'Save' }).click();
      await expect(page.getByText('Commercial sample')).toBeVisible();

      await page.getByText('+ Add Apiary').click();
      await page.locator('input[placeholder="Apiary name"]').fill('Mating sample');
      await page.locator('div[style*="position: fixed"] select').selectOption('trutowisko');
      await page.getByRole('button', { name: 'Save' }).click();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Mating Apiaries' }).click();
      await expect(page.getByRole('heading', { name: 'Mating Apiaries' })).toBeVisible();
      await expect(page.getByText('Mating sample')).toBeVisible();
      await expect(page.getByText('Commercial sample')).not.toBeVisible();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Commercial Apiaries' }).click();
      await expect(page.getByRole('heading', { name: 'Commercial Apiaries' })).toBeVisible();
      await expect(page.getByText('Commercial sample')).toBeVisible();
      await expect(page.getByText('Mating sample')).not.toBeVisible();
    });

  test('2, 3, 4. Dodanie, Edycja i Usunięcie Pasieczyska', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      // Symulacja zalogowania przez port Elm
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // 2. Dodanie pasieczyska
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka E2E Testowa');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Pasieka E2E Testowa')).toBeVisible();

      // 3. Edycja pasieczyska (zakładka „Ustawienia” widoku pasieki towarowej)
      await page.locator('[data-testid="apiary-card"] h3').click();
      await expect(page.getByRole('heading', { name: /Pasieka: Pasieka E2E Testowa/ })).toBeVisible();
      await page.getByTestId('commercial-hive-view-settings').click();
      await page.getByLabel('Nazwa pasieczyska:').fill('Pasieka E2E Edytowana');
      await page.getByRole('button', { name: 'Zapisz' }).click();
      await expect(page.getByTestId('apiary-settings-view')).toBeVisible();
      await page.getByRole('button', { name: '← Powrót' }).click();
      await expect(page.locator('text=Pasieka E2E Edytowana')).toBeVisible();

      // 4. Usunięcie pasieczyska
      await page.click('button:has-text("🗑️")');
      await page.click('button:has-text("Potwierdź usunięcie")');
      await expect(page.locator('h3:has-text("Pasieka E2E Edytowana")')).not.toBeVisible();
    });

  test('8. Type-specific apiary views', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Pasieka Towarowa
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Towarowa');
      await page.selectOption('div[style*="position: fixed"] select', 'towarowe');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Pasieka Towarowa')).toBeVisible();

      // Dodaj Trutowisko Filtr
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Filtr');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Filtr')).toBeVisible();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await expect(page.locator('text=Pasieka Towarowa')).toBeVisible();
      await expect(page.locator('text=Trutowisko Filtr')).not.toBeVisible();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await expect(page.locator('text=Trutowisko Filtr')).toBeVisible();
      await expect(page.locator('text=Pasieka Towarowa')).not.toBeVisible();
    });

  test('16. Opcjonalne pasieczyska towarowe', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Pasieka Towarowa
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Testowa Opcjonalna');
      await page.selectOption('div[style*="position: fixed"] select', 'towarowe');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Pasieka Testowa Opcjonalna')).toBeVisible();

      // Przejdź do ustawień i wyłącz Pasieczyska Towarowe
      const settingsBtn = page.getByRole('button', { name: '⚙️ Ustawienia' });
      if (!(await settingsBtn.isVisible())) {
        await page.getByTestId('main-menu-toggle').click();
      }
      await settingsBtn.click();
      await expect(page.locator('text=⚙️ Ustawienia')).toBeVisible();
      if (!(await page.getByTestId('commercial-apiaries-toggle').isVisible())) {
        await page.getByTestId('settings-tab-commercial-apiaries').click();
      }
      await page.getByTestId('commercial-apiaries-toggle').uncheck();
      await page.click('button:has-text("← Powrót")');

      // Sprawdź czy Pasieka Testowa Opcjonalna zniknęła z listy
      await expect(page.locator('text=Pasieka Testowa Opcjonalna')).not.toBeVisible();

      // Wróć do ustawień i włącz ponownie Pasieczyska Towarowe
      if (!(await settingsBtn.isVisible())) {
        await page.getByTestId('main-menu-toggle').click();
      }
      await settingsBtn.click();
      await page.getByTestId('settings-tab-commercial-apiaries').click();
      const commercialToggle = page.getByTestId('commercial-apiaries-toggle');
      await expect(commercialToggle).toBeVisible();
      await commercialToggle.evaluate(element => element.click());
      await expect(commercialToggle).toBeChecked();
      await page.click('button:has-text("← Powrót")');

      // Sprawdź czy Pasieka Testowa Opcjonalna znów jest widoczna
      await expect(page.locator('text=Pasieka Testowa Opcjonalna')).toBeVisible();
    });

  test('type-scoped creation assigns the view type and preserves detail navigation', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'scoped-create-user', email: 'create@beelog.test' }));

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await expect(page.getByTestId('apiary-empty-state')).toContainText('Brak trutowisk');
      await page.getByText('+ Dodaj Pasieczysko').click();
      await expect(page.locator('div[style*="position: fixed"] select')).toHaveCount(0);
      await page.locator('input[placeholder="Nazwa pasieczyska"]').fill('Scoped mating apiary');
      await page.getByRole('button', { name: 'Zapisz' }).click();
      await page.getByText('Scoped mating apiary').click();
      await expect(page.getByText('Trutowisko: Scoped mating apiary')).toBeVisible();
      await page.getByText('← Powrót').click();
      await expect(page.getByText('Scoped mating apiary')).toBeVisible();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await expect(page.getByTestId('apiary-empty-state')).toContainText('Brak pasieczysk towarowych');
      await page.getByText('+ Dodaj Pasieczysko').click();
      await expect(page.locator('div[style*="position: fixed"] select')).toHaveCount(0);
      await page.locator('input[placeholder="Nazwa pasieczyska"]').fill('Scoped commercial apiary');
      await page.getByRole('button', { name: 'Zapisz' }).click();
      await page.getByText('Scoped commercial apiary').click();
      await expect(page.getByText('Pasieka: Scoped commercial apiary')).toBeVisible();
    });

  test('menu opens separate mating and commercial apiary lists', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'split-view-user', email: 'split@beelog.test' }));
      await openApiariesList(page);

      await page.getByText('+ Dodaj Pasieczysko').click();
      await page.locator('input[placeholder="Nazwa pasieczyska"]').fill('Commercial sample');
      await page.locator('div[style*="position: fixed"] select').selectOption('towarowe');
      await page.getByRole('button', { name: 'Zapisz' }).click();
      await expect(page.getByText('Commercial sample')).toBeVisible();

      await page.getByText('+ Dodaj Pasieczysko').click();
      await page.locator('input[placeholder="Nazwa pasieczyska"]').fill('Mating sample');
      await page.locator('div[style*="position: fixed"] select').selectOption('trutowisko');
      await page.getByRole('button', { name: 'Zapisz' }).click();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await expect(page.getByRole('heading', { name: 'Trutowiska' })).toBeVisible();
      await expect(page.getByText('Mating sample')).toBeVisible();
      await expect(page.getByText('Commercial sample')).not.toBeVisible();

      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await expect(page.getByRole('heading', { name: 'Pasieczyska towarowe' })).toBeVisible();
      await expect(page.getByText('Commercial sample')).toBeVisible();
      await expect(page.getByText('Mating sample')).not.toBeVisible();
    });

  test('7.2. Alert wymagający uwagi na karcie trutowiska na liście pasiek', async ({ page }) => {
      const { yesterday, tomorrow } = await page.evaluate(() => {
        const dateOffset = offset => {
          const date = new Date();
          date.setHours(12, 0, 0, 0);
          date.setDate(date.getDate() + offset);
          const pad = n => String(n).padStart(2, '0');
          return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
        };
        return { yesterday: dateOffset(-1), tomorrow: dateOffset(1) };
      });

      await page.evaluate(({ yesterday, tomorrow }) => {
        const ulikiSingle = [
          { id: 'single-ok', name: 'Ulik Spokojny', hiveType: 'Mini plus', state: 'pusty', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 0, history: [] },
          { id: 'single-urgent', name: 'Ulik Pilny', hiveType: 'Mini plus', state: 'bezmatek', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 1, history: [] }
        ];

        const ulikiMultiple = [
          { id: 'm-1', name: 'Ulik Jeden', hiveType: 'Mini plus', state: 'bezmatek', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 0, history: [] },
          { id: 'm-2', name: 'Ulik Dwa', hiveType: 'Mini plus', state: 'z_matecznikiem', hasQueen: true, expectedHatchDate: yesterday, expectedMatingDate: tomorrow, order: 1, history: [] },
          { id: 'm-3', name: 'Ulik Trzy', hiveType: 'Mini plus', state: 'pusty', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 2, history: [] },
          { id: 'm-4', name: 'Ulik Cztery', hiveType: 'Mini plus', state: 'matka_wygryziona', hasQueen: true, expectedHatchDate: tomorrow, expectedMatingDate: yesterday, order: 3, history: [] }
        ];

        const ulikiClean = [
          { id: 'clean-1', name: 'Ulik Czysty Pusty', hiveType: 'Mini plus', state: 'pusty', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 0, history: [] },
          { id: 'clean-2', name: 'Ulik Czysty Przyszłość', hiveType: 'Mini plus', state: 'z_matecznikiem', hasQueen: true, expectedHatchDate: tomorrow, expectedMatingDate: tomorrow, order: 1, history: [] }
        ];

        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [
            {
              id: 'mating-single', name: 'Trutowisko Pojedyncze', apiaryType: 'trutowisko',
              adminId: 'e2e-test-uid', order: 0,
              uliki: ulikiSingle, hives: []
            },
            {
              id: 'mating-multiple', name: 'Trutowisko Wielokrotne', apiaryType: 'trutowisko',
              adminId: 'e2e-test-uid', order: 1,
              uliki: ulikiMultiple, hives: []
            },
            {
              id: 'mating-clean', name: 'Trutowisko Czyste', apiaryType: 'trutowisko',
              adminId: 'e2e-test-uid', order: 2,
              uliki: ulikiClean, hives: []
            },
            {
              id: 'comm-1', name: 'Pasieka Towarowa Alert', apiaryType: 'towarowe',
              adminId: 'e2e-test-uid', order: 3,
              uliki: [], hives: [{ id: 'hive-1', name: 'Ul 1', frameType: 'Dadant', bodyEditor: { bodies: [] }, notes: [] }]
            }
          ],
          uliki: {
            'mating-single': ulikiSingle,
            'mating-multiple': ulikiMultiple,
            'mating-clean': ulikiClean
          },
          hives: {
            'comm-1': [{ id: 'hive-1', name: 'Ul 1', frameType: 'Dadant', bodyEditor: { bodies: [] }, notes: [] }]
          },
          notes: {}
        }));
      }, { yesterday, tomorrow });

      await page.reload();
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });

      await openApiariesList(page);

      // 1. Pasieka towarowa nie posiada alertu ulików
      const commercialHeader = page.getByRole('heading', { level: 3, name: 'Pasieka Towarowa Alert' }).locator('..');
      await expect(commercialHeader.getByTestId('apiary-attention-alert')).toHaveCount(0);

      // 2. Trutowisko bez aktywnych alertów nie posiada wykrzyknika
      const cleanHeader = page.getByRole('heading', { level: 3, name: 'Trutowisko Czyste' }).locator('..');
      await expect(cleanHeader.getByTestId('apiary-attention-alert')).toHaveCount(0);

      // 3. Trutowisko z jednym alertowym ulikem pokazuje wykrzyknik z nazwą tego uliku
      const singleAlert = page.getByRole('heading', { level: 3, name: 'Trutowisko Pojedyncze' }).locator('..').getByTestId('apiary-attention-alert');
      await expect(singleAlert).toBeVisible();
      await expect(singleAlert).toHaveAttribute('title', 'Uliki wymagające akcji: Ulik Pilny');
      await expect(singleAlert).toHaveAttribute('aria-label', 'Uliki wymagające akcji: Ulik Pilny');

      // 4. Trutowisko z wieloma alertami wymienia wszystkie alertowe uliki w kolejności listy
      const multipleAlert = page.getByRole('heading', { level: 3, name: 'Trutowisko Wielokrotne' }).locator('..').getByTestId('apiary-attention-alert');
      await expect(multipleAlert).toBeVisible();
      await expect(multipleAlert).toHaveAttribute('title', 'Uliki wymagające akcji: Ulik Jeden, Ulik Dwa, Ulik Cztery');
      await expect(multipleAlert).toHaveAttribute('aria-label', 'Uliki wymagające akcji: Ulik Jeden, Ulik Dwa, Ulik Cztery');

      // 5. Alert jest dostępny przez klawiaturę (focus)
      await multipleAlert.focus();
      await expect(multipleAlert).toBeFocused();

      // 6. Kliknięcie w alert nie uruchamia nawigacji karty trutowiska
      await multipleAlert.click();
      await expect(page.locator('text=Twoje Pasieczyska')).toBeVisible();
      await expect(page.getByRole('heading', { level: 3, name: 'Trutowisko Wielokrotne' })).toBeVisible();

      // 7. Kliknięcie w treść karty pasieki normalnie otwiera widok trutowiska i zachowuje pojedyncze alerty ulików
      await page.getByRole('heading', { level: 3, name: 'Trutowisko Wielokrotne' }).click();
      await expect(page.getByText('Trutowisko: Trutowisko Wielokrotne')).toBeVisible();
      await expect(page.getByRole('button', { name: 'Brak matki w ulu', exact: true })).toBeVisible();
    });

  test('empty state: account without apiaries shows the empty message (NEW-06)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'empty-apiaries-user', email: 'empty@beelog.test' }));
    await openApiariesList(page);
    await expect(page.getByText('Brak pasieczysk.')).toBeVisible();
  });

});
