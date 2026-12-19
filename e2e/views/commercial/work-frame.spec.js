const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

// Aplikacja buduje „dzisiaj” z komponentów lokalnych (frontend/src/index.js),
// nie z UTC — toISOString() różni się o dobę między lokalną północą a UTC.
function localDateOffset(offsetDays) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + offsetDays);
  const pad = n => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

const baseHive = {
  id: 'hive-work-frame',
  apiaryId: 'apiary-work-frame',
  name: 'Ul Ramka',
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
  lastWorkFrameCutDate: ''
};

function apiaryWith(hives) {
  return {
    id: 'apiary-work-frame',
    name: 'Pasieka Ramka',
    apiaryType: 'towarowe',
    adminId: 'work-frame-user',
    order: 0,
    hives,
    uliki: []
  };
}

async function init(page, hives) {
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
  await page.evaluate(({ apiaries, hives }) => {
    localStorage.setItem('__E2E_STATE__', JSON.stringify({
      apiaries,
      hives: { [apiaries[0].id]: hives },
      notes: {},
      uliki: {},
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} }
    }));
  }, { apiaries, hives });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'work-frame-user', email: 'beam@beelog.test' }));
  // Po zalogowaniu domyślnym widokiem jest To-Do; jego przycisk wstecz
  // (pusta historia) prowadzi do połączonej listy pasieczysk.
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiaries) => window.app.ports.apiariesReceived.send(apiaries), apiaries);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Ramka');
}

async function openHive(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Ramka/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Ramka\/Ul Ramka/ })).toBeVisible();
}

test.beforeEach(async ({ page }) => {
  await installE2ESession(page);
});

test.describe('HiveDetailView (ramka pracy)', { annotation: [{ type: 'openspec', description: 'openspec/specs/commercial-hive-work-frame/spec.md — Flaga „Używa ramki pracy” w ustawieniach ula towarowego' }] }, () => {
  test('enabling the work frame and cutting section 1 saves a tagged note and advances the cycle', async ({ page }) => {
    await init(page, [baseHive]);
    await openHive(page);

    await expect(page.getByTestId('work-frame-panel')).toHaveCount(0);
    await expect(page.getByTestId('hive-detail-tab-work-frame')).toHaveCount(0);

    await page.getByTestId('hive-detail-tab-settings').click();
    const toggle = page.getByTestId('work-frame-toggle');
    await toggle.check();
    await expect(toggle).toBeChecked();

    const workFrameTab = page.getByTestId('hive-detail-tab-work-frame');
    await expect(workFrameTab).toBeVisible();
    await expect(workFrameTab).toHaveAttribute('aria-selected', 'false');
    await workFrameTab.click();
    await expect(workFrameTab).toHaveAttribute('aria-selected', 'true');
    await expect(page.getByTestId('work-frame-panel')).toBeVisible();
    await expect(page.getByTestId('work-frame-next')).toContainText('1');

    const today = await page.getByTestId('work-frame-date').inputValue();
    expect(today).toMatch(/^\d{4}-\d{2}-\d{2}$/);

    await page.getByTestId('work-frame-cut').click();

    await expect(page.getByTestId('work-frame-next')).toContainText('2');
    await expect(page.getByTestId('hive-special-notes')).toContainText('[BeeLog ramka pracy v1] Wycięto sekcję 1 ramki pracy. [SEKCJA] 1 [DATA] ' + today);
    await expect(page.getByTestId('note-tag-Ramka pracy')).toBeVisible();

    const state = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')));
    const hive = state.hives['apiary-work-frame'].find(h => h.id === 'hive-work-frame');
    expect(hive.usesWorkFrame).toBe(true);
    expect(hive.workFrameEnabledAt).toBe(today);
    expect(hive.lastWorkFrameSection).toBe(1);
    expect(hive.lastWorkFrameCutDate).toBe(today);
    expect(state.notes['hive-work-frame'][0].tags).toEqual(['Ramka pracy']);
    expect(state.notes['hive-work-frame'][0].workFrameCut).toBe(true);
  });

  test('overdue work frame produces a critical To-Do item only after more than 7 days', async ({ page }) => {
    const eightDaysAgo = localDateOffset(-8);
    const sevenDaysAgo = localDateOffset(-7);

    const overdueHive = { ...baseHive, id: 'hive-overdue', name: 'Ul Zaległy', usesWorkFrame: true, lastWorkFrameSection: 1, lastWorkFrameCutDate: eightDaysAgo };
    const onTimeHive = { ...baseHive, id: 'hive-on-time', name: 'Ul Na Czas', usesWorkFrame: true, lastWorkFrameSection: 2, lastWorkFrameCutDate: sevenDaysAgo };

    await init(page, [overdueHive, onTimeHive]);

    await page.getByTestId('main-menu-toggle').click();
    await page.getByTestId('menu-todo').click();
    await expect(page.getByTestId('todo-view')).toBeVisible();

    const overdueItem = page.getByTestId('todo-item-hive:hive-overdue:work-frame-overdue');
    await expect(overdueItem).toBeVisible();
    await expect(overdueItem).toContainText('Zaległa ramka pracy: Ul Zaległy');
    await expect(overdueItem).toContainText('Kolejna sekcja do wycięcia: 2.');
    await expect(page.getByTestId('todo-item-hive:hive-on-time:work-frame-overdue')).toHaveCount(0);

    await overdueItem.click();
    await page.getByTestId('hive-detail-tab-work-frame').click();
    await expect(page.getByTestId('work-frame-panel')).toBeVisible();
    await expect(page.getByTestId('work-frame-next')).toContainText('2');
  });

});
