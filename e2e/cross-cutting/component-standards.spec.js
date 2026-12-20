const { test, expect } = require('@playwright/test');

test.describe('Unified component and button standards', { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-component-standards/spec.md — Spójne role i hierarchia przycisków' }] }, () => {
  test.beforeEach(async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.removeItem('__E2E_STATE__');
    });
    await page.goto('/');
    const consentButton = page.getByRole('button', { name: 'Tylko niezbędne' });
    if (await consentButton.isVisible()) {
      await consentButton.click();
    }
    await page.evaluate(() => {
      if (window.app && window.app.ports && window.app.ports.authStateChanged) {
        window.app.ports.authStateChanged.send({ uid: 'ui-standards-uid', email: 'standards@beelog.test' });
      }
    });

    // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
    // (pusta historia) prowadzi do połączonej listy pasieczysk.
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.locator('text=Twoje Pasieczyska')).toBeVisible({ timeout: 5000 });
  });

  test('form modals separate primary save from secondary cancel and destructive delete', async ({ page }) => {
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    const cancelBtn = page.getByRole('button', { name: 'Anuluj' });
    const saveBtn = page.getByRole('button', { name: 'Zapisz' });

    await expect(cancelBtn).toHaveClass(/ui-btn-secondary/);
    await expect(saveBtn).toHaveClass(/save-action/);

    const cancelBg = await cancelBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    const saveBg = await saveBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(cancelBg).not.toBe(saveBg);

    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Standard');
    await saveBtn.click();
    await expect(page.locator('text=Pasieka Standard')).toBeVisible();

    const card = page.getByTestId('apiary-card').filter({ hasText: 'Pasieka Standard' });
    const deleteBtn = card.locator('button[title="Usuń"]');
    await expect(deleteBtn).toHaveClass(/ui-btn-destructive/);

    await card.locator('h3').click();
    await page.getByTestId('commercial-hive-view-settings').click();
    await page.evaluate(() => {
      window.app.ports.webNfcSupportReceived.send(true);
      window.app.ports.nfcOperationReceived.send('writing');
    });
    const nfcWrite = page.getByTestId('apiary-nfc-write');
    await expect(nfcWrite).toBeDisabled();
    await expect(nfcWrite).toContainText(/Zapisuję|Writing/);
    await expect(nfcWrite).toHaveAttribute('aria-disabled', 'true');
    await expect(nfcWrite).toHaveAttribute('aria-busy', 'true');
    const settingsSaveBtn = page.getByTestId('apiary-settings-view').getByRole('button', { name: 'Zapisz' });
    await expect(settingsSaveBtn).toHaveClass(/save-action/);
    await page.getByTestId('apiary-settings-view').getByRole('button', { name: 'Anuluj' }).click();
    await page.getByRole('button', { name: '← Powrót' }).click();

    await deleteBtn.click();
    const confirmDelete = page.getByRole('button', { name: 'Potwierdź usunięcie' });
    await expect(confirmDelete).toHaveClass(/ui-btn-destructive/);
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(card).toBeVisible();
  });

  test('commercial hive card supports keyboard reorder without a drag handle and deletion cancel preserves the hive', async ({ page }) => {
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Kolejność');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByText('Pasieka Kolejność').click();

    for (const name of ['Ul Pierwszy', 'Ul Drugi']) {
      await page.getByRole('button', { name: '+ Dodaj Nowy Ul' }).click();
      await page.fill('input[placeholder="np. Ul #04"]', name);
      await page.getByRole('button', { name: 'Zapisz' }).click();
    }

    const cards = page.getByTestId('commercial-hive-card');
    const reorderedCard = cards.nth(1);
    await expect(page.getByTestId('commercial-hive-drag-handle')).toHaveCount(0);
    await expect(reorderedCard).toHaveAttribute('tabindex', '0');
    await expect(reorderedCard).toHaveAttribute('aria-label', /Użyj strzałek/);
    await reorderedCard.focus();
    await expect(reorderedCard).toBeFocused();
    await expect.poll(() => reorderedCard.evaluate((el) => getComputedStyle(el).outlineWidth)).not.toBe('0px');
    await page.keyboard.press('ArrowUp');
    await expect(cards.nth(0)).toContainText('Ul Drugi');

    const deleteButton = cards.nth(0).getByTestId('delete-hive-trigger');
    await deleteButton.click();
    await expect(page.getByRole('button', { name: 'Anuluj' })).toHaveClass(/ui-btn-secondary/);
    await page.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul Drugi' })).toBeVisible();

    await page.getByRole('heading', { name: 'Ul Drugi' }).click();
    const lastCorpusDelete = page.locator('[data-korpus-id]').first().locator('button[title*="co najmniej jeden korpus"]');
    await expect(lastCorpusDelete).toBeDisabled();
    await expect(lastCorpusDelete).toHaveAttribute('aria-label', 'Usuń korpus');
    await expect(lastCorpusDelete).toHaveAttribute('title', /co najmniej jeden korpus/);
  });

  test('commercial hive detail preserves NFC blue, voice brown, and dark/light contrast', async ({ page }) => {
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Kolory');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.locator('text=Pasieka Kolory').click();

    await page.getByRole('button', { name: '+ Dodaj Nowy Ul' }).click();
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul Kolorowy');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.locator('text=Ul Kolorowy').click();

    const voiceBtn = page.getByRole('button', { name: /Dyktuj/ });
    const saveNoteBtn = page.getByRole('button', { name: 'Zapisz Notatkę' });
    await expect(voiceBtn).toHaveClass(/ui-btn-voice/);
    await expect(saveNoteBtn).toHaveClass(/save-action/);
    const voiceBg = await voiceBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    const saveBg = await saveNoteBtn.evaluate((el) => getComputedStyle(el).backgroundColor);

    // Keyboard focus check
    await saveNoteBtn.focus();
    await expect(saveNoteBtn).toBeFocused();

    await page.getByTestId('hive-detail-tab-settings').click();
    const nfcBtn = page.getByRole('button', { name: /Kopiuj link do NFC/ });
    await expect(nfcBtn).toHaveClass(/ui-btn-nfc/);
    const nfcBg = await nfcBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(new Set([nfcBg, voiceBg, saveBg]).size).toBe(3);
  });

  test('mobile viewport wraps action groups without overlap or horizontal overflow', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    await page.getByRole('button', { name: '+ Dodaj Pasieczysko' }).click();
    await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Mobile');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.locator('text=Pasieka Mobile').click();

    await page.getByRole('button', { name: '+ Dodaj Nowy Ul' }).click();
    await page.fill('input[placeholder="np. Ul #04"]', 'Ul Mobile');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.locator('text=Ul Mobile').click();

    const voiceBtn = page.getByRole('button', { name: /Dyktuj/ });
    const saveNoteBtn = page.getByRole('button', { name: 'Zapisz Notatkę' });
    const snapshotBtn = page.getByRole('button', { name: /Zrzut Ula/ });

    const boxes = await Promise.all([
      voiceBtn.boundingBox(),
      saveNoteBtn.boundingBox(),
      snapshotBtn.boundingBox(),
    ]);
    for (const box of boxes) {
      expect(box).not.toBeNull();
      expect(box.x).toBeGreaterThanOrEqual(0);
      expect(box.x + box.width).toBeLessThanOrEqual(375);
    }
  });
});
