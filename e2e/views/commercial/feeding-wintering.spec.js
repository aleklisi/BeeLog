const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

const baseHive = {
  id: 'hive-feeding',
  apiaryId: 'apiary-feeding',
  name: 'Ul Karmiony',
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
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: false
};

const secondHive = {
  id: 'hive-feeding-2',
  apiaryId: 'apiary-feeding',
  name: 'Ul Zimowy',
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
  order: 1,
  korpusy: [{ id: 'k2', hasQueen: true, hasExcluderAbove: false, hasFoilAbove: false, hasOpenEntrance: false }],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: false
};

const apiary = {
  id: 'apiary-feeding',
  name: 'Pasieka Karmienie',
  apiaryType: 'towarowe',
  adminId: 'feeding-user',
  order: 0,
  varroaMonitoringMethod: 'osyp',
  hives: [baseHive, secondHive],
  uliki: []
};

const userSettings = {
  frameTypes: ['Wielkopolska', 'Wielkopolska 18', 'Wielkopolska 1/2', 'Warszawska zwykła', 'MiniPlus', 'Dadant'],
  ulikTypes: ['Mini plus', 'Odkład wielkopolski', 'Apidea'],
  breedLines: ['car. Galicja', 'cau. M', 'cau. KP', 'cau. Woźnica', 'car. Słowenka'],
  darkMode: false,
  language: 'pl',
  hatchingToMatingDays: 12,
  maxUlikHistoryLimit: 40,
  enableTrutowiska: true,
  enablePasieczyskaTowarowe: true,
  enableQueenRearing: false,
  enableBreedingEvaluation: false,
  enableFeedingWintering: true,
  enableVarroaMonitoring: false,
  defaultGraftCount: 24,
  starterDurationDays: 1,
  isolationDay: 10,
  emergenceDay: 12,
  trelloApiKey: '',
  trelloToken: '',
  trelloBoardUrl: '',
  trelloBoardId: '',
  trelloListId: '',
  trelloListStarterId: '',
  trelloListFinisherId: '',
  trelloListIncubatorId: '',
  trelloListCompletedId: ''
};

function seededNote(id, text, tags) {
  return {
    id,
    text,
    authorId: 'feeding-user',
    authorEmail: 'feeding@beelog.test',
    timestamp: '1.01.2026, 10:00:00',
    timestampEpoch: 1767264000000,
    timestampDate: '2026-01-01',
    tags
  };
}

async function initFeeding(page, enableFeedingWintering = true) {
  const settings = { ...userSettings, enableFeedingWintering };
  await installE2ESession(page);
  await page.evaluate(({ apiary, baseHive, secondHive, settings }) => {
    const state = {
      apiaries: [apiary],
      hives: { [apiary.id]: [baseHive, secondHive] },
      notes: {},
      uliki: {},
      userSettings: settings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} },
      publicProfiles: [],
      publicProfileSlugs: {}
    };
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
  }, { apiary, baseHive, secondHive, settings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'feeding-user', email: 'feeding@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiary) => window.app.ports.apiariesReceived.send([apiary]), apiary);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Karmienie');
}

async function openHive(page, hiveName = 'Ul Karmiony') {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Karmienie/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').filter({ hasText: hiveName }).locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Karmienie\/Ul Karmiony/ })).toBeVisible();
}

test.describe('Feeding & wintering', { annotation: [{ type: 'openspec', description: 'openspec/changes/feeding-and-wintering/specs/feeding-and-wintering/spec.md' }] }, () => {
  test('records a feeding entry and shows it in the hive feeding history', async ({ page }) => {
    await initFeeding(page);
    await openHive(page);
    await page.getByTestId('hive-detail-tab-feeding-wintering').click();
    await expect(page.getByTestId('hive-feeding-wintering-tab')).toBeVisible();

    await page.getByTestId('hive-feeding-season').fill('2026');
    await page.getByTestId('feeding-form-date').fill('2026-09-10');
    await page.getByTestId('feeding-form-type').selectOption('Syrop 3:2');
    await page.getByTestId('feeding-form-amount').fill('5');
    await page.getByTestId('feeding-form-unit').selectOption('l');
    await page.getByTestId('feeding-form-note').fill('Karmienie jesienne');
    await page.getByTestId('feeding-form-save').click();

    await expect(page.getByTestId('feeding-form-error')).toHaveCount(0);

    const historyItem = page.locator('ul').filter({ has: page.locator('text=2026-09-10 — Syrop 3:2: 5 l') });
    await expect(historyItem).toBeVisible();
    await expect(page.getByTestId('feeding-total-liters')).toContainText('5');

    const savedNote = await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      return state.notes[hiveId]?.find(n => n.text.includes('[BeeLog karmienie v1]'));
    });
    expect(savedNote).toBeTruthy();
    expect(savedNote.tags).toContain('karmienie');
    expect(savedNote.text).toContain('[DATA] 2026-09-10');
    expect(savedNote.text).toContain('[TYP] Syrop 3:2');
    expect(savedNote.text).toContain('[ILOSC] 5');
    expect(savedNote.text).toContain('[JEDNOSTKA] l');
  });

  test('module is hidden until enabled in commercial apiary settings', async ({ page }) => {
    await initFeeding(page, false);
    await openHive(page);
    await expect(page.getByTestId('hive-detail-tab-feeding-wintering')).toHaveCount(0);

    await page.getByTestId('main-menu-toggle').click();
    await page.getByRole('navigation', { name: 'Nawigacja główna' }).getByRole('button', { name: /Ustawienia/ }).click();
    await page.getByTestId('settings-tab-commercial-apiaries').click();
    const toggle = page.getByTestId('feeding-wintering-toggle');
    await expect(toggle).not.toBeChecked();
    await toggle.check();
    await expect(toggle).toBeChecked();

    const savedSettings = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).userSettings);
    expect(savedSettings.enableFeedingWintering).toBe(true);
  });

  test('rejects invalid feeding amount and does not write a note', async ({ page }) => {
    await initFeeding(page);
    await openHive(page);
    await page.getByTestId('hive-detail-tab-feeding-wintering').click();

    await page.getByTestId('feeding-form-date').fill('2026-09-10');
    await page.getByTestId('feeding-form-type').selectOption('Syrop 3:2');
    await page.getByTestId('feeding-form-amount').fill('0');
    await page.getByTestId('feeding-form-unit').selectOption('l');
    await page.getByTestId('feeding-form-save').click();

    await expect(page.getByTestId('feeding-form-error')).toContainText('większą od zero');
    await expect(page.locator('text=2026-09-10 — Syrop 3:2: 0 l')).toHaveCount(0);
  });

  test('records wintering status and offers optional deactivation', async ({ page }) => {
    await initFeeding(page);

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      state.notes[hiveId] = [{
        id: 'wintering-loss-note',
        text: '[BeeLog zimowla v1]\n[DATA] 2026-03-18\n[SEZON] 2025/2026\n[STATUS] strata_zimowa\n[SILA] 2\n[OBLOT] 2026-03-15\n[PRZYCZYNA] głód\n[UWAGI] Brak zapasów pokarmu',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '1.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-01',
        tags: []
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });

    await openHive(page);
    await page.getByTestId('hive-detail-tab-feeding-wintering').click();
    await expect(page.getByTestId('hive-feeding-wintering-tab')).toBeVisible();

    await expect(page.getByTestId('wintering-loss-hint')).toBeVisible();
    await expect(page.getByTestId('mark-hive-inactive')).toBeVisible();

    const historyItem = page.locator('ul').filter({ has: page.locator('text=Strata zimowa') });
    await expect(historyItem).toBeVisible();
  });

  test('saves a new wintering entry without validation errors', async ({ page }) => {
    await initFeeding(page);
    await openHive(page);
    await page.getByTestId('hive-detail-tab-feeding-wintering').click();

    await page.getByTestId('wintering-form-date').fill('2026-03-18');
    await page.getByTestId('wintering-form-status').selectOption('przezimowala');
    await page.getByTestId('wintering-form-strength').fill('4');
    await page.getByTestId('wintering-form-oblot').fill('2026-03-15');
    await page.getByTestId('wintering-form-przyczyna').selectOption('');
    await page.getByTestId('wintering-form-note').fill('Łagodny start wiosenny');
    await page.getByTestId('wintering-form-save').click();

    await expect(page.getByTestId('wintering-form-error')).toHaveCount(0);

    await page.waitForTimeout(500);

    const historyItem = page.locator('ul').filter({ has: page.locator('text=Przezimowała') });
    await expect(historyItem).toBeVisible();
    const savedNote = await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      return state.notes[hiveId]?.find(n => n.text.includes('[BeeLog zimowla v1]'));
    });
    expect(savedNote.text).toContain('[SEZON] 2025/2026');
  });

  test('plain note with karmienie tag is not parsed as structured feeding record', async ({ page }) => {
    await initFeeding(page);

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      state.notes[hiveId] = [{
        id: 'legacy-note',
        text: 'Zwykła notatka o karmieniu',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '1.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-01',
        tags: ['karmienie']
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
      return hiveId;
    });

    await openHive(page);
    await page.getByTestId('hive-detail-tab-feeding-wintering').click();

    await expect(page.locator('text=Zwykła notatka o karmieniu')).toBeVisible();
    await expect(page.locator('text=2026-09-10 — Syrop 3:2: 5 l')).toHaveCount(0);
  });

  test('apiary summary shows per-hive feeding totals and wintering stats', async ({ page }) => {
    await initFeeding(page);

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      state.notes[hiveId] = [{
        id: 'feeding-note-1',
        text: '[BeeLog karmienie v1]\n[DATA] 2026-09-10\n[TYP] Syrop 3:2\n[ILOSC] 5\n[JEDNOSTKA] l\n[SEZON] 2026\n[UWAGI] jesień',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '1.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-01',
        tags: ['karmienie']
      }, {
        id: 'feeding-note-2',
        text: '[BeeLog karmienie v1]\n[DATA] 2026-09-15\n[TYP] Ciasto\n[ILOSC] 2\n[JEDNOSTKA] kg\n[SEZON] 2026\n[UWAGI] ciasto',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '2.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-02',
        tags: ['karmienie']
      }, {
        id: 'wintering-note-1',
        text: '[BeeLog zimowla v1]\n[DATA] 2026-03-18\n[SEZON] 2025/2026\n[STATUS] przezimowala\n[SILA] 4\n[OBLOT] 2026-03-15\n[PRZYCZYNA]\n[UWAGI]',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '3.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-03',
        tags: []
      }];
      const hiveId2 = state.hives[state.apiaries[0].id][1].id;
      state.notes[hiveId2] = [{
        id: 'wintering-note-2',
        text: '[BeeLog zimowla v1]\n[DATA] 2026-03-10\n[SEZON] 2025/2026\n[STATUS] strata_zimowa\n[SILA]\n[OBLOT]\n[PRZYCZYNA] głód\n[UWAGI]',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '4.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-04',
        tags: []
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });

    await page.getByTestId('apiary-card').locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Karmienie/ })).toBeVisible();
    await page.getByTestId('commercial-hive-view-feeding-wintering').click();
    await expect(page.getByTestId('feeding-wintering-apiary-view')).toBeVisible();

    await expect(page.getByTestId('feeding-wintering-table-wrap')).toBeVisible();
    await expect(page.locator('text=Ul Karmiony')).toBeVisible();
    await expect(page.locator('text=Ul Zimowy')).toBeVisible();

    await expect(page.locator('text=Przeżyło').locator('..')).toBeVisible();
    await expect(page.locator('text=Strata zimowa').locator('..')).toBeVisible();
  });

  test('exports apiary summary to CSV', async ({ page }) => {
    const downloadPromise = page.waitForEvent('download');
    await initFeeding(page);

    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      const hiveId = state.hives[state.apiaries[0].id][0].id;
      state.notes[hiveId] = [{
        id: 'feeding-note-1',
        text: '[BeeLog karmienie v1]\n[DATA] 2026-09-10\n[TYP] Syrop 3:2\n[ILOSC] 5\n[JEDNOSTKA] l\n[SEZON] 2026\n[UWAGI] jesień',
        authorId: 'feeding-user',
        authorEmail: 'feeding@beelog.test',
        timestamp: '1.01.2026, 10:00:00',
        timestampEpoch: 1767264000000,
        timestampDate: '2026-01-01',
        tags: ['karmienie']
      }];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });

    await page.getByTestId('apiary-card').locator('h3').click();
    await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Karmienie/ })).toBeVisible();
    await page.getByTestId('commercial-hive-view-feeding-wintering').click();
    await expect(page.getByTestId('feeding-wintering-apiary-view')).toBeVisible();

    await page.getByTestId('feeding-wintering-export-csv').click();
    const download = await downloadPromise;
    expect(download.suggestedFilename()).toBe('karmienie-zimowla.csv');
  });
});
