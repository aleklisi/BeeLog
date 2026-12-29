const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');
const { hive, ulik } = require('../../helpers/factories');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('ApiaryOrderingView', { annotation: [{ type: 'openspec', description: 'openspec/specs/apiary-ordering/spec.md — Reorder apiaries by drag and drop' }] }, () => {
  test('5. Dodanie 3 pasieczysk, zmiana kolejności i trwałość po odświeżeniu', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Pasieka X, Y, Z
      for (const name of ['Pasieka X', 'Pasieka Y', 'Pasieka Z']) {
        await page.click('text=+ Dodaj Pasieczysko');
        await page.fill('input[placeholder="Nazwa pasieczyska"]', name);
        await page.click('button:has-text("Zapisz")');
        await expect(page.locator(`text=${name}`)).toBeVisible();
      }

      // Przeciągnij Pasiekę X za Pasiekę Z.
      const apiaryOrder = () => page.locator('[data-testid="apiary-card"]').evaluateAll(nodes => nodes.map(node => node.getAttribute('data-apiary-id')));
      const apiaryXId = await page.locator('[data-testid="apiary-card"]', { hasText: 'Pasieka X' }).getAttribute('data-apiary-id');
      const apiaryYId = await page.locator('[data-testid="apiary-card"]', { hasText: 'Pasieka Y' }).getAttribute('data-apiary-id');
      const apiaryZ = page.locator('[data-testid="apiary-card"]', { hasText: 'Pasieka Z' });
      const apiaryTarget = apiaryZ;
      const sourceBox = await page.locator(`[data-testid="apiary-card"][data-apiary-id="${apiaryXId}"]`).boundingBox();
      const targetBox = await apiaryTarget.boundingBox();
      await page.mouse.move(sourceBox.x + sourceBox.width / 2, sourceBox.y + sourceBox.height / 2);
      await page.mouse.down();
      await page.mouse.move(targetBox.x + targetBox.width / 2, targetBox.y + targetBox.height * 0.8, { steps: 10 });
      await page.mouse.up();
      await expect.poll(apiaryOrder).toEqual([
        apiaryYId,
        await apiaryZ.getAttribute('data-apiary-id'),
        apiaryXId
      ]);

      // Odśwież stronę
      await page.reload();
      await page.waitForFunction(() => window.app && window.app.ports && window.app.ports.authStateChanged);
      await page.evaluate(() => {
        window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
      });
      await page.waitForTimeout(300);
      await expect(page.getByText('Twoje Pasieczyska')).toBeVisible();
      await expect(page.locator('text=Pasieka X')).toBeVisible();
      await expect(page.locator('text=Pasieka Y')).toBeVisible();
      await expect(page.locator('text=Pasieka Z')).toBeVisible();
      await expect.poll(apiaryOrder).toEqual([
        apiaryYId,
        await page.locator('[data-testid="apiary-card"]', { hasText: 'Pasieka Z' }).getAttribute('data-apiary-id'),
        apiaryXId
      ]);
    });

  test('drag and drop reorders apiaries persistently', async ({ page }) => {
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
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      const matingOrder = () => idsIn('[data-testid="apiary-card"]', 'data-apiary-id');
      await expect.poll(matingOrder).toEqual(['mating-a', 'mating-b']);
      await expect(page.locator('[data-testid="apiary-card"] button[title*="lewo"], [data-testid="apiary-card"] button[title*="prawo"]')).toHaveCount(0);
      await dragCardTo(page.locator('[data-testid="apiary-card"][data-apiary-id="mating-a"]'), page.locator('[data-testid="apiary-card"][data-apiary-id="mating-b"]'), true);
      await expect.poll(matingOrder).toEqual(['mating-b', 'mating-a']);
      await page.reload();
      page.on('console', msg => console.log('PAGE:', msg.text()));
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'order-user', email: 'order@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🐝 Trutowiska' }).click();
      await expect.poll(matingOrder).toEqual(['mating-b', 'mating-a']);
  });

});
