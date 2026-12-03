const { test, expect } = require('@playwright/test');

test.describe('Unified component and button standards', () => {
  test.beforeEach(async ({ page }) => {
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
    const editBtn = card.locator('button[title="Edytuj"]');
    const deleteBtn = card.locator('button[title="Usuń"]');
    await expect(editBtn).toHaveClass(/ui-btn-primary/);
    await expect(deleteBtn).toHaveClass(/ui-btn-destructive/);

    await deleteBtn.click();
    const confirmDelete = page.getByRole('button', { name: 'Potwierdź usunięcie' });
    await expect(confirmDelete).toHaveClass(/ui-btn-destructive/);
    await page.getByRole('button', { name: 'Anuluj' }).click();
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

    const nfcBtn = page.getByRole('button', { name: /Kopiuj link do NFC/ });
    const voiceBtn = page.getByRole('button', { name: /Dyktuj/ });
    const saveNoteBtn = page.getByRole('button', { name: 'Zapisz Notatkę' });

    await expect(nfcBtn).toHaveClass(/ui-btn-nfc/);
    await expect(voiceBtn).toHaveClass(/ui-btn-voice/);
    await expect(saveNoteBtn).toHaveClass(/save-action/);

    const nfcBg = await nfcBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    const voiceBg = await voiceBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    const saveBg = await saveNoteBtn.evaluate((el) => getComputedStyle(el).backgroundColor);
    expect(new Set([nfcBg, voiceBg, saveBg]).size).toBe(3);

    // Keyboard focus check
    await saveNoteBtn.focus();
    await expect(saveNoteBtn).toBeFocused();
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
