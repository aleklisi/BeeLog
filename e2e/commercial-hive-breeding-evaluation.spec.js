const { test, expect } = require('@playwright/test');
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
  const hiveHeading = page.getByRole('heading', { name: /Karta Ula: Ul Oceny/ });
  await expect(page.getByTestId('apiary-card').or(hiveHeading)).toBeVisible({ timeout: 5000 });
  if (await hiveHeading.isVisible()) return;
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Oceny/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta Ula: Ul Oceny/ })).toBeVisible();
}

async function enableGlobalBreeding(page) {
  await page.getByTestId('main-menu-toggle').click();
  await page.getByRole('button', { name: '⚙️ Ustawienia' }).click();
  await page.getByTestId('settings-section-toggle-pasieczyska').click();
  await page.getByTestId('breeding-evaluation-toggle').check();
  await page.getByRole('button', { name: 'Powrót' }).click();
}

async function enableHiveBreeding(page) {
  await page.getByTestId('hive-section-toggle-settings').click();
  await page.getByTestId('hive-breeding-evaluation-toggle').check();
  await expect(page.getByTestId('hive-breeding-evaluation-toggle')).toBeChecked();
}

test('enabling flags shows the evaluation panel and saving creates one tagged review note', async ({ page }) => {
  await init(page, [baseHive], {});
  await openHive(page);

  await expect(page.getByTestId('hive-section-toggle-evaluation')).toHaveCount(0);

  await enableGlobalBreeding(page);
  await openHive(page);
  await enableHiveBreeding(page);

  const stateAfterEnable = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
  expect(stateAfterEnable.userSettings.enableBreedingEvaluation).toBe(true);
  expect(stateAfterEnable.hives['apiary-breeding'].find(h => h.id === 'hive-breeding').breedingEvaluationEnabled).toBe(true);

  const toggle = page.getByTestId('hive-section-toggle-evaluation');
  await expect(toggle).toHaveAttribute('aria-expanded', 'false');
  await expect(page.getByTestId('breeding-evaluation-form')).toBeHidden();
  await toggle.click();
  await expect(toggle).toHaveAttribute('aria-expanded', 'true');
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

  await expect(page.getByTestId('hive-section-toggle-evaluation')).toHaveAttribute('aria-expanded', 'true');
  await expect(page.locator('body')).toContainText('[BeeLog ocena hodowlana v1]');
  await expect(page.locator('body')).toContainText('rzepak: 12 kg; akacja: 8 kg');

  const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
  expect(state.notes['hive-breeding']).toHaveLength(1);
  expect(state.notes['hive-breeding'][0].tags).toEqual([]);
  expect(state.notes['hive-breeding'][0].text).toContain('[DATA] Data przeglądu: ' + today);
  expect(state.notes['hive-breeding'][0].text).toContain('[Q17T]');

  await expect(page.getByTestId('breeding-evaluation-Q1')).toHaveValue('');
});

test('validation blocks saving and keeps entered data', async ({ page }) => {
  await init(page, [{ ...baseHive, breedingEvaluationEnabled: true }], {});
  await enableGlobalBreeding(page);
  await openHive(page);
  await page.getByTestId('hive-section-toggle-evaluation').click();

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
  await page.getByTestId('hive-section-toggle-evaluation').click();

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
  await page.getByTestId('settings-section-toggle-pasieczyska').click();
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
