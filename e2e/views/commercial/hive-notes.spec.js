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
  await expect(page.locator(`text=Karta Ula: ${hiveName}`)).toBeVisible();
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
  await expect(page.locator(`text=Karta Ula: ${hiveName}`)).toBeVisible();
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
  test('commercial hive notes accept recognized speech text', async ({ page }) => {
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

    // Drugie kliknięcie kończy dyktowanie i zapisuje notatkę.
    await page.getByRole('button', { name: '⏹ Zakończ' }).click();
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
    await expect(page.locator('text=Karta Ula: Ul TODO')).toBeVisible();
    const reopenedCard = page.locator('.ui-subcard').filter({ hasText: 'Wymienić ramkę' });
    await reopenedCard.getByTestId('note-tag-todo').click();
    await expect(reopenedCard.getByTestId('note-tag-todo')).toHaveCount(0);

    await page.locator('button:has-text("← Powrót")').first().click();
    await expect(page.getByTestId('todo-view')).toBeVisible();
    await expect(page.getByTestId(`todo-item-hive:${hiveId}:todo-note-todo-1`)).toHaveCount(0);

    await page.locator('button:has-text("← Powrót")').first().click();
    await expect(page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul TODO' }).getByTestId('commercial-hive-todo-indicator')).toHaveCount(0);
  });

});
