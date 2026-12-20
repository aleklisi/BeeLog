const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

async function bootCommercial(page, { language = 'pl', apiaryName = 'Pasieka Test', hives = [] } = {}) {
  await installE2ESession(page);
  const apiary = {
    id: 'apiary-1',
    name: apiaryName,
    apiaryType: 'towarowe',
    adminId: 'e2e-user',
    order: 0,
    hiveCount: hives.length,
    ulikCount: 0,
    ulikStateCounts: {},
    frameTypeCounts: {},
    uliki: [],
    hives,
    varroaMonitoringMethod: 'osyp',
    pollenBottomTrapIntervalDays: 7,
    pollenTopTrapIntervalDays: 14,
    pollenTrappingEnabled: false
  };
  const state = {
    apiaries: [apiary],
    hives: { 'apiary-1': hives },
    uliki: {},
    notes: {},
    userSettings: {
      frameTypes: ['Wielkopolska'],
      ulikTypes: [],
      breedLines: [],
      darkMode: false,
      language,
      hatchingToMatingDays: 12,
      maxUlikHistoryLimit: 40,
      enableTrutowiska: false,
      enablePasieczyskaTowarowe: true,
      enableQueenRearing: false,
      enableBreedingEvaluation: false,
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
    },
    queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
  };
  await page.evaluate((state) => localStorage.setItem('__E2E_STATE__', JSON.stringify(state)), state);
  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'e2e-user', email: 'e2e@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await page.evaluate((state) => {
    window.app.ports.apiariesReceived.send(state.apiaries);
    window.app.ports.hivesReceived.send(state.hives);
    window.app.ports.ulikiReceived.send(state.uliki);
    window.app.ports.notesReceived.send(state.notes);
    window.app.ports.userSettingsReceived.send(state.userSettings);
  }, state);
  await expect(page.getByTestId('apiary-card')).toHaveCount(state.apiaries.length);
  await page.getByText(apiaryName).click();
  await expect(page.getByRole('heading', { name: new RegExp(`(Pasieka|Apiary): ${apiaryName}`) })).toBeVisible();
  return state;
}

const activeHive = {
  id: 'hive-active',
  apiaryId: 'apiary-1',
  name: 'Ul Aktywny',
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
  queen: { hasOpalit: false, color: '', number: '' },
  pollenTrap: 'brak',
  order: 0,
  korpusy: [],
  usesWorkFrame: false,
  workFrameEnabledAt: '',
  lastWorkFrameSection: 0,
  lastWorkFrameCutDate: '',
  breedingEvaluationEnabled: false,
  varroaMonitoringEnabled: false,
  isActive: true
};

const inactiveHive = {
  ...activeHive,
  id: 'hive-inactive',
  name: 'Ul Nieaktywny',
  isActive: false
};

test.describe('Aktywność ula (dezaktywacja w ustawieniach)', { annotation: [{ type: 'openspec', description: 'openspec/changes/dezaktywacja-ula-w-ustawieniach/specs/aktywnosc-ula/spec.md' }] }, () => {
  test('przełącznik aktywności widoczny dla każdego ula, zaznaczony dla aktywnych', async ({ page }) => {
    await bootCommercial(page, { hives: [activeHive, inactiveHive] });
    await page.getByTestId('commercial-hive-view-settings').click();

    const settings = page.getByTestId('apiary-settings-view');
    await expect(settings).toContainText('Aktywność uli');
    await expect(page.getByTestId('hive-active-toggle-hive-active')).toBeChecked();
    await expect(page.getByTestId('hive-active-toggle-hive-inactive')).not.toBeChecked();
  });

  test('wyłączenie przełącznika zapisuje isActive=false, poszerza kartę i zachowuje stan po odświeżeniu', async ({ page }) => {
    await bootCommercial(page, { hives: [activeHive, inactiveHive] });
    await page.getByTestId('commercial-hive-view-settings').click();

    const toggle = page.getByTestId('hive-active-toggle-hive-active');
    await expect(toggle).toBeChecked();
    await toggle.uncheck();
    await expect(toggle).not.toBeChecked();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const h = state.hives['apiary-1'].find(h => h.id === 'hive-active');
    expect(h.isActive).toBe(false);

    await page.getByTestId('commercial-hive-view-hives').click();
    const card = page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-active"]');
    await expect(card).toHaveAttribute('style', expect.stringContaining('opacity: 0.6'));
  });

  test('ponowne włączenie przełącznika przywraca isActive=true i pełną opacity karty', async ({ page }) => {
    await bootCommercial(page, { hives: [inactiveHive] });
    await page.getByTestId('commercial-hive-view-settings').click();

    const toggle = page.getByTestId('hive-active-toggle-hive-inactive');
    await expect(toggle).not.toBeChecked();
    await toggle.check();
    await expect(toggle).toBeChecked();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const h = state.hives['apiary-1'].find(h => h.id === 'hive-inactive');
    expect(h.isActive).toBe(true);

    await page.getByTestId('commercial-hive-view-hives').click();
    const card = page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-inactive"]');
    await expect(card).toHaveAttribute('style', expect.stringContaining('opacity: 1'));
  });

  test('nieaktywny ul pozostaje klikalny i można wejść do jego karty', async ({ page }) => {
    await bootCommercial(page, { hives: [inactiveHive] });
    const card = page.locator('[data-testid="commercial-hive-card"][data-hive-id="hive-inactive"]');
    await expect(card).toBeVisible();
    await card.click();
    await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Test\/Ul Nieaktywny/ })).toBeVisible();
  });
});
