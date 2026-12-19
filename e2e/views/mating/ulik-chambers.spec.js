const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('Ulik Komory Weselne', { annotation: [{ type: 'openspec', description: 'openspec/changes/komory-ulikow-weselnych/specs/komory-ulikow-weselnych/spec.md' }] }, () => {

  test('pojedyncza komora — brak paska zakładek', async ({ page }) => {
    await page.evaluate(() => {
      const uliki = [{
        id: 'chamber-single',
        apiaryId: 'chamber-apiary',
        name: 'Ulik Jedna Komora',
        hiveType: 'Mini plus',
        hasQueen: false,
        queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
        state: 'bezmatek',
        expectedHatchDate: '',
        expectedMatingDate: '',
        queenIntroducedAt: null,
        nfcLink: '',
        order: 0,
        history: [],
        chambers: [{ id: 'c-0', label: 'Komora A', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }]
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [{
          id: 'chamber-apiary',
          name: 'Trutowisko Jedna Komora',
          apiaryType: 'trutowisko',
          adminId: 'e2e-test-uid',
          order: 0,
          uliki,
          hives: []
        }],
        uliki: { 'chamber-apiary': uliki },
        hives: {}, notes: {}
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' }));

    await openApiariesList(page);
    await page.getByText('Trutowisko Jedna Komora').click();
    await page.getByText('Ulik Jedna Komora').click();

    // Pojedyncza komora — nie ma paska zakładek komór
    await expect(page.getByTestId('ulik-chamber-tabs')).toHaveCount(0);
    // Wyświetla się "Komora A" w podsumowaniu operacyjnym
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Komora: Komora A');
  });

  test('wiele komór — pasek zakładek A-D i przełączanie', async ({ page }) => {
    await page.evaluate(() => {
      const uliki = [{
        id: 'chamber-multi',
        apiaryId: 'chamber-apiary-2',
        name: 'Ulik Wielokomorowy',
        hiveType: 'Mini plus',
        hasQueen: false,
        queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
        state: 'bezmatek',
        expectedHatchDate: '',
        expectedMatingDate: '',
        queenIntroducedAt: null,
        nfcLink: '',
        order: 0,
        history: [],
        chambers: [
          { id: 'c-a', label: 'Komora A', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] },
          { id: 'c-b', label: 'Komora B', state: 'MatkaCzerwi', queen: { breedLine: 'Carnica', hasOpalit: true, color: 'czerwony', number: '7' }, expectedHatchDate: '', expectedMatingDate: '', history: [] },
          { id: 'c-c', label: 'Komora C', state: 'ZMatecznikiem', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] },
          { id: 'c-d', label: 'Komora D', state: 'PustyUlik', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }
        ]
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [{
          id: 'chamber-apiary-2',
          name: 'Trutowisko Wielokomorowe',
          apiaryType: 'trutowisko',
          adminId: 'e2e-test-uid',
          order: 0,
          uliki,
          hives: []
        }],
        uliki: { 'chamber-apiary-2': uliki },
        hives: {}, notes: {}
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' }));

    await openApiariesList(page);
    await page.getByText('Trutowisko Wielokomorowe').click();
    await page.getByText('Ulik Wielokomorowy').click();

    // Pasek zakładek komór jest widoczny
    await expect(page.getByTestId('ulik-chamber-tabs')).toBeVisible();
    await expect(page.getByTestId('ulik-chamber-tab-Komora A')).toBeVisible();
    await expect(page.getByTestId('ulik-chamber-tab-Komora B')).toBeVisible();
    await expect(page.getByTestId('ulik-chamber-tab-Komora C')).toBeVisible();
    await expect(page.getByTestId('ulik-chamber-tab-Komora D')).toBeVisible();

    // Domyślnie aktywna jest komora A
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Komora: Komora A');

    // Przełącz na komorę B — widoczny jej stan
    await page.getByTestId('ulik-chamber-tab-Komora B').click();
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Komora: Komora B');
    await expect(page.locator('text=Aktualny stan: (UNC) Matka unasienniona')).toBeVisible();

    // Przełącz na komorę C — widoczny jej stan
    await page.getByTestId('ulik-chamber-tab-Komora C').click();
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Komora: Komora C');
    await expect(page.locator('text=Aktualny stan: (M) Matecznik')).toBeVisible();

    // Przełącz na komorę D — widoczny jej stan
    await page.getByTestId('ulik-chamber-tab-Komora D').click();
    await expect(page.getByTestId('ulik-operational-summary')).toContainText('Komora: Komora D');
    await expect(page.locator('text=Aktualny stan: (P) Pusty ulik')).toBeVisible();
  });

  test('niezależne stany komór — A i B mają różne stany', async ({ page }) => {
    await page.evaluate(() => {
      const uliki = [{
        id: 'chamber-independent',
        apiaryId: 'chamber-apiary-3',
        name: 'Ulik Niezależne Stany',
        hiveType: 'Apidea',
        hasQueen: false,
        queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
        state: 'bezmatek',
        expectedHatchDate: '',
        expectedMatingDate: '',
        queenIntroducedAt: null,
        nfcLink: '',
        order: 0,
        history: [],
        chambers: [
          { id: 'c-a', label: 'Komora A', state: 'MatkaCzerwi', queen: { breedLine: 'Carnica', hasOpalit: true, color: 'czerwony', number: '1' }, expectedHatchDate: '', expectedMatingDate: '', history: [] },
          { id: 'c-b', label: 'Komora B', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }
        ]
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify({
        apiaries: [{
          id: 'chamber-apiary-3',
          name: 'Trutowisko Niezależne',
          apiaryType: 'trutowisko',
          adminId: 'e2e-test-uid',
          order: 0,
          uliki,
          hives: []
        }],
        uliki: { 'chamber-apiary-3': uliki },
        hives: {}, notes: {}
      }));
    });
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' }));

    await openApiariesList(page);
    await page.getByText('Trutowisko Niezależne').click();
    await page.getByText('Ulik Niezależne Stany').click();

    // Komora A — MatkaCzerwi
    await page.getByTestId('ulik-chamber-tab-Komora A').click();
    await expect(page.locator('text=Aktualny stan: (UNC) Matka unasienniona')).toBeVisible();

    // Komora B — Bezmatek
    await page.getByTestId('ulik-chamber-tab-Komora B').click();
    await expect(page.locator('text=Aktualny stan: (B) Bezmatek')).toBeVisible();

    // Powrót do A — stan nadal MatkaCzerwi (niezależny)
    await page.getByTestId('ulik-chamber-tab-Komora A').click();
    await expect(page.locator('text=Aktualny stan: (UNC) Matka unasienniona')).toBeVisible();
  });

});
