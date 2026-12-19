const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');
const { hive, ulik } = require('../../helpers/factories');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('UlikListView', { annotation: [{ type: 'openspec', description: 'openspec/specs/mating-apiaries/spec.md — Identify mating hives requiring attention' }] }, () => {
  test('7. Trutowisko i Uliki Weselne', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Trutowisko
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Testowe');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Testowe')).toBeVisible();

      // Wejdź do trutowiska
      await page.click('text=Trutowisko Testowe');
      await expect(page.locator('text=Trutowisko: Trutowisko Testowe')).toBeVisible();

      // Dodaj Ulik Weselny
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik 1');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik 1')).toBeVisible();

      // Wejdź do szczegółów uliku
      await page.click('text=Ulik 1');
      await expect(page.locator('text=Karta ula: Trutowisko Testowe/Ulik 1')).toBeVisible();
      await page.getByTestId('ulik-detail-tab-settings').click();

      // Test dat spodziewanego wygryzienia i unasiennienia (+12 dni)
      await page.fill('input[type="date"]', '2026-11-01');
      await expect(page.locator('input[type="date"]').nth(1)).toHaveValue('2026-11-13');

      // Test przejść stanów
      await page.getByTestId('ulik-detail-tab-main').click();
      await expect(page.locator('text=Aktualny stan: (B) Bezmatek')).toBeVisible();
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(231, 76, 60)');
      await page.click('text=➕ Poddano matecznik (M)');
      await page.locator('div[style*="position: fixed"] input[type="date"]').first().fill('2099-01-01');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Aktualny stan: (M) Matecznik')).toBeVisible();
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(247, 220, 111)');
      await expect(page.locator('text=(B) - Poddano Matecznik -> (M)')).toBeVisible();

      await page.click('text=🦋 Matka się wygryzła (N)');
      await expect(page.locator('text=Aktualny stan: (N) Matka nieunasienniona')).toBeVisible();
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(212, 172, 13)');
      await expect(page.locator('text=(M) - Matka się wygryzła -> (N)')).toBeVisible();

      await page.click('text=👑 Matka się unasienniła (UNC)');
      await expect(page.locator('text=Aktualny stan: (UNC) Matka unasienniona')).toBeVisible();
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(39, 174, 96)');
      await expect(page.locator('text=(N) - Matka się unasienniła (UNC) -> (UNC)')).toBeVisible();

      // Test przycisku "zabieram matkę" powracającego do stanu Bezmatek
      await page.click('button:has-text("zabieram matkę (B)")');
      await expect(page.locator('text=Aktualny stan: (B) Bezmatek')).toBeVisible();
      await expect(page.locator('text=(UNC) - Zabrano matkę / zresetowano stan -> (B)')).toBeVisible();
    });

  test('7.1. Alerts wymagające uwagi na liście ulików weselnych', async ({ page }) => {
      const { yesterday, tomorrow, past35Days } = await page.evaluate(() => {
        const dateOffset = offset => {
          const date = new Date();
          date.setHours(12, 0, 0, 0);
          date.setDate(date.getDate() + offset);
          const pad = n => String(n).padStart(2, '0');
          return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
        };
        return { yesterday: dateOffset(-1), tomorrow: dateOffset(1), past35Days: dateOffset(-35) };
      });
      await page.evaluate(({ yesterday, tomorrow, past35Days }) => {
        const uliki = [
          { id: 'queenless', name: 'Bezmatek', hiveType: 'Mini plus', state: 'bezmatek', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 0, history: [] },
          { id: 'auto-pnu', name: 'Po terminie wygryzienia', hiveType: 'Mini plus', state: 'z_matecznikiem', hasQueen: true, expectedHatchDate: yesterday, expectedMatingDate: tomorrow, order: 1, history: [] },
          { id: 'overdue-30days-n', name: 'Po terminie 30 dni (N)', hiveType: 'Mini plus', state: 'matka_wygryziona', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: tomorrow, order: 2, history: [] },
          { id: 'overdue-30days-pnu', name: 'Po terminie 30 dni (PNU)', hiveType: 'Mini plus', state: 'pnu', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: tomorrow, order: 3, history: [] },
          { id: 'auto-punc', name: 'Potencjalnie czerwi', hiveType: 'Mini plus', state: 'punc', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: yesterday, order: 4, history: [] },
          { id: 'future', name: 'Termin w przyszłości', hiveType: 'Mini plus', state: 'z_matecznikiem', hasQueen: true, expectedHatchDate: tomorrow, expectedMatingDate: tomorrow, order: 5, history: [] }
        ];
        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [{
            id: 'attention-apiary', name: 'Trutowisko Alertów', apiaryType: 'trutowisko',
            adminId: 'e2e-test-uid', order: 0,
            uliki, hives: []
          }], uliki: { 'attention-apiary': uliki }, hives: {}, notes: {}
        }));
      }, { yesterday, tomorrow, past35Days });
      await page.reload();
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });
      await openApiariesList(page);
      await page.getByText('Trutowisko Alertów').click();
      await expect(page.getByText('Trutowisko: Trutowisko Alertów')).toBeVisible();

      const alerts = page.locator('button[aria-label]:not([data-testid="main-menu-toggle"])');
      await expect(alerts).toHaveCount(3);
      await expect(page.getByRole('button', { name: 'Brak matki w ulu', exact: true })).toHaveAttribute('title', 'Brak matki w ulu');
      await expect(page.getByRole('button', { name: 'Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona', exact: true })).toHaveCount(2);
      await expect(page.getByText('Termin w przyszłości').locator('..').locator('button[aria-label]')).toHaveCount(0);
      await expect(page.getByText('Potencjalnie czerwi').locator('..').locator('button[aria-label]')).toHaveCount(0);

      const queenlessAlert = page.getByRole('button', { name: 'Brak matki w ulu' });
      await queenlessAlert.focus();
      await expect(queenlessAlert).toBeFocused();
      await queenlessAlert.click();
      await expect(page.getByText('Trutowisko: Trutowisko Alertów')).toBeVisible();
    });

  test('7.3. Filtr tylko wymagające akcji na liście ulików weselnych', async ({ page }) => {
      const { tomorrow, past35Days } = await page.evaluate(() => {
        const dateOffset = offset => {
          const date = new Date();
          date.setHours(12, 0, 0, 0);
          date.setDate(date.getDate() + offset);
          const pad = n => String(n).padStart(2, '0');
          return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
        };
        return { tomorrow: dateOffset(1), past35Days: dateOffset(-35) };
      });

      await page.evaluate(({ tomorrow, past35Days }) => {
        const uliki = [
          { id: 'u-queenless', name: 'Ulik Bezmatek', hiveType: 'Mini plus', state: 'bezmatek', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 0, history: [] },
          { id: 'u-overdue-pnu', name: 'Ulik PNU Deadline', hiveType: 'Mini plus', state: 'pnu', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: tomorrow, order: 1, history: [] },
          { id: 'u-overdue-n', name: 'Ulik N Deadline', hiveType: 'Mini plus', state: 'matka_wygryziona', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: tomorrow, order: 2, history: [] },
          { id: 'u-future', name: 'Ulik W Przyszłości', hiveType: 'Mini plus', state: 'z_matecznikiem', hasQueen: true, expectedHatchDate: tomorrow, expectedMatingDate: tomorrow, order: 3, history: [] },
          { id: 'u-punc', name: 'Ulik PUNC', hiveType: 'Mini plus', state: 'punc', hasQueen: true, expectedHatchDate: past35Days, expectedMatingDate: past35Days, order: 4, history: [] },
          { id: 'u-clean', name: 'Ulik Pusty', hiveType: 'Mini plus', state: 'pusty_ulik', hasQueen: false, expectedHatchDate: '', expectedMatingDate: '', order: 5, history: [] }
        ];
        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [{
            id: 'filter-action-apiary', name: 'Trutowisko Filtr Akcji', apiaryType: 'trutowisko',
            adminId: 'e2e-test-uid', order: 0,
            uliki, hives: []
          }], uliki: { 'filter-action-apiary': uliki }, hives: {}, notes: {}
        }));
      }, { tomorrow, past35Days });

      await page.reload();
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });
      await openApiariesList(page);
      await page.getByText('Trutowisko Filtr Akcji').click();
      await expect(page.getByText('Trutowisko: Trutowisko Filtr Akcji')).toBeVisible();

      // 1. Domyślnie checkbox "Tylko wymagające akcji" jest odznaczony i widoczne są wszystkie uliki
      const actionCheckbox = page.getByRole('checkbox', { name: 'Tylko wymagające akcji' });
      await expect(actionCheckbox).toBeVisible();
      await expect(actionCheckbox).not.toBeChecked();

      await expect(page.getByText('Ulik Bezmatek')).toBeVisible();
      await expect(page.getByText('Ulik PNU Deadline')).toBeVisible();
      await expect(page.getByText('Ulik N Deadline')).toBeVisible();
      await expect(page.getByText('Ulik W Przyszłości')).toBeVisible();
      await expect(page.getByText('Ulik PUNC')).toBeVisible();
      await expect(page.getByText('Ulik Pusty')).toBeVisible();

      // 2. Po zaznaczeniu widoczne są tylko uliki wymagające akcji (bezmatek, przeterminowane N/PNU)
      await actionCheckbox.check();
      await expect(actionCheckbox).toBeChecked();

      await expect(page.getByText('Ulik Bezmatek')).toBeVisible();
      await expect(page.getByText('Ulik PNU Deadline')).toBeVisible();
      await expect(page.getByText('Ulik N Deadline')).toBeVisible();

      await expect(page.getByText('Ulik W Przyszłości')).not.toBeVisible();
      await expect(page.getByText('Ulik PUNC')).not.toBeVisible();
      await expect(page.getByText('Ulik Pusty')).not.toBeVisible();

      // Zachowane są znaczniki uwagi (!) na ulikach wymagających akcji
      const alerts = page.locator('button[aria-label]:not([data-testid="main-menu-toggle"])');
      await expect(alerts).toHaveCount(3);

      // 3. Połączenie filtru akcji z filtrem stanu ulików
      await page.getByTestId('ulik-filter-state-pnu').click();

      await expect(page.getByText('Ulik PNU Deadline')).toBeVisible();
      await expect(page.getByText('Ulik Bezmatek')).not.toBeVisible();
      await expect(page.getByText('Ulik N Deadline')).not.toBeVisible();
      await expect(page.getByText('Ulik W Przyszłości')).not.toBeVisible();
      await expect(page.getByText('Ulik Pusty')).not.toBeVisible();

      // 4. Pusty stan przy braku dopasowań
      await page.getByTestId('ulik-filter-state-pusty_ulik').click();
      await expect(page.getByText('Brak ulików wymagających akcji.')).toBeVisible();

      // Lista pozostaje sterowalna i responsywna
      await page.getByTestId('ulik-filter-state-all').click();
      await expect(page.getByText('Brak ulików wymagających akcji.')).not.toBeVisible();
      await expect(page.getByText('Ulik Bezmatek')).toBeVisible();

      // 5. Odznaczenie checkboxa przywraca pełną listę
      await actionCheckbox.uncheck();
      await expect(actionCheckbox).not.toBeChecked();

      await expect(page.getByText('Ulik Bezmatek')).toBeVisible();
      await expect(page.getByText('Ulik PNU Deadline')).toBeVisible();
      await expect(page.getByText('Ulik N Deadline')).toBeVisible();
      await expect(page.getByText('Ulik W Przyszłości')).toBeVisible();
      await expect(page.getByText('Ulik PUNC')).toBeVisible();
      await expect(page.getByText('Ulik Pusty')).toBeVisible();

      // 6. Nawigacja do uliku i powrót (brak modyfikacji danych)
      await page.getByText('Ulik PNU Deadline').click();
      await expect(page.getByText('Karta ula: Trutowisko Filtr Akcji/Ulik PNU Deadline')).toBeVisible();
      await page.getByRole('button', { name: '← Powrót' }).click();
      await expect(page.getByText('Trutowisko: Trutowisko Filtr Akcji')).toBeVisible();

      const storedData = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(storedData.uliki['filter-action-apiary']).toHaveLength(6);
    });

  test('9. Filtr stanów ulików weselnych', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Trutowisko
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Stanów');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Stanów')).toBeVisible();

      // Wejdź do trutowiska
      await page.click('text=Trutowisko Stanów');
      await expect(page.locator('text=Trutowisko: Trutowisko Stanów')).toBeVisible();

      // Dodaj Ulik 1 (zostaje Bezmatek)
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Bezmatek');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik Bezmatek')).toBeVisible();

      // Dodaj Ulik 2
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Z Matecznikiem');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik Z Matecznikiem')).toBeVisible();

      // Zmień stan Ulik Z Matecznikiem na (M) Matecznik
      await page.click('text=Ulik Z Matecznikiem');
      await page.click('text=➕ Poddano matecznik (M)');
      await page.locator('div[style*="position: fixed"] input[type="date"]').first().fill('2099-01-01');
      await page.click('button:has-text("Zapisz")');
      await page.click('text=← Powrót');

      // Przetestuj filtr stanów: Bezmatek
      await page.getByTestId('ulik-filter-state-bezmatek').click();
      await expect(page.getByTestId('ulik-filter-state-bezmatek')).toHaveAttribute('aria-pressed', 'true');
      await expect(page.locator('text=Ulik Bezmatek')).toBeVisible();
      await expect(page.locator('text=Ulik Z Matecznikiem')).not.toBeVisible();

      // Ponowne kliknięcie aktywnego stanu wraca do wszystkich ulików
      await page.getByTestId('ulik-filter-state-bezmatek').click();
      await expect(page.getByTestId('ulik-filter-state-all')).toHaveAttribute('aria-pressed', 'true');
      await expect(page.locator('text=Ulik Z Matecznikiem')).toBeVisible();

      // Przetestuj filtr stanów: Z matecznikiem
      await page.getByTestId('ulik-filter-state-z_matecznikiem').click();
      await expect(page.getByTestId('ulik-filter-state-z_matecznikiem')).toHaveAttribute('aria-pressed', 'true');
      await expect(page.locator('text=Ulik Z Matecznikiem')).toBeVisible();
      await expect(page.locator('text=Ulik Bezmatek')).not.toBeVisible();

      // Przetestuj filtr stanów: Wszystkie
      await page.getByTestId('ulik-filter-state-all').click();
      await expect(page.locator('text=Ulik Bezmatek')).toBeVisible();
      await expect(page.locator('text=Ulik Z Matecznikiem')).toBeVisible();
    });

  test('12. Przenoszenie ulika weselnego między trutowiskami', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Trutowisko 1
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Źródłowe');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Źródłowe')).toBeVisible();

      // Dodaj Trutowisko 2
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Docelowe');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Docelowe')).toBeVisible();

      // Wejdź do Trutowisko Źródłowe i dodaj ulik
      await page.click('text=Trutowisko Źródłowe');
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik do Przeniesienia');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik do Przeniesienia')).toBeVisible();

      // Wejdź w szczegóły uliku żeby pobrać NFC link
      await page.click('text=Ulik do Przeniesienia');
      await page.getByTestId('ulik-detail-tab-settings').click();
      const nfcInput = page.locator('label:has-text("Link do NFC:") + div input[readonly]');
      await expect(nfcInput).toBeVisible();
      const originalNfcLink = await nfcInput.inputValue();
      expect(originalNfcLink).toContain('#ulik/');

      // Powrót do listy ulików w Trutowisko Źródłowe
      await page.click('button:has-text("← Powrót")');
      await expect(page.getByRole('heading', { name: 'Trutowisko: Trutowisko Źródłowe' })).toBeVisible();

      // Kliknij przycisk przeniesienia (🚚) na uliku
      const moveButton = page.getByTestId('MoveMatingHive');
      await expect(moveButton).toBeVisible();
      await moveButton.click();
      await expect(page.locator('text=Przenieś ulik: Ulik do Przeniesienia')).toBeVisible();

      // Wybierz docelowe trutowisko i kliknij Przenieś
      await page.selectOption('div[style*="position: fixed"] select', { label: 'Trutowisko Docelowe' });
      await page.getByTestId('submit-move-mating-hive').click();

      // Modal powinien zniknąć, a ulik powinien zniknąć z Trutowisko Źródłowe
      await expect(page.locator('text=Przenieś ulik: Ulik do Przeniesienia')).not.toBeVisible();
      await expect(page.locator('h3:has-text("Ulik do Przeniesienia")')).not.toBeVisible();

      // Powrót do listy pasieczysk i wejście do Trutowisko Docelowe
      await page.click('button:has-text("← Powrót")');
      await page.click('text=Trutowisko Docelowe');
      await expect(page.locator('text=Ulik do Przeniesienia')).toBeVisible();

      // Wejdź w szczegóły ulika w nowym trutowisku i zweryfikuj, że link NFC nie uległ zmianie
      await page.click('text=Ulik do Przeniesienia');
      await page.getByTestId('ulik-detail-tab-settings').click();
      await expect(nfcInput).toBeVisible();
      const movedNfcLink = await nfcInput.inputValue();
      expect(movedNfcLink).toEqual(originalNfcLink);
    });

  test('drag and drop reorders filtered mating hives persistently', async ({ page }) => {
      await page.setViewportSize({ width: 1280, height: 1200 });
      const hive = (id, name, apiaryId, order) => ({ id, name, apiaryId, order, hiveType: 'korpusowy', frameType: 'Wielkopolska' });
      const ulik = (id, name, apiaryId, state, order) => ({ id, name, apiaryId, state, order, hiveType: 'Mini plus', hasQueen: state !== 'bezmatek', history: [] });
      await page.evaluate(({ hives, uliki }) => {
        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [
            { id: 'mating-a', name: 'Mating A', apiaryType: 'trutowisko', adminId: 'order-user', order: 0 },
            { id: 'mating-b', name: 'Mating B', apiaryType: 'trutowisko', adminId: 'order-user', order: 1 },
            { id: 'commercial-a', name: 'Commercial A', apiaryType: 'towarowe', adminId: 'order-user', order: 2 },
            { id: 'commercial-b', name: 'Commercial B', apiaryType: 'towarowe', adminId: 'order-user', order: 3 }
          ],
          hives: { 'commercial-a': hives, 'commercial-b': [ { id: 'hive-other', name: 'Other Apiary Hive', apiaryId: 'commercial-b', order: 0 } ] },
          uliki,
          notes: {},
          queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], rearingBatches: [], sequences: {} }
        }));
      }, {
        hives: [hive('hive-a', 'Hive A', 'commercial-a', 0), hive('hive-b', 'Hive B', 'commercial-a', 1), hive('hive-c', 'Hive C', 'commercial-a', 2)],
        uliki: { 'mating-a': [
          ulik('ulik-a', 'Ulik A', 'mating-a', 'bezmatek', 0),
          ulik('ulik-hidden', 'Ulik Hidden', 'mating-a', 'pusty_ulik', 1),
          ulik('ulik-b', 'Ulik B', 'mating-a', 'bezmatek', 2)
        ], 'mating-b': [ulik('ulik-other', 'Ulik Other Apiary', 'mating-b', 'bezmatek', 0)] }
      });
      await page.reload();
      page.on('console', msg => console.log('PAGE:', msg.text()));
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'order-user', email: 'order@beelog.test' }));

      const dragCardTo = async (source, target, after) => {
        const box = await target.boundingBox();
        console.log('DRAGGING', await source.getAttribute('data-order-id'), 'TO', await target.getAttribute('data-order-id'), 'box:', box);
        await source.dragTo(target, {
          targetPosition: { x: box.width / 2, y: box.height * (after ? 0.8 : 0.2) },
          steps: 8
        });
      };
      const idsIn = async (selector, attr) => page.locator(selector).evaluateAll((nodes, attribute) => nodes.map(node => node.getAttribute(attribute)), attr);
      await page.getByRole('button', { name: '← Powrót' }).click();
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await page.getByText('Mating A').click();
      await page.getByTestId('ulik-filter-state-bezmatek').click();
      const visibleUlikOrder = () => idsIn('[data-testid="mating-hive-card"]', 'data-ulik-id');
      await expect.poll(visibleUlikOrder).toEqual(['ulik-a', 'ulik-b']);
      await expect(page.locator('[data-testid="mating-hive-card"] button[title="Przesuń w górę"], [data-testid="mating-hive-card"] button[title="Przesuń w dół"]')).toHaveCount(0);
      await dragCardTo(page.locator('[data-testid="mating-hive-card"][data-ulik-id="ulik-a"]'), page.locator('[data-testid="mating-hive-card"][data-ulik-id="ulik-b"]'), true);
      await expect.poll(visibleUlikOrder).toEqual(['ulik-b', 'ulik-a']);
      await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).uliki['mating-b'].map(item => item.id))).toEqual(['ulik-other']);
      await expect(page.getByRole('heading', { name: 'Trutowisko: Mating A' })).toBeVisible();
      await page.reload();
      page.on('console', msg => console.log('PAGE:', msg.text()));
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'order-user', email: 'order@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await page.getByText('Mating A').click();
      await expect.poll(() => idsIn('[data-testid="mating-hive-card"]', 'data-ulik-id')).toEqual(['ulik-b', 'ulik-hidden', 'ulik-a']);
      await expect(page.locator('[data-testid="mating-hive-card"][data-ulik-id="ulik-hidden"]')).toContainText('Ulik Hidden');
  });

  test('empty state: mating apiary without hives shows the empty message (NEW-06)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-empty-uliki', name: 'Puste Trutowisko', apiaryType: 'trutowisko', adminId: 'empty-uliki-user', order: 0, uliki: [] }],
      uliki: { 'ap-empty-uliki': [] }, hives: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'empty-uliki-user', email: 'emptyuliki@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Puste Trutowisko').click();
    await expect(page.getByText('Brak ulików w tym trutowisku.')).toBeVisible();
  });

});
