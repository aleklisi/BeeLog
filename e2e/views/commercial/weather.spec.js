const { test, expect } = require('@playwright/test');
const { installE2ESession } = require('../../helpers/session');

const baseHive = {
  id: 'hive-weather',
  apiaryId: 'apiary-weather',
  name: 'Ul Pogodowy',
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
  varroaMonitoringEnabled: true
};

const apiary = {
  id: 'apiary-weather',
  name: 'Pasieka Pogodowa',
  apiaryType: 'towarowe',
  adminId: 'weather-user',
  order: 0,
  varroaMonitoringMethod: 'osyp',
  hives: [baseHive],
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
  enableQueenRearing: true,
  enableBreedingEvaluation: false,
  enableVarroaMonitoring: true,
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

const address = 'Kraków, ul. Pszczela 1';

async function initWeather(page, { addressText = address } = {}) {
  await installE2ESession(page);
  await page.evaluate(({ addressText, apiary, baseHive, userSettings }) => {
    const state = {
      apiaries: [apiary],
      hives: { [apiary.id]: [baseHive] },
      notes: {},
      uliki: {},
      userSettings,
      queenRearing: { breederQueens: [], starterColonies: [], finisherColonies: [], breedingFrames: [], rearingBatches: [], sequences: {} },
      publicProfiles: [],
      publicProfileSlugs: {}
    };
    if (addressText) {
      state.publicProfileSlugs['weather-user'] = 'weather-apiary';
      state.publicProfiles.push({
        slug: 'weather-apiary',
        displayName: 'Pasieka Pogodowa',
        descriptionMarkdown: '',
        photoDataUrl: '',
        addressText,
        phone: '',
        published: true,
        updatedAt: 1
      });
      localStorage.setItem('beelog_geocode_cache_v1', JSON.stringify({
        'kraków, ul. pszczela 1': { found: true, lat: 50.06143, lng: 19.93658, city: 'Kraków', cachedAt: Date.now() }
      }));
    } else {
      localStorage.removeItem('beelog_geocode_cache_v1');
    }
    localStorage.removeItem('beelog_weather_cache_v1');
    localStorage.setItem('__E2E_STATE__', JSON.stringify(state));
  }, { addressText, apiary, baseHive, userSettings });

  await page.evaluate(() => window.app.ports.authStateChanged.send({ uid: 'weather-user', email: 'weather@beelog.test' }));
  await page.getByRole('button', { name: '← Powrót' }).click();
  await expect(page.getByTestId('apiary-card')).toHaveCount(1);
  await page.evaluate((apiary) => window.app.ports.apiariesReceived.send([apiary]), apiary);
  await expect(page.getByTestId('apiary-card')).toContainText('Pasieka Pogodowa');
}

async function openHive(page) {
  await page.getByTestId('apiary-card').locator('h3').click();
  await expect(page.getByRole('heading', { name: /Pasieka: Pasieka Pogodowa/ })).toBeVisible();
  await page.getByTestId('commercial-hive-card').filter({ hasText: 'Ul Pogodowy' }).locator('h3').click();
  await expect(page.getByRole('heading', { name: /Karta ula: Pasieka Pogodowa\/Ul Pogodowy/ })).toBeVisible();
}

function mockOpenMeteo(page, state) {
  return page.route('https://api.open-meteo.com/**', route => {
    const url = route.request().url();
    const body = url.includes('current=')
      ? {
          current: {
            temperature_2m: state.temperature,
            wind_speed_10m: 11.2,
            precipitation: 0,
            weather_code: 61
          }
        }
      : {
          daily: {
            temperature_2m_mean: [14.6],
            wind_speed_10m_max: [23.8],
            precipitation_sum: [4.2],
            weather_code: [3]
          }
        };
    return route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(body) });
  });
}

test.describe('Weather context for inspections', { annotation: [{ type: 'openspec', description: 'openspec/changes/weather-context-for-inspections/specs/weather-context-for-inspections/spec.md' }] }, () => {
  test('adds, updates and saves an editable weather line in a hive note without duplicates', async ({ page }) => {
    const requests = [];
    page.on('request', request => {
      if (request.url().startsWith('https://api.open-meteo.com/')) requests.push(request.url());
    });
    const weatherState = { temperature: 19.4 };
    await mockOpenMeteo(page, weatherState);
    await initWeather(page);
    await openHive(page);

    const textarea = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
    await textarea.fill('Przegląd rodzin');
    const addButton = page.getByTestId('add-weather-note');
    await expect(addButton).toBeEnabled();
    await addButton.click();

    await expect(textarea).toHaveValue('Przegląd rodzin\n[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm');
    expect(requests.length).toBeGreaterThanOrEqual(1);
    expect(requests[0]).toMatch(/[?&]latitude=50\.06(?:&|$)/);
    expect(requests[0]).toMatch(/longitude=19\.94(?:&|$)/);
    expect(decodeURIComponent(requests[0])).not.toContain('Pszczela');
    expect(requests[0]).not.toContain('weather-user');

    weatherState.temperature = 21.3;
    await page.evaluate(() => localStorage.removeItem('beelog_weather_cache_v1'));
    await addButton.click();
    await expect(textarea).toHaveValue('Przegląd rodzin\n[POGODA] Kraków: 21.3°C, wiatr 11 km/h, opady 0.0 mm');
    expect((await textarea.inputValue()).match(/\[POGODA\]/g)).toHaveLength(1);

    await textarea.fill('Przegląd rodzin\n[POGODA] ręcznie edytowana');
    await addButton.click();
    await expect(textarea).toHaveValue('Przegląd rodzin\n[POGODA] Kraków: 21.3°C, wiatr 11 km/h, opady 0.0 mm');
    expect((await textarea.inputValue()).match(/\[POGODA\]/g)).toHaveLength(1);

    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    const noteCard = page.locator('.ui-subcard').filter({ hasText: 'Przegląd rodzin' });
    await expect(noteCard).toContainText('[POGODA] Kraków: 21.3°C, wiatr 11 km/h, opady 0.0 mm');
  });

  test('adds and saves an editable weather line in a varroa measurement using the selected date', async ({ page }) => {
    const requests = [];
    page.on('request', request => {
      if (request.url().startsWith('https://api.open-meteo.com/')) requests.push(request.url());
    });
    await mockOpenMeteo(page, { temperature: 19.4 });
    await initWeather(page);
    await openHive(page);

    await page.getByTestId('hive-detail-tab-varroa').click();
    await page.getByTestId('varroa-insertion-date').fill('2026-06-01');
    await page.getByTestId('varroa-removal-date').fill('2026-06-06');
    await page.getByTestId('varroa-mite-count').fill('60');

    const lineInput = page.getByTestId('varroa-weather-line');
    const addButton = page.getByTestId('add-weather-varroa');
    await expect(addButton).toBeEnabled();
    await addButton.click();
    await expect(lineInput).toHaveValue('[POGODA] Kraków: 14.6°C, wiatr 24 km/h, opady 4.2 mm');
    expect(requests[0]).toContain('start_date=2026-06-06');
    expect(requests[0]).toContain('end_date=2026-06-06');

    await addButton.click();
    await expect(lineInput).toHaveValue('[POGODA] Kraków: 14.6°C, wiatr 24 km/h, opady 4.2 mm');
    await lineInput.fill('[POGODA] własna pogoda');
    await addButton.click();
    await expect(lineInput).toHaveValue('[POGODA] Kraków: 14.6°C, wiatr 24 km/h, opady 4.2 mm');

    await page.getByTestId('varroa-save-measurement').click();
    await expect(lineInput).toHaveValue('');
    const savedText = await page.evaluate(() => JSON.parse(localStorage.getItem('__E2E_STATE__')).notes['hive-weather'][0].text);
    expect(savedText).toContain('[WYNIK]');
    expect(savedText).toContain('[POGODA] Kraków: 14.6°C, wiatr 24 km/h, opady 4.2 mm');
    expect(savedText.match(/\[POGODA\]/g)).toHaveLength(1);
  });

  test('Open-Meteo 500 error shows a non-blocking warning and still saves the note', async ({ page }) => {
    await page.route('https://api.open-meteo.com/**', route => route.fulfill({ status: 500, contentType: 'text/plain', body: 'error' }));
    await initWeather(page);
    await openHive(page);

    const textarea = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
    await textarea.fill('Przegląd przed burzą');
    await page.getByTestId('add-weather-note').click();
    const error = page.getByTestId('weather-error-note');
    await expect(error).toBeVisible();
    await expect(error).toContainText('Możesz nadal zapisać notatkę');
    await expect(textarea).toHaveValue('Przegląd przed burzą');

    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Przegląd przed burzą' })).toBeVisible();
  });

  test('offline state shows a non-blocking warning and still saves the note', async ({ page, context }) => {
    await mockOpenMeteo(page, { temperature: 19.4 });
    await initWeather(page);
    await openHive(page);

    const textarea = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
    await page.getByTestId('add-weather-note').click();
    await expect(textarea).toHaveValue('[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm');

    await page.evaluate(() => localStorage.removeItem('beelog_weather_cache_v1'));
    await textarea.fill('Przegląd offline');
    await context.setOffline(true);
    await page.getByTestId('add-weather-note').click();
    const error = page.getByTestId('weather-error-note');
    await expect(error).toBeVisible();
    await expect(error).toContainText('Brak połączenia z siecią');
    await expect(textarea).toHaveValue('Przegląd offline');

    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Przegląd offline' })).toBeVisible();
    await context.setOffline(false);
  });

  test('weather buttons are disabled with a clear hint when the apiary has no address', async ({ page }) => {
    await initWeather(page, { addressText: '' });
    await openHive(page);

    await expect(page.getByTestId('add-weather-note')).toBeDisabled();
    await expect(page.getByTestId('weather-hint-note')).toContainText('Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę.');
    const textarea = page.locator('textarea[placeholder="Wpisz notatkę lub użyj dyktowania głosowego..."]');
    await textarea.fill('Notatka bez pogody');
    await page.getByRole('button', { name: 'Zapisz Notatkę' }).click();
    await expect(page.locator('.ui-subcard').filter({ hasText: 'Notatka bez pogody' })).toBeVisible();

    await page.getByTestId('hive-detail-tab-varroa').click();
    await expect(page.getByTestId('add-weather-varroa')).toBeDisabled();
    await expect(page.getByTestId('weather-hint-varroa')).toContainText('Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę.');
  });
});
