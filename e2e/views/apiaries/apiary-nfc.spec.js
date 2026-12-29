const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('ApiaryNfcView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-nfc-link/spec.md — Model i trwałość linku NFC pasieczyska' }] }, () => {
  test('apiary NFC link is generated, read-only, and can be copied', async ({ page }) => {
      await page.context().grantPermissions(['clipboard-read', 'clipboard-write']);
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'apiary-nfc-user', email: 'apiary-nfc@beelog.test' }));
      await openApiariesList(page);

      for (const name of ['NFC apiary one', 'NFC apiary two']) {
        await page.getByText('+ Dodaj Pasieczysko').click();
        await page.locator('input[placeholder="Nazwa pasieczyska"]').fill(name);
        await page.getByRole('button', { name: 'Zapisz' }).click();
        await expect(page.getByText(name)).toBeVisible();
      }

      await page.evaluate(() => {
        const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
        state.apiaries[0].nfcLink = 'legacy-custom-link';
        localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
      });
      await page.reload();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'apiary-nfc-user', email: 'apiary-nfc@beelog.test' }));
      await expect(page.getByText('Twoje Pasieczyska')).toBeVisible();

      const first = page.locator('[data-testid="apiary-card"]', { hasText: 'NFC apiary one' });
      await first.locator('h3').click();
      await expect(page.getByRole('heading', { name: /Pasieka: NFC apiary one/ })).toBeVisible();
      await page.getByTestId('commercial-hive-view-settings').click();
      await expect(page.getByTestId('apiary-settings-view')).toBeVisible();
      const linkInput = page.getByRole('textbox', { name: 'Link NFC pasieczyska' });
      const apiaryId = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.name === 'NFC apiary one').id);
      await expect(linkInput).toHaveValue(new RegExp(`#apiary/${apiaryId}$`));
      await expect(linkInput).toHaveAttribute('readonly', '');
      await expect(page.getByRole('button', { name: 'Wyczyść' })).toHaveCount(0);
      await expect(page.getByRole('button', { name: 'Odczytaj tag NFC' })).toHaveCount(0);
      await expect(page.getByText('Ta przeglądarka nie obsługuje Web NFC. Link możesz skopiować ręcznie.')).toBeVisible();
      await page.getByRole('button', { name: '📋 Kopiuj link do NFC' }).click();
      await expect(page.getByText('Skopiowano do schowka.')).toBeVisible();
      await expect.poll(() => page.evaluate(() => navigator.clipboard.readText())).toContain(`#apiary/${apiaryId}`);
      await page.evaluate(() => {
        window.__lastNfcWrite = '';
        window.NDEFReader = class {
          async write(message) { window.__lastNfcWrite = message.records[0].data; }
        };
        window.app.ports.webNfcSupportReceived.send(true);
      });
      await page.getByRole('button', { name: '✍️ Zapisz tag NFC' }).click();
      await expect.poll(() => page.evaluate(() => window.__lastNfcWrite)).toBe(await linkInput.inputValue());
      await page.getByRole('button', { name: 'Zapisz', exact: true }).click();
      await expect.poll(async () => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).apiaries.find(a => a.name === 'NFC apiary one').nfcLink)).toBe('legacy-custom-link');
  });

  test('apiary deep links wait for sign-in and open the owned apiary', async ({ page }) => {
      await page.evaluate(() => {
        localStorage.setItem('__E2E_STATE__', JSON.stringify({
          apiaries: [{ id: 'apiary-deep-link', name: 'Deep linked apiary', apiaryType: 'towarowe', adminId: 'deep-link-user', order: 0 }],
          hives: {}, notes: {}, queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
        }));
        window.location.hash = '#apiary/apiary-deep-link';
      });
      await page.reload();
      // Landing page shows first, click login button
      await expect(page.getByTestId('public-login-button')).toBeVisible();
      await page.getByTestId('public-login-button').click();
      // Wait for login view container and manually trigger Google button
      await page.locator('#google-signin-button').waitFor({ state: 'attached' });
      await page.evaluate(() => {
        const container = document.getElementById('google-signin-button');
        if (container && window.google?.accounts?.id) {
          window.google.accounts.id.initialize({});
          window.google.accounts.id.renderButton(container, { locale: 'pl' });
        }
      });
      await expect(page.getByTestId('google-signin-button')).toBeVisible();
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'deep-link-user', email: 'deep-link@beelog.test' }));
      await expect(page.getByRole('heading', { name: 'Pasieka: Deep linked apiary' })).toBeVisible();
      await expect(page.getByText('+ Dodaj Nowy Ul')).toBeVisible();

      await page.evaluate(() => { window.location.hash = '#apiary/missing-apiary'; });
      await expect(page.getByText('Nie znaleziono pasieczyska.')).toBeVisible();
    });

});
