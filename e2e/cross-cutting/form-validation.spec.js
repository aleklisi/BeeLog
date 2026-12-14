const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../helpers/session');
const { openApiariesList } = require('../helpers/navigation');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('FormValidation', { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-component-standards/spec.md — Spójne role i hierarchia przycisków' }] }, () => {
  test('cancelling apiary creation discards the form and creates nothing (NEW-01)', async ({ page }) => {
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.click('text=+ Dodaj Pasieczysko');
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Odrzucona Pasieka');
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByText('Odrzucona Pasieka')).toHaveCount(0);
    await expect(page.locator('input[placeholder="Nazwa pasieczyska"]')).toHaveCount(0);
  });

  test('cancelling hive creation discards the form and creates nothing (NEW-01)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-fv', name: 'Pasieka Formularzy', apiaryType: 'towarowe', adminId: 'fv-user', order: 0, hives: [] }],
      hives: { 'ap-fv': [] }, uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'fv-user', email: 'fv@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Formularzy').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.locator('input[placeholder="np. Ul #04"]').fill('Odrzucony Ul');
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByText('Odrzucony Ul')).toHaveCount(0);
    await expect(page.locator('input[placeholder="np. Ul #04"]')).toHaveCount(0);
  });
});
