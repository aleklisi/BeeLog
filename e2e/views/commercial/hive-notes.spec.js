const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

async function boot(page) {
  await page.goto('/');
  const consentButton = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consentButton.isVisible().catch(() => false)) {
    await consentButton.click();
  }
  await page.evaluate(() => {
    window.app.ports.authStateChanged.send({ uid: 'note-todo-user', email: 'notetodo@beelog.test' });
  });
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.locator('text=Twoje Pasieczyska')).toBeVisible();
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

async function openTodo(page) {
  await page.getByRole('button', { name: 'Menu główne' }).click();
  await page.getByTestId('menu-todo').click();
  await expect(page.getByTestId('todo-view')).toBeVisible();
}

function seededNote(id, text, tags) {
  return {
    id,
    text,
    authorId: 'note-todo-user',
    authorEmail: 'notetodo@beelog.test',
    timestamp: '1.01.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: '2026-01-01',
    tags,
  };
}

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('HiveDetailView (sekcja Notatki)', { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-ux-hive-detail/spec.md — Formularz danych technicznych czytelny na każdym ekranie' }] }, () => {
  test('dictation leaves a draft until the user saves the note', async ({ page }) => {
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
    });
    await page.goto('/');
    const consentButton = page.getByTestId('consent-necessary');
    if (await consentButton.isVisible()) await consentButton.click();
    await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
    await page.reload();
    await page.evaluate(() => {
      window.app.ports.authStateChanged.send({ uid: 'voice-test-user', email: 'voice@beelog.test' });
      window.SpeechRecognition = class {
        start() {
          const result = [{ transcript: 'notatka podyktowana' }];
          result.isFinal = true;
          this.onresult({ resultIndex: 0, results: [result] });
        }
        stop() {
          if (this.onend) this.onend();
        }
      };
    });

    await openApiariesList(page);
    await page.getByText('+ Dodaj Pasieczysko').click();
    await page.locator('input[placeholder="Nazwa pasieczyska"]').fill('Pasieka głosowa');
    await page.locator('div[style*="position: fixed"] select').selectOption('towarowe');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByText('Pasieka głosowa').click();
    await page.getByText('+ Dodaj Nowy Ul').click();
    await page.locator('input[placeholder="np. Ul #04"]').fill('Ul głosowy');
    await page.getByRole('button', { name: 'Zapisz' }).click();
    await page.getByText('Ul głosowy').click();

    await page.getByRole('button', { name: '🎤 Dyktuj' }).click();
    await expect(page.locator('textarea').first()).toHaveValue(/notatka podyktowana/);

    // Zakończenie dyktowania zostawia szkic bez zapisywania notatki.
    await page.getByRole('button', { name: '⏹ Zakończ' }).click();
    await expect(page.locator('textarea').first()).toHaveValue(/notatka podyktowana/);
    await expect(page.locator('.ui-subcard').filter({ hasText: 'notatka podyktowana' })).toHaveCount(0);

    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'notatka podyktowana' })).toBeVisible();
  });

  test('todo note marks the hive card and appears on the Todo list until the tag is removed', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka TODO', 'Ul TODO');

    const hiveId = await seedNotes(page, [seededNote('todo-1', 'Wymienić ramkę', ['todo'])]);
    await reenterHive(page, 'Ul TODO');

    const noteCard = page.locator('.ui-subcard').filter({ hasText: 'Wymienić ramkę' });
    const todoChip = noteCard.getByTestId('note-tag-todo');
    await expect(todoChip).toHaveText('Do zrobienia');
    await expect(todoChip).toHaveCSS('background-color', 'rgb(234, 88, 12)');

    await page.locator('button:has-text("← Powrót")').first().click();
    const hiveCard = page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul TODO' });
    await expect(hiveCard.getByTestId('commercial-hive-todo-indicator')).toBeVisible();
    await expect(hiveCard.getByTestId('commercial-hive-todo-indicator')).toHaveAttribute('aria-label', 'Zadanie do zrobienia');

    await openTodo(page);
    const todoItem = page.getByTestId(`todo-item-hive:${hiveId}:todo-note-todo-1`);
    await expect(todoItem).toBeVisible();
    await expect(todoItem).toContainText('Do zrobienia: Ul TODO');
    await expect(todoItem).toContainText('Notatka: Wymienić ramkę');
    await expect(todoItem).toHaveAttribute('data-severity', 'info');

    await todoItem.click();
    await expect(page.locator('text=Karta ula: Pasieka TODO/Ul TODO')).toBeVisible();
    const reopenedCard = page.locator('.ui-subcard').filter({ hasText: 'Wymienić ramkę' });
    await reopenedCard.getByTestId('note-tag-todo').click();
    await expect(reopenedCard.getByTestId('note-tag-todo')).toHaveCount(0);

    await page.locator('button:has-text("← Powrót")').first().click();
    await expect(page.getByTestId('todo-view')).toBeVisible();
    await expect(page.getByTestId(`todo-item-hive:${hiveId}:todo-note-todo-1`)).toHaveCount(0);

    await page.locator('button:has-text("← Powrót")').first().click();
    await expect(page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul TODO' }).getByTestId('commercial-hive-todo-indicator')).toHaveCount(0);
  });

  test('manual note CRUD: create, edit, delete with reload persistence', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka CRUD', 'Ul CRUD');

    // Create a manual note via the notes section
    await page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]').fill('Ręcznie dodana notatka testowa');
    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    const createdCard = page.locator('.ui-subcard').filter({ hasText: 'Ręcznie dodana notatka testowa' });
    await expect(createdCard).toBeVisible();

    // Edit the note
    await createdCard.getByRole('button', { name: 'Edytuj' }).click();
    const editingCard = page.locator('.ui-subcard').filter({ has: page.locator('textarea') });
    await editingCard.locator('textarea').fill('Zaktualizowana notatka testowa');
    await editingCard.getByRole('button', { name: 'Zapisz', exact: true }).click();
    const updatedCard = page.locator('.ui-subcard').filter({ hasText: 'Zaktualizowana notatka testowa' });
    await expect(updatedCard).toBeVisible();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Ręcznie dodana notatka testowa' })).toHaveCount(0);

    // Delete the note
    await updatedCard.getByRole('button', { name: 'Usuń' }).click();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Zaktualizowana notatka testowa' })).toHaveCount(0);

    // Reload and verify persistence (post-auth preserves the hive detail route)
    await page.reload();
    await expect(page.locator('text=Karta ula:')).toBeVisible();
    await expect(page.getByText('Ul CRUD')).toBeVisible();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Zaktualizowana notatka testowa' })).toHaveCount(0);
  });

  test('commercial hive queen configuration: color, number, opalit', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka Królowa', 'Ul Królowa');

    // Open queen tab and enable the opalite tag details
    await page.getByRole('button', { name: 'Matka' }).click();
    await page.getByTestId('hive-queen-has-opalit').selectOption('true');

    // Verify queen configuration fields are present
    await expect(page.getByTestId('hive-queen-number')).toBeVisible();
    await expect(page.getByTestId('hive-queen-color')).toBeVisible();
  });

  test('commercial hive NFC deep link routing', async ({ page }) => {
    await boot(page);
    await createHive(page, 'Pasieka NFC', 'Ul NFC');

    // Get the NFC link from hive settings
    await page.getByRole('button', { name: 'Ustawienia' }).click();
    const nfcLink = await page.locator('input[readonly]').inputValue();
    expect(nfcLink).toContain('#hive/');

    // Navigate directly to the NFC deep link
    await page.goto(nfcLink);
    await expect(page.locator('text=Karta ula: Pasieka NFC/Ul NFC')).toBeVisible();

    // Verify back navigation returns to the apiary
    await page.getByRole('button', { name: '← Powrót' }).click();
    await expect(page.getByText('Pasieka NFC')).toBeVisible();
  });
});
