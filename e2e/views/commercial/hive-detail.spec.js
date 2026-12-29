const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');
const { openApiariesList } = require('../../helpers/navigation');

const fs = require('fs');

// Aplikacja buduje „dzisiaj” z komponentów lokalnych (frontend/src/index.js),
// nie z UTC — toISOString() różni się o dobę między lokalną północą a UTC.
function localDateString(date = new Date()) {
  const pad = n => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

function localDateOffset(offsetDays) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + offsetDays);
  return localDateString(date);
}

const baseHive = {
  id: 'hive-breeding',
  apiaryId: 'apiary-breeding',
  name: 'Ul Oceny',
  hiveType: 'korpusowy',
  frameType: 'Wielkopolska',
  broodFrameType: 'Wielkopolska',
  broodFrameCount: 10,
  maxBroodFrames: 24,
  hasSuper: false,
  superFrameType: 'Wielkopolska 1/2',
  superCount: 0,
  superFrameCount: 0,
  maxSuperFrames: 18,
  nfcLink: '',
  queen: { hasOpalit: false, color: 'biały', number: '' },
  pollenTrap: 'brak',
  order: 0,
  korpusy: [{ id: 'k1', hasQueen: true, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false
};

const unflaggedHive = {
  ...baseHive,
  id: 'hive-unflagged',
  name: 'Ul Bez Oceny',
  order: 1,
  breedingEvaluationEnabled: false
};

function reviewNoteText(date) {
  return [
    '[BeeLog ocena hodowlana v1]',
    `[DATA] Data przeglądu: ${date}`,
    '[OCENA] Ocena ogólna (1–10): 3',
    '[REKOMENDACJA] Rekomendacja: Obserwować',
    '[Q1] Ile ramek czerwiu krytego znajduje się w gnieździe?: 4',
    '[UWAGI] Uwagi: —'
  ].join('\n');
}

function apiaryWith(hives) {
  return {
    id: 'apiary-breeding',
    name: 'Pasieka Oceny',
    apiaryType: 'towarowe',
    adminId: 'breeding-user',
    order: 0,
    pollenTrappingEnabled: true,
    hives,
    uliki: []
  };
}

async function init(page, hives, notes, userSettings) {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton() {} } } };'
  }));
  await page.goto('/');
  const consent = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consent.isVisible()) await consent.click();

  const apiaries = [apiaryWith(hives)];
  const today = localDateString();
  await page.evaluate(({ apiaries, hives, notes, today, userSettings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries,
      hives: { [apiaries[0].id]: hives },
      notes: notes || {},
      uliki: {},
      userSettings: userSettings || undefined,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
    window.__TODAY__ = today;
  }, { apiaries, hives, notes, today, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'breeding-user', email: 'breeding@beelog.test' }));
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Oceny');
}

async function openHive(page) {
  const hiveHeading = page.getByRole('heading', { name: /Karta ula: Pasieka Oceny\/Ul Oceny/ });
  await expect(page.getByTestId('apiary-card').or(hiveHeading)).toBeVisible({ timeout: 5000 });
  if (await hiveHeading.isVisible()) return;
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Oceny/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Oceny\/Ul Oceny/ })).toBeVisible();
}

async function enableGlobalBreeding(page) {
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
  await page.getByTestId('settings-tab-commercial-apiaries').click();
  await page.getByTestId('breeding-evaluation-toggle').check();
  await page.getByRole('button', { name: 'Powrót' }).click();
}

async function enableHiveBreeding(page) {
  await page.getByTestId('hive-detail-tab-settings').click();
  await page.getByTestId('hive-breeding-evaluation-toggle').check();
  await expect(page.getByTestId('hive-breeding-evaluation-toggle')).toBeChecked();
}

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('HiveDetailView', { annotation: [{ type: 'openspec', description: 'openspec/specs/ui-ux-hive-detail/spec.md — Formularz danych technicznych czytelny na każdym ekranie' }] }, () => {
  test('15. Generowanie linku NFC, pole readonly oraz kopiowanie', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj Pasieczysko
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka NFC');
      await page.click('button:has-text("Zapisz")');
      await page.click('text=Pasieka NFC');

      // Dodaj Ul
      await page.click('text=+ Dodaj Nowy Ul');
      await page.fill('input[placeholder="np. Ul #04"]', 'Ul NFC');
      await page.click('button:has-text("Zapisz")');
      await page.click('text=Ul NFC');
      await page.getByTestId('hive-detail-tab-settings').click();

      // Sprawdź, czy pole linku NFC jest widoczne i ma wygenerowany link zawierający #hive/
      const nfcInput = page.locator('label:has-text("Link do NFC:") + div input[readonly]');
      await expect(nfcInput).toBeVisible();
      const linkVal = await nfcInput.inputValue();
      expect(linkVal).toContain('#hive/');

      // Sprawdź przycisk kopiowania
      await page.click('button:has-text("📋 Kopiuj link do NFC")');
    });

  test('17. Edytor korpusów w ulu towarowym', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj pasieczysko towarowe
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Korpusowa');
      await page.click('button:has-text("Zapisz")');
      await page.click('text=Pasieka Korpusowa');

      // Dodaj ul
      await page.click('text=+ Dodaj Nowy Ul');
      await page.fill('input[placeholder="np. Ul #04"]', 'Ul Korpusowy');
      await page.click('button:has-text("Zapisz")');
      await page.click('text=Ul Korpusowy');

      await expect(page.locator('text=Edytor Korpusów')).toBeVisible();
      await expect(page.locator('text=Korpus #1')).toBeVisible();

      const korpusOrder = async () => page.locator('[data-korpus-id]').evaluateAll(
        nodes => nodes.map(node => node.getAttribute('data-korpus-id'))
      );
      const dragKorpusTo = async (sourceSelector, targetSelector) => {
        const sourceLocator = page.locator(sourceSelector).locator('[data-korpus-drag-handle]');
        const targetLocator = page.locator(targetSelector);
        await sourceLocator.scrollIntoViewIfNeeded();
        const source = await sourceLocator.boundingBox();
        await page.mouse.move(source.x + source.width / 2, source.y + source.height / 2);
        await page.mouse.down();
        await targetLocator.scrollIntoViewIfNeeded();
        const target = await targetLocator.boundingBox();
        await page.mouse.move(target.x + target.width / 2, target.y + target.height / 2, { steps: 8 });
        await page.mouse.up();
      };

      await expect.poll(korpusOrder).toEqual(['1']);

      // Dodanie nad wskazanym korpusem (również gdy nie jest pierwszy).
      await page.locator('[data-korpus-id="1"] button[title="Dodaj korpus nad"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '1']);

      // Dodanie pod wskazanym korpusem.
      await page.locator('[data-korpus-id="2"] button[title="Dodaj korpus pod"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '3', '1']);

      // Dodanie nad i pod korpusem ze środka stosu.
      await page.locator('[data-korpus-id="3"] button[title="Dodaj korpus nad"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '4', '3', '1']);
      await page.locator('[data-korpus-id="4"] button[title="Dodaj korpus pod"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '4', '5', '3', '1']);
      await expect(page.locator('[data-korpus-id="1"]')).toContainText('Korpus #1');

      // Dane matki i kraty pozostają przy tym samym korpusie.
      const korpus3 = page.locator('[data-korpus-id="3"]');
      await korpus3.locator('label:has-text("Matka") input[type="checkbox"]').check();
      await korpus3.locator('label:has-text("Krata") input[type="checkbox"]').check();
      await korpus3.locator('label:has-text("Folia na korpusie") input[type="checkbox"]').check();
      await korpus3.locator('label:has-text("Otwarty wylotek w korpusie") input[type="checkbox"]').check();
      await expect(korpus3.locator('label:has-text("Matka") input[type="checkbox"]')).toBeChecked();
      await expect(korpus3.locator('label:has-text("Krata") input[type="checkbox"]')).toBeChecked();
      await expect(korpus3.locator('label:has-text("Folia na korpusie") input[type="checkbox"]')).toBeChecked();
      await expect(korpus3.locator('label:has-text("Otwarty wylotek w korpusie") input[type="checkbox"]')).toBeChecked();
      await expect(korpus3).toContainText('Szczelna folia nad korpusem');
      await page.locator('button[title="Zapisz pełny stan ula jako notatkę"]').click();
      await expect(page.locator('body')).toContainText('Korpusy (od góry):');
      await expect(page.locator('body')).toContainText('Korpus #3: matka tak, krata nad korpusem tak, folia nad korpusem tak, otwarty wylotek tak');

      // Usunięcie korpusu ze środka usuwa jego ID, nie najniższy korpus.
      await page.locator('[data-korpus-id="4"] button[title="Usuń ten korpus"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '5', '3', '1']);
      await expect(page.locator('[data-korpus-id="3"] label:has-text("Matka") input[type="checkbox"]')).toBeChecked();
      await expect(page.locator('[data-korpus-id="3"] label:has-text("Krata") input[type="checkbox"]')).toBeChecked();
      await expect(page.locator('[data-korpus-id="3"] label:has-text("Folia na korpusie") input[type="checkbox"]')).toBeChecked();
      await expect(page.locator('[data-korpus-id="3"] label:has-text("Otwarty wylotek w korpusie") input[type="checkbox"]')).toBeChecked();

      // Upuszczenie w górnej strefie przesuwa korpus nad cel.
      await dragKorpusTo('[data-korpus-id="1"]', '[data-korpus-id="3"] [data-korpus-drop$="|before"]');
      await expect.poll(korpusOrder).toEqual(['2', '5', '1', '3']);
      await expect(page.locator('[data-korpus-id="1"]')).toContainText('Korpus #1');

      // Przy aktualnym zachowaniu ula upuszczenie pod korpusem z matką nie zmienia kolejności.
      await dragKorpusTo('[data-korpus-id="1"]', '[data-korpus-id="3"] [data-korpus-drop$="|after"]');
      await expect.poll(korpusOrder).toEqual(['2', '5', '1', '3']);
      await expect(page.locator('[data-korpus-id="1"]')).toContainText('Korpus #1');

      // Pozostałe usunięcia oraz blokada usunięcia ostatniego korpusu.
      await page.locator('[data-korpus-id="3"] button[title="Usuń ten korpus"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '5', '1']);
      await page.locator('[data-korpus-id="1"] button[title="Usuń ten korpus"]').click();
      await expect.poll(korpusOrder).toEqual(['2', '5']);
      await page.locator('[data-korpus-id="2"] button[title="Usuń ten korpus"]').click();
      await expect.poll(korpusOrder).toEqual(['5']);
      await expect(page.locator('[data-korpus-id="5"] button[disabled]')).toHaveCount(1);
    });

  test('6.5. Tworzenie i konfiguracja uli typu leżak i kombinowany', async ({ page }) => {
      await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
      await page.reload();
      await page.evaluate(() => {
        if (window.app && window.app.ports && window.app.ports.authStateChanged) {
          window.app.ports.authStateChanged.send({ uid: 'e2e-test-uid', email: 'e2e@beelog.test' });
        }
      });

      await openApiariesList(page);

      // Dodaj pasieczysko
      await page.click('text=+ Dodaj Pasieczysko');
      await page.fill('input[placeholder="Nazwa pasieczyska"]', 'Pasieka Leżakowa');
      await page.click('button:has-text("Zapisz")');

      await page.click('text=Pasieka Leżakowa');
      await expect(page.locator('text=Pasieka: Pasieka Leżakowa')).toBeVisible();

      // Dodaj ul leżak z nadstawką
      await page.click('text=+ Dodaj Nowy Ul');
      await page.fill('input[placeholder="np. Ul #04"]', 'Ul Leżak 1');
      await page.selectOption('select', { value: 'lezak' });
      await page.check('input#newHiveHasSuperCheck');
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ul Leżak 1')).toBeVisible();

      // Wejdź w kartę ula leżaka i sprawdź konfigurację
      await page.click('text=Ul Leżak 1');
      await expect(page.locator('text=Karta ula: Pasieka Leżakowa/Ul Leżak 1')).toBeVisible();
      await expect(page.locator('text=Konfiguracja Gniazda i Nadstawek')).toBeVisible();
      await expect(page.locator('text=Maks. pojemność: 24 ramek')).toBeVisible();
      await expect(page.locator('text=10 / 24')).toBeVisible();

      // Zwiększ liczbę ramek w gnieździe przyciskiem ➕
      await page.click('button:has-text("➕")');
      await expect(page.locator('text=11 / 24')).toBeVisible();

      // Zmniejsz liczbę ramek w gnieździe przyciskiem ➖
      await page.click('button:has-text("➖")');
      await expect(page.locator('text=10 / 24')).toBeVisible();

      // Sprawdź przełączanie pola "Czy jest nadstawka" w zakładce Ustawienia
      await page.getByTestId('hive-detail-tab-settings').click();
      await expect(page.locator('input#detailHasSuperCheck')).toBeChecked();
      await page.uncheck('input#detailHasSuperCheck');
      await expect(page.locator('input#detailHasSuperCheck')).not.toBeChecked();
      await page.getByTestId('hive-detail-tab-state').click();
      await expect(page.locator('text=Brak nadstawki')).toBeVisible();
      await page.getByTestId('hive-detail-tab-settings').click();
      await page.check('input#detailHasSuperCheck');
      await expect(page.locator('input#detailHasSuperCheck')).toBeChecked();
      await expect(page.locator('text=Typ ramki nadstawkowej')).toBeVisible();

      // Wróć do listy uli i dodaj ul kombinowany
      await page.click('button:has-text("← Powrót")');
      await page.click('text=+ Dodaj Nowy Ul');
      await page.fill('input[placeholder="np. Ul #04"]', 'Ul Kombinowany 1');
      await page.selectOption('select', { value: 'kombinowany' });
      await page.click('button:has-text("Zapisz")');
      await expect(page.locator('text=Ul Kombinowany 1')).toBeVisible();

      // Wejdź w kartę ula kombinowanego i przetestuj przyciski nadstawek
      await page.click('text=Ul Kombinowany 1');
      await expect(page.locator('text=Karta ula: Pasieka Leżakowa/Ul Kombinowany 1')).toBeVisible();
      await expect(page.locator('text=Liczba nadstawek: 1')).toBeVisible();

      // Kliknij "Dodaj nadstawkę"
      await page.click('button:has-text("➕ Dodaj nadstawkę")');
      await expect(page.locator('text=Liczba nadstawek: 2')).toBeVisible();

      // Kliknij "Zabierz nadstawkę"
      await page.click('button:has-text("➖ Zabierz nadstawkę")');
      await expect(page.locator('text=Liczba nadstawek: 1')).toBeVisible();
    });

  test('enabling flags shows the evaluation panel and saving creates one tagged review note', async ({ page }) => {
    await init(page, [baseHive], {});
    await openHive(page);

    await expect(page.getByTestId('hive-detail-tab-evaluation')).toHaveCount(0);

    await enableGlobalBreeding(page);
    await openHive(page);
    await enableHiveBreeding(page);

    const stateAfterEnable = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(stateAfterEnable.userSettings.enableBreedingEvaluation).toBe(true);
    expect(stateAfterEnable.hives['apiary-breeding'].find(h => h.id === 'hive-breeding').breedingEvaluationEnabled).toBe(true);

    const evalTab = page.getByTestId('hive-detail-tab-evaluation');
    await expect(evalTab).toHaveAttribute('aria-selected', 'false');
    await expect(page.getByTestId('breeding-evaluation-form')).toHaveCount(0);
    await evalTab.click();
    await expect(evalTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('breeding-evaluation-form')).toBeVisible();

    const today = await page.evaluate(() => window.__TODAY__);
    await expect(page.getByTestId('breeding-evaluation-date')).toHaveValue(today);
    await page.getByTestId('breeding-evaluation-Q1').fill('6');
    await page.getByTestId('breeding-evaluation-Q3').selectOption('5');
    await page.getByTestId('breeding-evaluation-Q7').selectOption('Nie');
    await page.getByTestId('breeding-evaluation-Q9a').fill('0');
    await page.getByTestId('breeding-evaluation-Q9b').fill('0');

    await page.getByTestId('breeding-evaluation-Q17-add').click();
    await page.getByTestId('breeding-evaluation-Q17-add').click();
    await page.getByTestId('breeding-evaluation-Q17-name-0').fill('rzepak');
    await page.getByTestId('breeding-evaluation-Q17-kg-0').fill('12');
    await page.getByTestId('breeding-evaluation-Q17-name-1').fill('akacja');
    await page.getByTestId('breeding-evaluation-Q17-kg-1').fill('8');
    await expect(page.getByTestId('breeding-evaluation-Q17-total')).toContainText('20');

    await page.getByTestId('breeding-evaluation-Q20-1').check();
    await page.getByTestId('breeding-evaluation-Q21a').fill('2.5');
    await page.getByTestId('breeding-evaluation-Q21b').selectOption('Test alkoholem');
    await page.getByTestId('breeding-evaluation-Q22').fill('90');
    await page.getByTestId('breeding-evaluation-score').selectOption('4');
    await page.getByTestId('breeding-evaluation-recommendation').selectOption('Zostawić matkę');
    await page.getByTestId('breeding-evaluation-notes').fill('Rodzina spokojna.');

    await page.getByTestId('breeding-evaluation-save').click();

    await expect(page.getByTestId('hive-detail-tab-evaluation')).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('hive-special-notes')).toContainText('[BeeLog ocena hodowlana v1]');
    await expect(page.getByTestId('hive-special-notes')).toContainText('rzepak: 12 kg; akacja: 8 kg');

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.notes['hive-breeding']).toHaveLength(1);
    expect(state.notes['hive-breeding'][0].tags).toEqual([]);
    expect(state.notes['hive-breeding'][0].breedingEvaluation).toBe(true);
    expect(state.notes['hive-breeding'][0].text).toContain('[DATA] Data przeglądu: ' + today);
    expect(state.notes['hive-breeding'][0].text).toContain('[Q17T]');

    await expect(page.getByTestId('breeding-evaluation-Q1')).toHaveValue('');
  });

  test('validation blocks saving and keeps entered data', async ({ page }) => {
    await init(page, [{ ...baseHive, breedingEvaluationEnabled: true }], {});
    await enableGlobalBreeding(page);
    await openHive(page);
    await page.getByTestId('hive-detail-tab-evaluation').click();

    await page.getByTestId('breeding-evaluation-Q22').fill('101');
    await page.getByTestId('breeding-evaluation-Q21a').fill('3');
    await page.getByTestId('breeding-evaluation-save').click();
    await expect(page.getByTestId('breeding-evaluation-error-Q22')).toBeVisible();
    await expect(page.getByTestId('breeding-evaluation-error-Q21b')).toBeVisible();
    await expect(page.getByTestId('breeding-evaluation-Q22')).toHaveValue('101');

    let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.notes['hive-breeding'] || []).toHaveLength(0);

    const tomorrow = localDateOffset(1);
    await page.getByTestId('breeding-evaluation-date').fill(tomorrow);
    await page.getByTestId('breeding-evaluation-save').click();
    await expect(page.getByTestId('breeding-evaluation-error-DATA')).toBeVisible();

    state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    expect(state.notes['hive-breeding'] || []).toHaveLength(0);
  });

  test('per-hive export downloads CSV and an empty range keeps the dialog open', async ({ page }) => {
    const today = localDateString();
    await init(page, [{ ...baseHive, breedingEvaluationEnabled: true }], {
      'hive-breeding': [
        { id: 'note-breeding-1', text: reviewNoteText(today), authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 0, timestampDate: today, tags: [] },
        { id: 'note-ordinary', text: 'Zwykła notatka', authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 0, timestampDate: today, tags: [] }
      ]
    }, { frameTypes: ['Wielkopolska'], enableBreedingEvaluation: true, enablePasieczyskaTowarowe: true });

    await openHive(page);
    await page.getByTestId('hive-detail-tab-evaluation').click();

    const exportButton = page.getByTestId('hive-evaluation-export');
    await exportButton.click();
    await expect(page.getByTestId('evaluation-export-dialog')).toBeVisible();
    await expect(page.getByTestId('evaluation-export-from')).toBeFocused();
    await expect(page.getByTestId('evaluation-export-from')).toHaveValue(today.slice(0, 4) + '-01-01');
    await expect(page.getByTestId('evaluation-export-to')).toHaveValue(today);

    const downloadPromise = page.waitForEvent('download');
    await page.getByTestId('evaluation-export-confirm').click();
    const download = await downloadPromise;
    expect(download.suggestedFilename()).toBe(`beelog-ocena-hodowlana-hive-breeding-${today.slice(0, 4)}-01-01-${today}.csv`);
    const csvPath = await download.path();
    const csv = fs.readFileSync(csvPath, 'utf8');
    expect(csv.startsWith('\uFEFF')).toBe(true);
    expect(csv).toContain('Data przeglądu');
    expect(csv).toContain('hive-breeding');
    expect(csv).toContain('note-breeding-1');
    expect(csv).not.toContain('note-ordinary');
    await expect(page.getByTestId('evaluation-export-dialog')).toHaveCount(0);
    await expect(exportButton).toBeFocused();

    await exportButton.click();
    await page.getByTestId('evaluation-export-from').fill('2000-01-01');
    await page.getByTestId('evaluation-export-to').fill('2000-01-02');
    await page.getByTestId('evaluation-export-confirm').click();
    await expect(page.getByTestId('evaluation-export-error')).toBeVisible();
    await expect(page.getByTestId('evaluation-export-dialog')).toBeVisible();

    await page.getByTestId('evaluation-export-from').press('Escape');
    await expect(page.getByTestId('evaluation-export-dialog')).toHaveCount(0);
    await expect(exportButton).toBeFocused();
  });

  test('settings export includes only flagged hives from commercial apiaries', async ({ page }) => {
    const today = localDateString();
    await init(page, [{ ...baseHive, breedingEvaluationEnabled: true }, unflaggedHive], {
      'hive-breeding': [
        { id: 'note-flagged', text: reviewNoteText(today), authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 0, timestampDate: today, tags: [] }
      ],
      'hive-unflagged': [
        { id: 'note-unflagged', text: reviewNoteText(today), authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 0, timestampDate: today, tags: [] }
      ]
    }, { frameTypes: ['Wielkopolska'], enableBreedingEvaluation: true, enablePasieczyskaTowarowe: true });

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
    await page.getByTestId('settings-tab-commercial-apiaries').click();
    const exportButton = page.getByTestId('breeding-evaluation-export');
    await expect(exportButton).toBeEnabled();
    await exportButton.click();
    await expect(page.getByTestId('evaluation-export-dialog')).toBeVisible();

    const downloadPromise = page.waitForEvent('download');
    await page.getByTestId('evaluation-export-confirm').click();
    const download = await downloadPromise;
    expect(download.suggestedFilename()).toBe(`beelog-ocena-hodowlana-wszystkie-ule-${today.slice(0, 4)}-01-01-${today}.csv`);
    const csv = fs.readFileSync(await download.path(), 'utf8');
    expect(csv).toContain('note-flagged');
    expect(csv).not.toContain('note-unflagged');
    await expect(page.getByTestId('evaluation-export-dialog')).toHaveCount(0);
    await expect(exportButton).toBeFocused();
  });

  test('detail tabs meet 44px touch target and wrap cleanly on mobile', async ({ page }) => {
    await init(page, [{ ...baseHive, usesWorkFrame: true, breedingEvaluationEnabled: true, varroaMonitoringEnabled: true, pollenTrap: 'powalkowy' }], {}, { frameTypes: ['Wielkopolska'], enableBreedingEvaluation: true, enableVarroaMonitoring: true, enablePasieczyskaTowarowe: true });
    await page.setViewportSize({ width: 375, height: 812 });
    await openHive(page);

    const tabBar = page.getByTestId('hive-detail-tabs');
    await expect(tabBar).toBeVisible();
    const tabButtons = tabBar.locator('button');
    await expect(tabButtons).toHaveCount(8);
    for (let i = 0; i < 8; i += 1) {
      const box = await tabButtons.nth(i).boundingBox();
      expect(box).not.toBeNull();
      expect(box.height).toBeGreaterThanOrEqual(44);
      expect(box.x + box.width).toBeLessThanOrEqual(375);
    }
    const hasOverflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
    expect(hasOverflow).toBe(false);
  });

  test('cold deep link #hive waits for sign-in and opens the hive (NEW-05)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-cold-hive', name: 'Pasieka Zimnego Linku', apiaryType: 'towarowe', adminId: 'cold-hive-user', order: 0, hives: [] }],
      hives: { 'ap-cold-hive': [{ id: 'hive-cold-1', apiaryId: 'ap-cold-hive', name: 'Ul Zimny', hiveType: 'korpusowy', frameType: 'Wielkopolska', broodFrameType: 'Wielkopolska', broodFrameCount: 10, maxBroodFrames: 24, hasSuper: false, superFrameType: '', superCount: 0, superFrameCount: 0, maxSuperFrames: 18, nfcLink: '', queen: { hasOpalit: false, color: 'biały', number: '' }, pollenTrap: 'brak', order: 0, korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '', lastWorkFrameSection: 0, lastWorkFrameCutDate: '' }] },
      uliki: {}, notes: {}
    })));
    await page.evaluate(() => { window.location.hash = '#hive/ap-cold-hive/hive-cold-1'; });
    await page.reload();
    await expect(page.getByTestId('public-login-button')).toBeVisible();
    await page.getByTestId('public-login-button').click();
    await page.locator('#google-signin-button').waitFor({ state: 'attached' });
    await page.evaluate(() => {
      const container = document.getElementById('google-signin-button');
      if (container && window.google?.accounts?.id) {
        window.google.accounts.id.initialize({});
        window.google.accounts.id.renderButton(container, { locale: 'pl' });
      }
    });
    await expect(page.getByTestId('google-signin-button')).toBeVisible();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'cold-hive-user', email: 'coldhive@beelog.test' }));
    await expect(page.locator('text=Karta ula: Pasieka Zimnego Linku/Ul Zimny')).toBeVisible();
  });

  test('page reload on hive detail preserves the hive detail route after sign-in (NEW-10)', async ({ page }) => {
    await page.evaluate(() => localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [{ id: 'ap-reload-hive', name: 'Pasieka Reload', apiaryType: 'towarowe', adminId: 'reload-hive-user', order: 0, hives: [] }],
      hives: { 'ap-reload-hive': [{ id: 'hive-reload-1', apiaryId: 'ap-reload-hive', name: 'Ul Reload', hiveType: 'korpusowy', frameType: 'Wielkopolska', broodFrameType: 'Wielkopolska', broodFrameCount: 10, maxBroodFrames: 24, hasSuper: false, superFrameType: '', superCount: 0, superFrameCount: 0, maxSuperFrames: 18, nfcLink: '', queen: { hasOpalit: false, color: 'biały', number: '' }, pollenTrap: 'brak', order: 0, korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '', lastWorkFrameSection: 0, lastWorkFrameCutDate: '' }] },
      uliki: {}, notes: {}
    })));
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'reload-hive-user', email: 'reloadhive@beelog.test' }));
    await openApiariesList(page);
    await page.getByText('Pasieka Reload').click();
    await page.getByText('Ul Reload').click();
    await expect(page.locator('text=Karta ula: Pasieka Reload/Ul Reload')).toBeVisible();
    await page.reload();
    await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'reload-hive-user', email: 'reloadhive@beelog.test' }));
    await expect(page.locator('text=Karta ula:')).toBeVisible();
    await expect(page.getByText('Ul Reload')).toBeVisible();
  });

  test.describe('Sekcja Akcje w ulu towarowym', () => {
    const today = localDateString();

    test('Sekcja Akcje widoczna z pięcioma przyciskami dla ula towarowego', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await expect(page.getByText('Szybka notatka')).toBeVisible();
      await expect(page.getByTestId('hive-action-odklad-bez-matki')).toBeVisible();
      await expect(page.getByTestId('hive-action-odklad-z-matka')).toBeVisible();
      await expect(page.getByTestId('hive-action-zsyaniec')).toBeVisible();
      await expect(page.getByTestId('hive-action-scinanie-matecznikow')).toBeVisible();
      await expect(page.getByTestId('hive-action-miodobranie')).toBeVisible();
    });

    test('Popup z liczbą ramek otwiera się dla odkładu bez matki, odkładu z matką i miodobrania', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await expect(page.getByTestId('hive-action-frame-count')).toBeVisible();
      await page.getByTestId('hive-action-cancel').click();
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();

      await page.getByTestId('hive-action-odklad-z-matka').click();
      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await page.getByTestId('hive-action-cancel').click();

      await page.getByTestId('hive-action-miodobranie').click();
      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await page.getByTestId('hive-action-cancel').click();
    });

    test('Zsyaniec i ścinanie mateczników dopisują akcje do szkicu, który zapisuje się jedną notatką', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-zsyaniec').click();
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();
      const draft = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
      await expect(draft).toHaveValue(/\[AKCJA\] Zsyaniec/);

      let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding'] || []).toHaveLength(0);

      await page.getByTestId('hive-action-scinanie-matecznikow').click();
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();
      await expect(draft).toHaveValue(/\[AKCJA\] Zsyaniec[\s\S]*\[AKCJA\] Ścinanie mateczników/);
      await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
      await expect(page.locator('body')).toContainText('[AKCJA] Zsyaniec');
      await expect(page.locator('body')).toContainText('[AKCJA] Ścinanie mateczników');

      state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding']).toHaveLength(1);
      expect(state.notes['hive-breeding'][0].text).not.toContain('[RAMEK]');
      expect(state.notes['hive-breeding'][0].tags).toEqual(['matka']);
    });

    test('Zapis z liczbą ramek tworzy notatkę z polem RAMEK i metadanymi', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await page.getByTestId('hive-action-frame-count').fill('5');
      await page.getByTestId('hive-action-save').click();

      await expect(page.getByTestId('hive-action-popup')).toBeHidden();
      const draft = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
      await expect(draft).toHaveValue(/\[AKCJA\] Odkład bez matki/);
      let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding'] || []).toHaveLength(0);
      await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
      await expect(page.locator('body')).toContainText('[AKCJA] Odkład bez matki');
      await expect(page.locator('body')).toContainText('[RAMEK] 5');
      await expect(page.locator('body')).toContainText('[DATA] ' + today);
      await expect(page.locator('body')).toContainText('[AUTOR] breeding@beelog.test');

      state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding']).toHaveLength(1);
      expect(state.notes['hive-breeding'][0].text).toContain('[BeeLog akcja ula]');
      expect(state.notes['hive-breeding'][0].text).toContain('[RAMEK] 5');
      expect(state.notes['hive-breeding'][0].text).toContain('[DATA] ' + today);
      expect(state.notes['hive-breeding'][0].authorEmail).toBe('breeding@beelog.test');
      expect(state.notes['hive-breeding'][0].tags).toEqual(['matka']);
    });

    test('Walidacja blokuje zapis przy nieprawidłowej liczbie ramek i popup pozostaje otwarty', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await page.getByTestId('hive-action-frame-count').fill('0');
      await page.getByTestId('hive-action-save').click();

      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await expect(page.getByTestId('hive-action-frame-error')).toBeVisible();

      const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding'] || []).toHaveLength(0);
    });

    test('Anulowanie i Escape zamykają popup bez tworzenia notatki', async ({ page }) => {
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await page.getByTestId('hive-action-frame-count').fill('3');
      await page.getByTestId('hive-action-cancel').click();
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();

      let state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding'] || []).toHaveLength(0);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await page.getByTestId('hive-action-frame-count').press('Escape');
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();

      state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding'] || []).toHaveLength(0);
    });

    test('Ciemny motyw nie zepsuwa sekcji Akcje ani popupu', async ({ page }) => {
      await page.addInitScript(() => {
        localStorage.setItem('beelog_darkMode', 'true');
      });
      await init(page, [baseHive], {});
      await openHive(page);

      await page.getByTestId('hive-action-odklad-bez-matki').click();
      await expect(page.getByTestId('hive-action-popup')).toBeVisible();
      await page.getByTestId('hive-action-frame-count').fill('4');
      await page.getByTestId('hive-action-save').click();
      await expect(page.getByTestId('hive-action-popup')).toBeHidden();
      await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();

      const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
      expect(state.notes['hive-breeding']).toHaveLength(1);
    });
  });

  test.describe('Zakładki Karty ula towarowego (commercial-hive-detail-tabs)', { annotation: [{ type: 'openspec', description: 'openspec/changes/karta-ula-towarowego-zakladki/specs/commercial-hive-detail-tabs/spec.md — Pasek zakładek, warunkowa dostępność, Matka, Ustawienia, placeholder pyłku, listy specjalne' }] }, () => {
    test('tab order, conditional visibility, queen vs settings separation, and pollen collection form', async ({ page }) => {
      await init(
        page,
        [{ ...baseHive, usesWorkFrame: true, varroaMonitoringEnabled: true, breedingEvaluationEnabled: true, pollenTrap: 'powalkowy' }],
        {},
        { frameTypes: ['Wielkopolska'], enableVarroaMonitoring: true, enableBreedingEvaluation: true, enablePasieczyskaTowarowe: true }
      );
      await openHive(page);

      const tabIds = await page.getByTestId('hive-detail-tabs').locator('button').evaluateAll((els) => els.map((el) => el.getAttribute('data-testid')));
      expect(tabIds).toEqual([
        'hive-detail-tab-state',
        'hive-detail-tab-queen',
        'hive-detail-tab-work-frame',
        'hive-detail-tab-varroa',
        'hive-detail-tab-varroa-treatment',
        'hive-detail-tab-evaluation',
        'hive-detail-tab-pollen',
        'hive-detail-tab-settings'
      ]);

      await expect(page.getByText('Szybka notatka')).toBeVisible();

      // Queen fields only in Queen tab
      await page.getByTestId('hive-detail-tab-queen').click();
      await expect(page.getByTestId('hive-queen-has-opalit')).toBeVisible();
      await expect(page.getByTestId('hive-function-toggles')).toHaveCount(0);

      // Pollen tab: collection form instead of the former placeholder
      await page.getByTestId('hive-detail-tab-pollen').click();
      await expect(page.getByTestId('hive-pollen-tab')).toBeVisible();
      await expect(page.getByTestId('pollen-form-date')).toBeVisible();
      await expect(page.getByTestId('pollen-form-grams')).toBeVisible();
      await expect(page.getByTestId('pollen-form-save')).toBeVisible();
      await expect(page.getByTestId('hive-pollen-placeholder')).toHaveCount(0);

      // Settings: function toggles at top before Dane Techniczne, no queen fields
      await page.getByTestId('hive-detail-tab-settings').click();
      await expect(page.getByTestId('hive-queen-has-opalit')).toHaveCount(0);
      const togglesBox = await page.getByTestId('hive-function-toggles').boundingBox();
      const techBox = await page.getByText('Dane Techniczne').first().boundingBox();
      expect(togglesBox.y).toBeLessThan(techBox.y);

      // Disabling pollen trap hides Pollen tab
      await page.getByTestId('hive-pollen-trap-select').selectOption('brak');
      await expect(page.getByTestId('hive-detail-tab-pollen')).toHaveCount(0);

      // Re-opening hive resets active tab to StateTab
      await page.getByRole('button', { name: '← Powrót' }).click();
      await page.getByTestId('commercial-hive-card').first().click();
      await expect(page.getByTestId('hive-detail-tab-state')).toHaveAttribute('aria-selected', 'true');
    });

    test('special tabs show empty state and filter legacy notes without helper field while excluding plain notes', async ({ page }) => {
      const today = localDateString();
      await init(
        page,
        [{ ...baseHive, usesWorkFrame: true, breedingEvaluationEnabled: true }],
        {
          'hive-breeding': [
            { id: 'wf-legacy', text: '[BeeLog ramka pracy v1] Wycięto sekcję 1', authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 100, timestampDate: today, tags: ['Ramka pracy'] },
            { id: 'plain-1', text: 'Zwykła notatka o ramce pracy', authorId: 'breeding-user', authorEmail: 'breeding@beelog.test', timestamp: today, timestampEpoch: 200, timestampDate: today, tags: [] }
          ]
        },
        { frameTypes: ['Wielkopolska'], enableBreedingEvaluation: true, enablePasieczyskaTowarowe: true }
      );
      await openHive(page);

      // WorkFrameTab: legacy note shown, plain note excluded
      await page.getByTestId('hive-detail-tab-work-frame').click();
      await expect(page.getByTestId('hive-special-notes')).toContainText('[BeeLog ramka pracy v1] Wycięto sekcję 1');
      await expect(page.getByTestId('hive-special-notes')).not.toContainText('Zwykła notatka o ramce pracy');

      // EvaluationTab: empty state shown
      await page.getByTestId('hive-detail-tab-evaluation').click();
      await expect(page.getByTestId('hive-special-notes-empty')).toBeVisible();
    });
  });

});
