const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('UlikDetailView', { annotation: [{ type: 'openspec', description: 'openspec/specs/mating-apiaries/spec.md — Automatic entry into Potentially Unmated (PNU)' }] }, () => {
  test('14. Poddanie matki nieunasiennionej z opcjonalnym opalitkiem', async ({ page }) => {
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
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Opalit');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Opalit')).toBeVisible();

      // Wejdź do trutowiska
      await page.click('text=Trutowisko Opalit');
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Opalitkowy');
      await page.click('button:has-text("Zapisz")');

      // Wejdź do szczegółów uliku
      await page.click('text=Ulik Opalitkowy');
      await expect(page.locator('text=Aktualny stan: (B) Bezmatek')).toBeVisible();
      const queenToggle = page.getByTestId('ulik-section-toggle-settings');
      await expect(page.locator('[data-testid^="ulik-section-toggle-"]')).toHaveCount(1);
      await expect(queenToggle).toHaveAttribute('aria-expanded', 'false');
      await expect(page.getByTestId('ulik-section-content-settings')).toBeHidden();
      await queenToggle.click();
      await expect(queenToggle).toHaveAttribute('aria-expanded', 'true');

      // Poddaj matkę nieunasiennioną z opalitkiem = Tak
      await page.click('text=➕ Poddano matkę nieunasiennioną (N)');
      await page.locator('div[style*="position: fixed"] select').nth(1).selectOption('Tak');
      await page.locator('div[style*="position: fixed"] select').nth(2).selectOption('Żółty');
      await page.fill('input[placeholder="np. 42"]', '123');
      await page.click('button:has-text("Zapisz")');

      await expect(page.locator('text=Aktualny stan: (N) Matka nieunasienniona')).toBeVisible();
      await expect(page.locator('text=Opalit Żółty #123')).toBeVisible();
    });

  test('11. Edytowalna lista ras i linii matek oraz wybór w uliku weselnym', async ({ page }) => {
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
      await page.getByTestId('settings-section-toggle-trutowiska').click();

      // Dodaj nową rasę/linię matek
      await page.fill('input[placeholder="Nowa rasa/linia (np. car. Galicja)"]', 'car. Testowa Linia');
      await page.click('button:has-text("Dodaj"):near(input[placeholder="Nowa rasa/linia (np. car. Galicja)"])');
      await expect(page.locator('text=car. Testowa Linia')).toBeVisible();

      // Powrót do pasieczysk
      await page.click('button:has-text("← Powrót")');

      // Dodaj Trutowisko
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Rasy');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Rasy')).toBeVisible();

      // Wejdź do trutowiska i dodaj ulik
      await page.click('text=Trutowisko Rasy');
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Wybór Rasy');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik Wybór Rasy')).toBeVisible();

      // Wejdź w ulik, zaznacz że jest matka i wybierz dodaną rasę
      await page.click('text=Ulik Wybór Rasy');
      await page.getByTestId('ulik-section-toggle-settings').click();
      await page.selectOption('select:has-text("Tak")', { value: 'true' });
      await page.selectOption('select:has-text("car. Galicja")', { value: 'car. Testowa Linia' });
      await expect(page.locator('select:has-text("car. Testowa Linia")')).toHaveValue('car. Testowa Linia');
    });

  test('13. Przenoszenie ulika weselnego z poziomu szczegółów uliku', async ({ page }) => {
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
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Src');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Src')).toBeVisible();

      // Dodaj Trutowisko 2
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Dest');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Trutowisko Dest')).toBeVisible();

      // Wejdź do Trutowisko Src i dodaj ulik
      await page.click('text=Trutowisko Src');
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Szczegóły Move');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ulik Szczegóły Move')).toBeVisible();

      // Wejdź w szczegóły uliku
      await page.click('text=Ulik Szczegóły Move');
      await expect(page.locator('text=Ulik Weselny: Ulik Szczegóły Move')).toBeVisible();

      // Kliknij przycisk zmiany pasieczyska w szczegółach uliku
      await page.getByTestId('MoveMatingHive').click();
      await expect(page.locator('text=Przenieś ulik: Ulik Szczegóły Move')).toBeVisible();

      // Wybierz docelowe trutowisko i kliknij Przenieś
      await page.selectOption('div[style*="position: fixed"] select', { label: 'Trutowisko Dest' });
      await page.getByTestId('submit-move-mating-hive').click();

      // Nie powinien wisieć na "Ładowanie uliku", powinien wrócić do listy ulików w Trutowisko Src
      await expect(page.locator('text=Trutowisko: Trutowisko Src')).toBeVisible();
      await expect(page.locator('text=Ładowanie uliku')).not.toBeVisible();

      // Powrót do listy pasieczysk i wejście do Trutowisko Dest
      await page.click('button:has-text("← Powrót")');
      await page.click('text=Trutowisko Dest');
      await expect(page.locator('text=Ulik Szczegóły Move')).toBeVisible();
    });

  test('16. Powrót z poziomu uliku weselnego po przeniesieniu na inne trutowisko i użyciu linku', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Trutowisko Źródłowe
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Źródło');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');

      // Dodaj Trutowisko Docelowe
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Trutowisko Cel');
      await page.selectOption('div[style*="position: fixed"] select', 'trutowisko');
      await page.click('button:has-text("Zapisz")');

      // Wejdź do Trutowisko Źródło i dodaj ulik
      await page.click('text=Trutowisko Źródło');
      await page.click('text=+ Dodaj Ulik Weselny');
      await page.fill('input[placeholder="np. Ulik #01"]', 'Ulik Powrót Test');
      await page.click('button:has-text("Zapisz")');

      // Przenieś ulik do Trutowisko Cel
      await page.getByTestId('MoveMatingHive').evaluate(button => button.click());
      await page.selectOption('div[style*="position: fixed"] select', { label: 'Trutowisko Cel' });
      await page.click('button:has-text("Przenieś")');

      // Wróć do listy pasieczysk i wejście do Trutowisko Cel
      await page.click('button:has-text("← Powrót")');
      await page.click('text=Trutowisko Cel');

      // Otwórz szczegóły uliku w Trutowisko Cel
      await page.click('text=Ulik Powrót Test');
      await expect(page.locator('text=Ulik Weselny: Ulik Powrót Test')).toBeVisible();

      // Kliknij przycisk "← Powrót" i sprawdź, czy wracamy do Trutowisko Cel (a nie Źródło)
      await page.click('button:has-text("← Powrót")');
      await expect(page.locator('text=Trutowisko: Trutowisko Cel')).toBeVisible();
    });

  test('17. Automatyczne przejścia (M) -> (PNU) -> (N) -> (PUNC) -> (UNC)', async ({ page }) => {
      await page.evaluate(() => {
        const uliki = [
          {
            id: 'pnu-punc-ulik',
            apiaryId: 'pnu-punc-apiary',
            name: 'Ulik PNU PUNC',
            hiveType: 'Mini plus',
            state: 'z_matecznikiem',
            hasQueen: true,
            queen: { breedLine: 'car. Galicja', hasOpalit: false, color: '', number: '' },
            expectedHatchDate: '2099-05-10',
            expectedMatingDate: '2099-05-22',
            order: 0,
            history: []
          }
        ];
        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [{
            id: 'pnu-punc-apiary',
            name: 'Trutowisko PNU PUNC',
            apiaryType: 'trutowisko',
            adminId: 'e2e-test-uid',
            order: 0,
            uliki,
            hives: []
          }],
          uliki: { 'pnu-punc-apiary': uliki },
          hives: {},
          notes: {}
        }));
      });
      await page.reload();
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });

      await openApiariesList(page);
      await page.getByText('Trutowisko PNU PUNC').click();
      await page.getByText('Ulik PNU PUNC').click();
      await expect(page.locator('text=Aktualny stan: (M) Matecznik')).toBeVisible();

      // Przejście daty wygryzienia -> automatycznie (PNU)
      await page.evaluate(() => {
        window.app.ports.todayReceived.send('2099-05-10');
      });
      await expect(page.locator('text=Aktualny stan: (PNU) Potencjalnie nieunasienniona')).toBeVisible();
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(243, 156, 18)');
      await expect(page.locator('text=(M) - Potencjalnie nieunasienniona -> (PNU)')).toBeVisible();

      // Potwierdzenie wygryzienia -> (N)
      await page.click('button:has-text("🦋 Potwierdź wygryzienie (N)")');
      await expect(page.locator('text=Aktualny stan: (N) Matka nieunasienniona')).toBeVisible();
      await expect(page.locator('text=(PNU) - Matka się wygryzła -> (N)')).toBeVisible();

      // Przejście daty unasiennienia -> automatycznie (PUNC)
      await page.evaluate(() => {
        window.app.ports.todayReceived.send('2099-05-22');
      });
      await expect(page.getByTestId('mating-hive-current-status')).toHaveText('(PUNC) Potencjalnie unasieniona czerwiąca');
      await expect(page.getByTestId('mating-hive-current-status')).toHaveCSS('background-color', 'rgb(22, 160, 133)');
      await expect(page.locator('text=(N) - Potencjalnie unasienniona czerwiąca -> (PUNC)')).toBeVisible();

      // Potwierdzenie unasiennienia -> (UNC)
      await page.click('button:has-text("👑 Potwierdź unasiennienie (UNC)")');
      await expect(page.getByTestId('mating-hive-current-status')).toHaveText('(UNC) Matka unasienniona');
      await expect(page.locator('text=(PUNC) - Matka się unasienniła (UNC) -> (UNC)')).toBeVisible();
    });

  test('18. Data podłożenia matki w uliku weselnym (modal, walidacja, oś czasu, historia)', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
    });
    await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({ status: 200, contentType: 'application/javascript', body: 'window.google = {};' }));
    await page.goto('/');
    await page.evaluate(() => {
      const uliki = [
        {
          id: 'u-intro-1',
          apiaryId: 'intro-apiary',
          name: 'Ulik Intro 1',
          hiveType: 'Mini plus',
          hasQueen: false,
          queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
          state: 'bezmatek',
          expectedHatchDate: '',
          expectedMatingDate: '',
          queenIntroducedAt: null,
          nfcLink: '',
          order: 0,
          history: []
        }
      ];
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [{
          id: 'intro-apiary',
          name: 'Trutowisko Intro',
          apiaryType: 'trutowisko',
          adminId: 'e2e-test-uid',
          order: 0,
          uliki,
          hives: []
        }],
        uliki: { 'intro-apiary': uliki },
        hives: {},
        notes: {}
      }));
    });
    await page.reload();
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      window.app.ports.todayReceived.send('2026-06-15');
    });

    await openApiariesList(page);
    await page.getByText('Trutowisko Intro').click();
    await page.getByText('Ulik Intro 1').click();

    // Przejście do (M) z ustawieniem daty podłożenia w modalu
    await page.click('text=➕ Poddano matecznik (M)');
    await expect(page.getByTestId('modal-queen-introduced-at')).toHaveValue('2026-06-15');
    await page.getByTestId('modal-queen-introduced-at').fill('2026-06-10');
    await page.locator('div[style*="position: fixed"] input[type="date"]').first().fill('2026-06-14');
    await page.click('button:has-text("Zapisz")');

    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Data podłożenia matki: 2026-06-10');
    await expect(page.getByTestId('timeline-intro-marker')).toBeVisible();

    // Walidacja daty w przyszłości
    await page.getByTestId('ulik-section-toggle-settings').click();
    await page.getByTestId('ulik-queen-introduced-at').fill('2026-06-20');
    await expect(page.getByTestId('intro-date-validation-error')).toBeVisible();

    // Szybkie ustawienie na dzisiaj
    await page.getByTestId('set-intro-today-btn').click();
    await expect(page.getByTestId('intro-date-validation-error')).toHaveCount(0);
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Data podłożenia matki: 2026-06-15');
    await expect(page.locator('text=Ustawiono datę podłożenia matki: 2026-06-15')).toBeVisible();

    // Wyczyszczenie daty
    await page.getByTestId('clear-intro-date-btn').click();
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Data podłożenia matki: brak danych');
  });

  test('cold deep link #ulik waits for sign-in and opens the mating hive (NEW-05)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-cold-ulik', name: 'Trutowisko Zimnego Linku', apiaryType: 'trutowisko', adminId: 'cold-ulik-user', order: 0, uliki: [] }],
      uliki: { 'ap-cold-ulik': [{ id: 'ulik-cold-1', apiaryId: 'ap-cold-ulik', name: 'Ulik Zimny', hiveType: 'Mini plus', hasQueen: false, queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, state: 'z_matecznikiem', expectedHatchDate: '2099-01-01', expectedMatingDate: '2099-01-13', queenIntroducedAt: null, nfcLink: '', order: 0, history: [] }] },
      hives: {}, notes: {}
    })));
    await page.evaluate(() => { window.location.hash = '#ulik/ap-cold-ulik/ulik-cold-1'; });
    await page.reload();
    await expect(page.getByTestId('public-login-button')).toBeVisible();
    await page.getByTestId('public-login-button').click();
    await page.locator('#google-signin-button').waitFor({ state: 'attached' });
    await page.evaluate(() => {
      const container = document.getElementById('google-signin-button');
      if (container && window.google?.accounts?.id) {
        window.google.accounts.id.initialize({});
        window.google.accounts.id.renderButton(container, { locale: 'pl' });
      }
    });
    await expect(page.getByTestId('google-signin-button')).toBeVisible();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cold-ulik-user', email: 'coldulik@beelog.test' }));
    await expect(page.getByText('Ulik Zimny')).toBeVisible();
    await expect(page.getByTestId('mating-hive-current-status')).toBeVisible();
  });

  test('page reload on mating hive detail falls back to the default view after sign-in (NEW-10)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-reload-ulik', name: 'Trutowisko Reload', apiaryType: 'trutowisko', adminId: 'reload-ulik-user', order: 0, uliki: [] }],
      uliki: { 'ap-reload-ulik': [{ id: 'ulik-reload-1', apiaryId: 'ap-reload-ulik', name: 'Ulik Reload', hiveType: 'Mini plus', hasQueen: false, queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, state: 'z_matecznikiem', expectedHatchDate: '2099-01-01', expectedMatingDate: '2099-01-13', queenIntroducedAt: null, nfcLink: '', order: 0, history: [] }] },
      hives: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'reload-ulik-user', email: 'reloadulik@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Trutowisko Reload').click();
    await page.getByText('Ulik Reload').click();
    await expect(page.getByTestId('mating-hive-current-status')).toBeVisible();
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'reload-ulik-user', email: 'reloadulik@beelog.test' }));
    await expect(page.getByTestId('mating-hive-current-status')).toBeHidden();
    await expect(page.getByTestId('todo-view').or(page.getByText('Twoje Pasieczyska'))).toBeVisible();
  });

});
