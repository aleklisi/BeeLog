const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');
const { hive, ulik } = require('../../helpers/factories');

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('HiveListView', { annotation: [{ type: 'openspec', description: 'openspec/specs/hives/spec.md — Voice Dictation for Commercial Hive Notes' }] }, () => {
  test('6. W pasieczysku: Dodanie, edycja, usunięcie ula oraz test kolejności 3 uli', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj pasieczysko do testu uli
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Ulowa');
      await page.click('button:has-text("Zapisz")');

      // Wejdź do pasieki
      await page.click('text=Pasieka Ulowa');
      await expect(page.locator('text=Pasieka: Pasieka Ulowa')).toBeVisible();

      // Dodaj Ul 1
      await page.click('text=+ Dodaj Nowy Ul');
      await page.fill('input[placeholder="np. Ul #04"]', 'Ul 1');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ul 1')).toBeVisible();

      // Dodaj Ul 2 i Ul 3
      for (const hiveName of ['Ul 2', 'Ul 3']) {
        await page.click('text=+ Dodaj Nowy Ul');
        await page.fill('input[placeholder="np. Ul #04"]', hiveName);
        await page.click('button:has-text("Zapisz")');
        await expect(page.locator(`text=${hiveName}`)).toBeVisible();
      }

      // Przeciągnij Ul 2 przed Ul 1.
      const hiveOrder = () => page.locator('[data-testid="commercial-hive-card"]').evaluateAll(nodes => nodes.map(node => node.getAttribute('data-hive-id')));
      const hive1Id = await page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul 1' }).getAttribute('data-hive-id');
      const hive1Card = page.locator(`[data-testid="commercial-hive-card"][data-hive-id="${hive1Id}"]`);
      const hive1Box = await hive1Card.boundingBox();
      await page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul 2' }).dragTo(hive1Card, { targetPosition: { x: hive1Box.width / 2, y: hive1Box.height * 0.2 } });
      await expect.poll(hiveOrder).toEqual([
        await page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul 2' }).getAttribute('data-hive-id'),
        hive1Id,
        await page.locator('[data-testid="commercial-hive-card"]', { hasText: 'Ul 3' }).getAttribute('data-hive-id')
      ]);

      // Edytuj Ul 1 (kliknij w kafelek ula, aby wejść w kartę ula)
      await page.click('text=Ul 1');
      await expect(page.locator('text=Karta ula: Pasieka Ulowa/Ul 1')).toBeVisible();
      const stateTab = page.getByTestId('hive-detail-tab-state');
      const settingsTab = page.getByTestId('hive-detail-tab-settings');
      await expect(page.locator('[data-testid^="hive-section-toggle-"]')).toHaveCount(0);
      await expect(stateTab).toHaveAttribute('aria-selected', 'true');
      await expect(settingsTab).toHaveAttribute('aria-selected', 'false');
      await expect(page.locator('div:has-text("Dane Techniczne") input[type="text"]')).toHaveCount(0);
      expect(await settingsTab.evaluate(button => button.getBoundingClientRect().height)).toBeGreaterThanOrEqual(44);
      await settingsTab.click();
      await expect(settingsTab).toHaveAttribute('aria-selected', 'true');
      await expect(page.locator('div:has-text("Dane Techniczne") input[type="text"]').first()).toBeVisible();
      await stateTab.focus();
      await stateTab.press('Space');
      await expect(stateTab).toHaveAttribute('aria-selected', 'true');
      await settingsTab.focus();
      await settingsTab.press('Enter');
      await expect(settingsTab).toHaveAttribute('aria-selected', 'true');
      await page.evaluate(() => {
        window.__hiveUpdates = [];
        window.app.ports.jsUpdateHive.subscribe(value => window.__hiveUpdates.push(value));
      });
      await page.fill('div:has-text("Dane Techniczne") input[type="text"]', 'Ul 1 Edytowany');
      await expect.poll(() => page.evaluate(() => window.__hiveUpdates.length)).toBeGreaterThan(0);
      const updateCount = await page.evaluate(() => window.__hiveUpdates.length);
      await stateTab.click();
      await settingsTab.click();
      await expect(page.locator('div:has-text("Dane Techniczne") input[type="text"]').first()).toHaveValue('Ul 1 Edytowany');
      expect(await page.evaluate(() => window.__hiveUpdates.length)).toBe(updateCount);
      await page.click('text=← Powrót');
      await expect(page.locator('text=Ul 1 Edytowany')).toBeVisible();
      await page.click('text=Ul 2');
      await expect(page.locator('text=Karta ula: Pasieka Ulowa/Ul 2')).toBeVisible();
      await expect(page.getByTestId('hive-detail-tab-state')).toHaveAttribute('aria-selected', 'true');
      await page.click('text=← Powrót');

      // Usuń Ul 3
      await page.locator('h3', { hasText: 'Ul 3' }).evaluate(node => {
        const card = node.parentElement;
        const delBtn = card.querySelector('[data-testid="delete-hive-trigger"]');
        if (delBtn) delBtn.click();
      });
      await page.getByTestId('confirm-delete-hive').click();
      await expect(page.locator('h3:has-text("Ul 3")')).not.toBeVisible();
    });

  test('drag and drop reorders commercial hives persistently', async ({ page }) => {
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
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await page.getByText('Commercial A').click();
      const hiveOrder = () => idsIn('[data-testid="commercial-hive-card"]', 'data-hive-id');
      await expect.poll(hiveOrder).toEqual(['hive-a', 'hive-b', 'hive-c']);
      await expect(page.locator('[data-testid="commercial-hive-card"] button[title*="górę"], [data-testid="commercial-hive-card"] button[title*="dół"]')).toHaveCount(0);
      await dragCardTo(page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-a"]'), page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-b"]'), true);
      await expect.poll(hiveOrder).toEqual(['hive-b', 'hive-a', 'hive-c']);
      await dragCardTo(page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-a"]'), page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-c"]'), true);
      await expect.poll(hiveOrder).toEqual(['hive-b', 'hive-c', 'hive-a']);
      await expect.poll(() => page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).hives['commercial-b'].map(item => item.id))).toEqual(['hive-other']);
      await expect(page.getByRole('heading', { name: 'Pasieka: Commercial A' })).toBeVisible();
      await page.reload();
      page.on('console', msg => console.log('PAGE:', msg.text()));
      await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'order-user', email: 'order@beelog.test' }));
      await page.getByTestId('main-menu-toggle').click();
      await page.getByRole('button', { name: '🏢 Pasieczyska towarowe' }).click();
      await page.getByText('Commercial A').click();
      await expect.poll(hiveOrder).toEqual(['hive-b', 'hive-c', 'hive-a']);
  });

  test('empty state: apiary without hives shows the empty message (NEW-06)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-empty-hives', name: 'Pusta Pasieka', apiaryType: 'towarowe', adminId: 'empty-hives-user', order: 0, hives: [] }],
      hives: { 'ap-empty-hives': [] }, uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'empty-hives-user', email: 'emptyhives@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pusta Pasieka').click();
    await expect(page.getByText('Brak uli')).toBeVisible();
  });

});
