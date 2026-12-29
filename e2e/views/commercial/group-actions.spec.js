const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

const hive = (id, name, order) => ({
  id, apiaryId: 'group-apiary', name, hiveType: 'korpusowy', frameType: 'Wielkopolska',
  broodFrameType: 'Wielkopolska', broodFrameCount: 10, maxBroodFrames: 24,
  hasSuper: false, superFrameType: 'Wielkopolska 1/2', superCount: 0, superFrameCount: 0,
  maxSuperFrames: 18, nfcLink: '', queen: { hasOpalit: false, color: 'biały', number: '' },
  pollenTrap: 'brak', order, korpusy: [], usesWorkFrame: false, workFrameEnabledAt: '',
  lastWorkFrameSection: 0, lastWorkFrameCutDate: '', isActive: true
});

const hives = [hive('group-hive-a', 'Ul A', 0), hive('group-hive-b', 'Ul B', 1)];
const apiary = { id: 'group-apiary', name: 'Pasieka Grupowa', apiaryType: 'towarowe', adminId: 'group-user', order: 0, varroaMonitoringMethod: 'osyp', hives, uliki: [] };
const settings = {
  frameTypes: ['Wielkopolska'], ulikTypes: [], breedLines: [], darkMode: false, language: 'pl',
  hatchingToMatingDays: 12, maxUlikHistoryLimit: 40, enableTrutowiska: false,
  enablePasieczyskaTowarowe: true, enableQueenRearing: false, enableBreedingEvaluation: false,
  enableFeedingWintering: false, enableVarroaMonitoring: false, enablePollenTrapping: false,
  defaultGraftCount: 24, starterDurationDays: 1, isolationDay: 10, emergenceDay: 12,
  trelloApiKey: '', trelloToken: '', trelloBoardUrl: '', trelloBoardId: '', trelloListId: '',
  trelloListStarterId: '', trelloListFinisherId: '', trelloListIncubatorId: '', trelloListCompletedId: ''
};

async function openGroupActions(page) {
  await installE2ESession(page);
  await page.evaluate(({ apiary, hives, settings }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries: [apiary], hives: { [apiary.id]: hives }, notes: {}, uliki: {}, userSettings: settings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} },
      publicProfiles: [], publicProfileSlugs: []
    }));
  }, { apiary, hives, settings });
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'group-user', email: 'group@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await page.getByTestId('apiary-card').locator('h3').click();
  await page.getByTestId('commercial-hive-view-group-actions').click();
  await expect(page.getByTestId('group-actions-view')).toBeVisible();
}

test.describe('Commercial apiary group actions', { annotation: [{ type: 'openspec', description: 'openspec/specs/akcje-grupowe-pasieki/spec.md' }] }, () => {
  test('selects active hives, writes independently, and retries only a failed hive', async ({ page }) => {
    await openGroupActions(page);
    await expect(page.getByText('2 wybranych uli')).toBeVisible();
    await page.evaluate(() => {
      const state = JSON.parse(localStorage.getItem('__E2E_STATE__'));
      state.failGroupNoteHiveIds = ['group-hive-b'];
      localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
    });
    await page.getByTestId('group-action-date').fill('2026-09-10');
    await page.getByTestId('group-action-type').selectOption('package');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-a')).toContainText('zapisano');
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('błąd');
    await page.getByTestId('group-action-retry').click();
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('zapisano');
    const saved = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes);
    expect(saved['group-hive-a']).toHaveLength(1);
    expect(saved['group-hive-b']).toHaveLength(1);
    expect(saved['group-hive-a'][0].text).toContain('[BeeLog akcja ula]');
  });

  test('blocks empty selection and invalid per-hive values before writes', async ({ page }) => {
    await openGroupActions(page);
    await page.getByLabel('Ul A').click();
    await page.getByLabel('Ul B').click();
    await expect(page.getByTestId('group-action-empty-selection')).toBeVisible();
    await page.getByLabel('Ul A').click();
    await page.getByTestId('group-action-date').fill('2026-09-10');
    await page.getByTestId('group-action-type').selectOption('pollen');
    await page.getByTestId('group-value-group-hive-a').fill('0');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-action-error')).toBeVisible();
    const saved = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes);
    expect(saved).toEqual({});
  });

  test('writes per-hive pollen and frame counts with the expected note formats', async ({ page }) => {
    await openGroupActions(page);
    await page.getByTestId('group-action-date').fill('2026-09-10');

    await page.getByTestId('group-action-type').selectOption('pollen');
    await page.getByTestId('group-value-group-hive-a').fill('120');
    await page.getByTestId('group-value-group-hive-b').fill('85');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('zapisano');

    await page.getByTestId('group-action-type').selectOption('split');
    await page.getByTestId('group-value-group-hive-a').fill('3');
    await page.getByTestId('group-value-group-hive-b').fill('5');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('zapisano');

    await page.getByTestId('group-action-type').selectOption('harvest');
    await page.getByTestId('group-value-group-hive-a').fill('4');
    await page.getByTestId('group-value-group-hive-b').fill('7');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('zapisano');

    const saved = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes);
    expect(saved['group-hive-a'].map((note) => note.text)).toEqual(expect.arrayContaining([
      expect.stringContaining('[BeeLog pylek v1]'),
      expect.stringContaining('[ILOSC] Szacowana ilość: 120 g'),
      expect.stringContaining('[BeeLog akcja ula]'),
      expect.stringContaining('[RAMEK] 3'),
      expect.stringContaining('[RAMEK] 4')
    ]));
    expect(saved['group-hive-b'].map((note) => note.text)).toEqual(expect.arrayContaining([
      expect.stringContaining('[ILOSC] Szacowana ilość: 85 g'),
      expect.stringContaining('[RAMEK] 5'),
      expect.stringContaining('[RAMEK] 7')
    ]));
    expect(saved['group-hive-a'].filter((note) => note.text.includes('[BeeLog pylek v1]'))[0].pollenCollection).toBe(true);
  });

  test('validates treatment ranges and writes supported feeding and treatment notes', async ({ page }) => {
    await openGroupActions(page);
    await page.getByTestId('group-action-date').fill('2026-09-10');

    await page.getByTestId('group-action-type').selectOption('treatment');
    await page.getByLabel('Rodzaj zabiegu').selectOption('formic_acid');
    await page.getByLabel('Data do').fill('2026-09-09');
    await page.getByLabel('Ilość środka').fill('10');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-action-error')).toBeVisible();
    expect(await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes)).toEqual({});

    await page.getByLabel('Data do').fill('2026-09-12');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-a')).toContainText('zapisano');
    await page.getByTestId('group-action-type').selectOption('feeding');
    await page.getByLabel('Typ pokarmu').fill('Inwert');
    await page.getByLabel('Ilość').fill('5');
    await page.getByTestId('group-action-submit').click();
    await expect(page.getByTestId('group-result-group-hive-b')).toContainText('zapisano');

    const saved = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes);
    expect(saved['group-hive-a'].map((note) => note.text)).toEqual(expect.arrayContaining([
      expect.stringContaining('[BeeLog leczenie v1]'),
      expect.stringContaining('[BeeLog karmienie v1]'),
      expect.stringContaining('[SEZON] 2026')
    ]));
    expect(saved['group-hive-a'].filter((note) => note.text.includes('[BeeLog leczenie v1]'))[0].varroaTreatment).toBe(true);
    expect(saved['group-hive-b'].filter((note) => note.text.includes('[BeeLog karmienie v1]'))[0].tags).toContain('karmienie');
  });
});
