const { test, expect } = require('@playwright/test');
const { dismissConsentIfVisible } = require('../../helpers/session');

async function boot(page) {
  await page.goto('/');
  await dismissConsentIfVisible(page);
  await page.evaluate(() => {
    window.app.ports.authStateChanged.send({ uid: 'note-tags-user', email: 'notetags@beelog.test' });
  });
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.locator('text=Twoje Pasieczyska')).toBeVisible();
}

async function bootWithStoredSettings(page, settings, headingText) {
  await page.goto('/');
  await dismissConsentIfVisible(page);
  await page.evaluate((stored) => {
    if (stored.language) localStorage.setItem('beelog_language', stored.language);
    if (stored.darkMode) localStorage.setItem('beelog_darkMode', 'true');
  }, settings);
  await page.reload();
  await dismissConsentIfVisible(page);
  await page.evaluate(() => {
    window.app.ports.authStateChanged.send({ uid: 'note-tags-user', email: 'notetags@beelog.test' });
  });
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: settings.language === 'en' ? '← Back' : '← Powrót' }).click();
  await expect(page.locator(`text=${headingText}`)).toBeVisible();
}

async function createHive(page, apiaryName, hiveName) {
  await page.getByText('+ Dodaj Pasieczysko').click();
  await page.locator('input[placeholder="Nazwa pasieczyska"]').fill(apiaryName);
  await page.locator('div[style*="position: fixed"] select').selectOption('towarowe');
  await page.getByRole('button', { name: 'Zapisz' }).click();
  await page.getByText(apiaryName).click();
  await page.getByText('+ Dodaj Nowy Ul').click();
  await page.locator('input[placeholder="np. Ul #04"]').fill(hiveName);
  await page.getByRole('button', { name: 'Zapisz' }).click();
  await page.getByText(hiveName).click();
  await expect(page.locator(`text=Karta ula: ${apiaryName}/${hiveName}`)).toBeVisible();
}

async function seedNotes(page, notes) {
  return page.evaluate((seededNotes) => {
    const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
    const apiaryId = state.apiaries[0].id;
    const hiveId = state.hives[apiaryId][0].id;
    state.notes[hiveId] = seededNotes;
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    return hiveId;
  }, notes);
}

async function reenterHive(page, hiveName) {
  await page.locator('button:has-text("← Powrót")').first().click();
  await page.getByTestId('commercial-hive-card').filter({ hasText: hiveName }).click();
  await expect(page.locator(`text=Karta ula:`)).toBeVisible();
}

function seededNote(id, text, tags) {
  const note = {
    id,
    text,
    authorId: 'note-tags-user',
    authorEmail: 'notetags@beelog.test',
    timestamp: '1.01.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: '2026-01-01',
  };
  if (tags !== undefined) {
    note.tags = tags;
  }
  return note;
}

function pickerOption(card, key) {
  return card.locator(`[data-testid="note-tag-picker-option"][data-note-tag="${key}"]`);
}

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    if (!localStorage.getItem('beelog_language')) localStorage.setItem('beelog_language', 'pl');
    localStorage.removeItem('__E2E_STATE__');
  });
});

test.describe('HiveDetailView (tagi notatek)', { annotation: [{ type: 'openspec', description: 'openspec/specs/hive-note-tagging/spec.md — Note Tag List' }] }, () => {
  test('note tags: add predefined tags to an existing note with the # picker', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka tagów', 'Ul tagowany');

    await expect(page.locator('input[placeholder="Własny tag"]')).toHaveCount(0);
    await expect(page.getByTestId('note-tag-picker-option')).toHaveCount(0);

    await page.locator('textarea[placeholder*="Wpisz notatkę"]').fill('Przegląd po karmieniu');
    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();

    const card = page.locator('.ui-subcard').filter({ hasText: 'Przegląd po karmieniu' });
    await expect(card).toBeVisible();
    await expect(card.getByTestId('note-tag-' + 'warroza')).toHaveCount(0);

    const addButton = card.getByTestId('note-add-tag-button');
    await expect(addButton).toHaveText('#');
    await addButton.click();
    await expect(addButton).toHaveAttribute('aria-expanded', 'true');
    await expect(card.getByTestId('note-tag-picker')).toBeVisible();
    await expect(card.locator('[data-testid="note-tag-picker-option"]')).toHaveCount(8);
    await expect(pickerOption(card, 'pylek')).toHaveText('Pyłek');
    await expect(pickerOption(card, 'inne')).toHaveCount(0);
    await expect(pickerOption(card, 'warroza')).toHaveText('Warroza');
    await expect(pickerOption(card, 'todo')).toHaveText('Do zrobienia');

    await pickerOption(card, 'warroza').click();
    const warrozaChip = card.getByTestId('note-tag-' + 'warroza');
    await expect(warrozaChip).toHaveText('Warroza');
    await expect(warrozaChip).toHaveCSS('background-color', 'rgb(220, 38, 38)');
    await expect(pickerOption(card, 'warroza')).toHaveCount(0);
    await expect(card.locator('[data-testid="note-tag-picker-option"]')).toHaveCount(7);

    await pickerOption(card, 'leczenie').click();
    const leczenieChip = card.getByTestId('note-tag-leczenie');
    await expect(leczenieChip).toHaveText('Leczenie');
    await expect(leczenieChip).toHaveCSS('background-color', 'rgb(37, 99, 235)');

    await card.getByTestId('note-tag-picker-close').click();
    await expect(card.getByTestId('note-tag-picker')).toHaveCount(0);
    await expect(addButton).toHaveAttribute('aria-expanded', 'false');

    await warrozaChip.click();
    await expect(card.getByTestId('note-tag-' + 'warroza')).toHaveCount(0);
    await expect(leczenieChip).toBeVisible();

    const savedTags = await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const notes = Object.values(state.notes)[0] || [];
      return notes.map((note) => note.tags);
    });
    expect(savedTags).toEqual([['leczenie']]);

    await reenterHive(page, 'Ul tagowany');
    const reloadedCard = page.locator('.ui-subcard').filter({ hasText: 'Przegląd po karmieniu' });
    await expect(reloadedCard.getByTestId('note-tag-leczenie')).toBeVisible();
    await expect(reloadedCard.getByTestId('note-tag-' + 'warroza')).toHaveCount(0);
  });

  test('note tags: all eight predefined colors, no custom tag and no inne', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka kolorów', 'Ul kolorowy');
    await seedNotes(page, [seededNote('n1', 'Notatka kolorowa', [])]);
    await reenterHive(page, 'Ul kolorowy');

    const card = page.locator('.ui-subcard').filter({ hasText: 'Notatka kolorowa' });
    await card.getByTestId('note-add-tag-button').click();

    const expectedColors = {
      warroza: 'rgb(220, 38, 38)',
      karmienie: 'rgb(22, 101, 52)',
      matka: 'rgb(186, 230, 253)',
      przeglad: 'rgb(253, 230, 138)',
      leczenie: 'rgb(37, 99, 235)',
      pylek: 'rgb(124, 58, 237)',
      todo: 'rgb(234, 88, 12)',
      pogoda: 'rgb(186, 230, 253)',
    };
    for (const key of Object.keys(expectedColors)) {
      await pickerOption(card, key).click();
      await expect(card.getByTestId(`note-tag-${key}`)).toBeVisible();
    }

    await expect(card.getByTestId('note-tag-picker')).toContainText('Wszystkie tagi dodane');
    await expect(card.locator('[data-testid="note-tag-picker-option"]')).toHaveCount(0);
    await expect(page.locator('input[placeholder="Własny tag"]')).toHaveCount(0);

    for (const [key, color] of Object.entries(expectedColors)) {
      await expect(card.getByTestId(`note-tag-${key}`)).toHaveCSS('background-color', color);
    }

    await card.getByTestId('note-tag-picker-close').click();
    await expect(card.getByTestId('note-tag-picker')).toHaveCount(0);
  });

  test('note tags: editing note text preserves tags and shows no tag editor', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka edycji', 'Ul edytowany');
    await seedNotes(page, [seededNote('n1', 'Notatka do edycji tagów', ['przeglad'])]);
    await reenterHive(page, 'Ul edytowany');

    const card = page.locator('.ui-subcard').filter({ hasText: 'Notatka do edycji tagów' });
    await expect(card.getByTestId('note-tag-przeglad')).toHaveText('Przegląd');

    await card.locator('button[title="Edytuj"]').click();
    await expect(page.locator('[data-testid="note-tag-picker"]')).toHaveCount(0);
    await expect(page.locator('input[placeholder="Własny tag"]')).toHaveCount(0);
    const editCard = page.locator('.ui-subcard:has(textarea)');
    await editCard.locator('textarea').fill('Zmieniona treść notatki');
    await editCard.getByRole('button', { name: 'Zapisz', exact: true }).click();

    const editedCard = page.locator('.ui-subcard').filter({ hasText: 'Zmieniona treść notatki' });
    await expect(editedCard.getByTestId('note-tag-przeglad')).toBeVisible();

    await editedCard.locator('button[title="Edytuj"]').click();
    await editCard.locator('textarea').fill('Treść po anulowaniu');
    await editCard.getByRole('button', { name: 'Anuluj' }).click();
    await expect(page.getByText('Zmieniona treść notatki', { exact: true })).toBeVisible();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Zmieniona treść notatki' }).getByTestId('note-tag-przeglad')).toBeVisible();
  });

  test('note tags: filter by bar, chip click removes, empty state and reset on hive change', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka filtrów', 'Ul filtrowany');
    await seedNotes(page, [
      seededNote('a', 'Notatka warrozowa', ['warroza']),
      seededNote('b', 'Notatka karmieniowa', ['karmienie']),
      seededNote('c', 'Notatka bez tagów'),
    ]);
    await reenterHive(page, 'Ul filtrowany');

    await expect(page.getByTestId('note-tag-filter-all')).toHaveAttribute('aria-pressed', 'true');

    await page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="warroza"]').click();
    await expect(page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="warroza"]')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByText('Notatka warrozowa', { exact: true })).toBeVisible();
    await expect(page.getByText('Notatka karmieniowa', { exact: true })).toBeHidden();
    await expect(page.getByText('Notatka bez tagów', { exact: true })).toBeHidden();

    await page.getByTestId('note-tag-filter-all').click();
    await expect(page.getByText('Notatka karmieniowa', { exact: true })).toBeVisible();
    await expect(page.getByText('Notatka bez tagów', { exact: true })).toBeVisible();

    await page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="warroza"]').click();
    const warrozaCard = page.locator('.ui-subcard').filter({ hasText: 'Notatka warrozowa' });
    await warrozaCard.getByTestId('note-tag-' + 'warroza').click();
    await expect(page.getByTestId('note-tag-empty')).toContainText('Brak notatek z tym tagiem');

    await page.getByTestId('note-tag-filter-clear').click();
    await expect(page.getByText('Notatka karmieniowa', { exact: true })).toBeVisible();
    await expect(page.getByText('Notatka warrozowa', { exact: true })).toBeVisible();
    await expect(warrozaCard.getByTestId('note-tag-' + 'warroza')).toHaveCount(0);

    await page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="karmienie"]').click();
    await page.locator('button:has-text("← Powrót")').first().click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.locator('input[placeholder="np. Ul #04"]').fill('Ul drugi');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul drugi' }).click();
    await expect(page.locator('text=Karta ula: Pasieka filtrów/Ul drugi')).toBeVisible();
    await expect(page.getByTestId('note-tag-filter-bar')).toBeHidden();
    await expect(page.getByText('Notatka karmieniowa', { exact: true })).toBeHidden();
  });

  test('note tags: load more keeps the active filter', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka paginacji', 'Ul z wieloma notatkami');

    const notes = [seededNote('newest', 'Najnowsza z warrozą', ['warroza'])];
    for (let i = 1; i <= 49; i += 1) {
      notes.push(seededNote(`plain-${i}`, `Zwykła notatka ${i}`, []));
    }
    notes.push(seededNote('oldest', 'Najstarsza z warrozą', ['warroza']));
    await seedNotes(page, notes);
    await reenterHive(page, 'Ul z wieloma notatkami');

    await expect(page.getByTestId('load-more-notes')).toBeVisible();
    await page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="warroza"]').click();
    await expect(page.getByText('Najnowsza z warrozą', { exact: true })).toBeVisible();
    await expect(page.getByText('Najstarsza z warrozą', { exact: true })).toBeHidden();

    await page.getByTestId('load-more-notes').click();
    await expect(page.getByText('Najstarsza z warrozą', { exact: true })).toBeVisible();
    await expect(page.getByText('Zwykła notatka 25', { exact: true })).toBeHidden();

    await page.getByTestId('note-tag-filter-all').click();
    await expect(page.getByText('Zwykła notatka 25', { exact: true })).toBeVisible();
  });

  test('note tags: legacy note without tags is editable and English labels are shown', async ({ page }) => {
    await bootWithStoredSettings(page, { language: 'en' }, 'Your Apiaries');

    await page.getByText('+ Add Apiary').click();
    await page.locator('input[placeholder="Apiary name"]').fill('English Apiary');
    await page.locator('div[style*="position: fixed"] select').selectOption('towarowe');
    await page.getByRole('button', { name: 'Save' }).click();
    await page.getByText('English Apiary').click();
    await page.getByText('+ Add New Hive').click();
    await page.locator('input[placeholder="e.g. Hive #04"]').fill('English Hive');
    await page.getByRole('button', { name: 'Save' }).click();
    await page.getByText('English Hive').click();
    await expect(page.locator('text=Hive card: English Apiary/English Hive')).toBeVisible();
    await expect(page.locator('input[placeholder="Custom tag"]')).toHaveCount(0);

    await seedNotes(page, [seededNote('legacy', 'Legacy note without tags')]);
    await page.locator('button:has-text("← Back")').first().click();
    await page.getByTestId('commercial-hive-card').filter({ hasText: 'English Hive' }).click();

    const card = page.locator('.ui-subcard').filter({ hasText: 'Legacy note without tags' });
    await expect(card).toBeVisible();
    await card.getByTestId('note-add-tag-button').click();
    await expect(pickerOption(card, 'warroza')).toHaveText('Varroa');
    await expect(pickerOption(card, 'todo')).toHaveText('To do');
    await pickerOption(card, 'warroza').click();

    await expect(card.getByTestId('note-tag-' + 'warroza')).toHaveText('Varroa');
    await expect(card.getByTestId('note-tag-' + 'warroza')).toHaveCSS('background-color', 'rgb(220, 38, 38)');
    await expect(page.locator('[data-testid="note-tag-filter-chip"][data-note-tag="warroza"]')).toHaveText('Varroa');

    await card.locator('button[title="Edit"]').click();
    await expect(page.locator('input[placeholder="Custom tag"]')).toHaveCount(0);
    const editCard = page.locator('.ui-subcard:has(textarea)');
    await editCard.getByRole('button', { name: 'Save', exact: true }).click();
    await expect(card.getByTestId('note-tag-' + 'warroza')).toBeVisible();
  });

  test('note tags: compact chips on phone layout, keyboard and dark mode', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 667 });
    await bootWithStoredSettings(page, { darkMode: true }, 'Twoje Pasieczyska');
    await expect(page.locator('html')).toHaveClass(/dark/);

    await createHive(page, 'Pasieka mobile', 'Ul mobile');
    await page.locator('textarea[placeholder*="Wpisz notatkę"]').fill('Notatka mobile z tagami');
    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();

    const card = page.locator('.ui-subcard').filter({ hasText: 'Notatka mobile z tagami' });
    const addButton = card.getByTestId('note-add-tag-button');
    const addBox = await addButton.boundingBox();
    expect(addBox).not.toBeNull();
    expect(addBox.height).toBeLessThanOrEqual(36);
    expect(addBox.x).toBeGreaterThanOrEqual(0);
    expect(addBox.x + addBox.width).toBeLessThanOrEqual(375);

    await addButton.focus();
    await page.keyboard.press('Enter');
    await expect(addButton).toHaveAttribute('aria-expanded', 'true');

    const option = pickerOption(card, 'warroza');
    const optionBox = await option.boundingBox();
    expect(optionBox).not.toBeNull();
    expect(optionBox.height).toBeLessThanOrEqual(36);
    expect(optionBox.x + optionBox.width).toBeLessThanOrEqual(375);

    await option.click();
    const chip = card.getByTestId('note-tag-' + 'warroza');
    await expect(chip).toBeVisible();
    const chipBox = await chip.boundingBox();
    expect(chipBox.height).toBeLessThanOrEqual(36);
    expect(chipBox.x + chipBox.width).toBeLessThanOrEqual(375);

    const paddings = await chip.evaluate((el) => {
      const style = getComputedStyle(el);
      return { top: style.paddingTop, left: style.paddingLeft, marginTop: style.marginTop, marginLeft: style.marginLeft };
    });
    expect(paddings.top).toBe('2px');
    expect(paddings.left).toBe('7px');
    expect(paddings.marginTop).toBe('0px');
    expect(paddings.marginLeft).toBe('0px');

    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
    expect(overflow).toBeLessThanOrEqual(0);
  });

});
