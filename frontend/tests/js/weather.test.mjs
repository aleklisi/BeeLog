import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import {
    OPEN_METEO_ENDPOINT,
    WEATHER_CACHE_KEY,
    WEATHER_PAST_TTL_MS,
    WEATHER_TIMEOUT_MS,
    WEATHER_TODAY_TTL_MS,
    buildOpenMeteoUrl,
    fetchWeatherForCoords,
    handleWeatherRequest,
    localDateIso,
    parseOpenMeteoResponse,
    readWeatherCacheEntry,
    weatherCacheKey,
    weatherSummary
} from '../../../frontend/src/js/weather.mjs';
import {
    GEOCODE_CACHE_KEY,
    cityFromAddressText,
    e2eCoordinateForAddress,
    extractLocalityFromNominatim,
    normalizeGeocodeAddress,
    readGeocodeCacheEntry,
    resetGeocodeRateLimit,
    writeGeocodeCacheEntry
} from '../../../frontend/src/js/geocodeCache.mjs';

function memoryStorage(initial = {}) {
    const values = new Map(Object.entries(initial));
    return {
        getItem(key) {
            return values.has(key) ? values.get(key) : null;
        },
        setItem(key, value) {
            values.set(key, String(value));
        },
        removeItem(key) {
            values.delete(key);
        },
        raw(key) {
            return values.get(key);
        }
    };
}

function jsonResponse(body, status = 200) {
    return {
        ok: status >= 200 && status < 300,
        status,
        json: async () => body
    };
}

const currentWeather = {
    current: {
        temperature_2m: 19.4,
        wind_speed_10m: 11.2,
        precipitation: 0,
        weather_code: 61
    }
};

const dailyWeather = {
    daily: {
        temperature_2m_mean: [14.6],
        wind_speed_10m_max: [23.8],
        precipitation_sum: [4.2],
        weather_code: [3]
    }
};

test('Open-Meteo URL rounds coordinates to 2 decimals and chooses current vs past query', () => {
    const todayUrl = buildOpenMeteoUrl(50.06143, 19.93658, '2026-06-10', '2026-06-10');
    assert.match(todayUrl, /^https:\/\/api\.open-meteo\.com\/v1\/forecast\?/);
    assert.match(todayUrl, /latitude=50\.06/);
    assert.match(todayUrl, /longitude=19\.94/);
    assert.match(todayUrl, /current=temperature_2m,precipitation,wind_speed_10m,weather_code/);
    assert.match(todayUrl, /timezone=auto/);
    assert.doesNotMatch(todayUrl, /start_date/);

    const pastUrl = buildOpenMeteoUrl(50.06143, 19.93658, '2026-06-01', '2026-06-10');
    assert.match(pastUrl, /latitude=50\.06/);
    assert.match(pastUrl, /longitude=19\.94/);
    assert.match(pastUrl, /start_date=2026-06-01/);
    assert.match(pastUrl, /end_date=2026-06-01/);
    assert.match(pastUrl, /daily=temperature_2m_mean,precipitation_sum,wind_speed_10m_max,weather_code/);
    assert.doesNotMatch(pastUrl, /current=/);
});

test('parser normalizes current and historical Open-Meteo responses with WMO summaries', () => {
    assert.deepEqual(parseOpenMeteoResponse(currentWeather, { isToday: true }), {
        tempC: 19.4,
        windKmh: 11.2,
        precipMm: 0,
        code: 61,
        summary: 'Slight rain'
    });

    assert.deepEqual(parseOpenMeteoResponse(dailyWeather, { isToday: false }), {
        tempC: 14.6,
        windKmh: 23.8,
        precipMm: 4.2,
        code: 3,
        summary: 'Overcast'
    });

    assert.equal(parseOpenMeteoResponse({ current: { temperature_2m: null, wind_speed_10m: 1, precipitation: 0 } }), null);
    assert.equal(parseOpenMeteoResponse({}, { isToday: true }), null);
    assert.equal(weatherSummary(999), 'Unknown');
});

test('cache key uses rounded coordinates and date, and TTL is 30 min today / 30 days past', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const storage = memoryStorage();
    let fetchCount = 0;
    const fetchImpl = async () => {
        fetchCount += 1;
        return jsonResponse(currentWeather);
    };

    const first = await fetchWeatherForCoords(50.06143, 19.93658, todayIso, {
        storage,
        fetchImpl,
        now: () => now,
        todayIso
    });
    assert.equal(first.ok, true);
    assert.equal(fetchCount, 1);
    assert.equal(weatherCacheKey(50.06143, 19.93658, todayIso), `50.06|19.94|${todayIso}`);
    const rawCache = JSON.parse(storage.raw(WEATHER_CACHE_KEY));
    assert.ok(rawCache[`50.06|19.94|${todayIso}`]);
    assert.equal(WEATHER_TODAY_TTL_MS, 30 * 60 * 1000);
    assert.equal(WEATHER_PAST_TTL_MS, 30 * 24 * 60 * 60 * 1000);
    assert.equal(WEATHER_TIMEOUT_MS, 8000);

    const cached = await fetchWeatherForCoords(50.06143, 19.93658, todayIso, {
        storage,
        fetchImpl,
        now: () => now + 29 * 60 * 1000,
        todayIso
    });
    assert.equal(cached.ok, true);
    assert.equal(fetchCount, 1, 'today cache entry should still be valid after 29 minutes');

    const stale = await fetchWeatherForCoords(50.06143, 19.93658, todayIso, {
        storage,
        fetchImpl,
        now: () => now + 31 * 60 * 1000,
        todayIso
    });
    assert.equal(stale.ok, true);
    assert.equal(fetchCount, 2, 'today cache entry should expire after 30 minutes');

    const pastDate = '2026-06-01';
    const pastStorage = memoryStorage();
    let pastFetchCount = 0;
    const pastFetch = async () => {
        pastFetchCount += 1;
        return jsonResponse(dailyWeather);
    };
    await fetchWeatherForCoords(50.06143, 19.93658, pastDate, {
        storage: pastStorage,
        fetchImpl: pastFetch,
        now: () => now,
        todayIso
    });
    const pastCached = await fetchWeatherForCoords(50.06143, 19.93658, pastDate, {
        storage: pastStorage,
        fetchImpl: pastFetch,
        now: () => now + 29 * 24 * 60 * 60 * 1000,
        todayIso
    });
    assert.equal(pastCached.ok, true);
    assert.equal(pastFetchCount, 1, 'past cache entry should still be valid after 29 days');
    const pastStale = await fetchWeatherForCoords(50.06143, 19.93658, pastDate, {
        storage: pastStorage,
        fetchImpl: pastFetch,
        now: () => now + 31 * 24 * 60 * 60 * 1000,
        todayIso
    });
    assert.equal(pastStale.ok, true);
    assert.equal(pastFetchCount, 2, 'past cache entry should expire after 30 days');
});

test('readWeatherCacheEntry rejects expired or malformed entries', () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const cache = {
        [`50.06|19.94|${todayIso}`]: {
            tempC: 19.4,
            windKmh: 11,
            precipMm: 0,
            code: 0,
            summary: 'Clear sky',
            cachedAt: now - WEATHER_TODAY_TTL_MS - 1
        },
        [`50.06|19.94|${todayIso}|bad`]: { tempC: null, cachedAt: now }
    };
    assert.equal(readWeatherCacheEntry(cache, `50.06|19.94|${todayIso}`, now), null);
    assert.equal(readWeatherCacheEntry(cache, `50.06|19.94|${todayIso}|bad`, now), null);
});

test('offline requests use cached weather when available and fail gracefully without cache', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const emptyStorage = memoryStorage();
    let fetchCalled = false;
    const offlineResult = await fetchWeatherForCoords(50.06, 19.94, todayIso, {
        storage: emptyStorage,
        fetchImpl: async () => {
            fetchCalled = true;
            return jsonResponse(currentWeather);
        },
        now: () => now,
        todayIso,
        online: false
    });
    assert.deepEqual(offlineResult, { ok: false, reason: 'offline' });
    assert.equal(fetchCalled, false);

    const seededStorage = memoryStorage();
    await fetchWeatherForCoords(50.06143, 19.93658, todayIso, {
        storage: seededStorage,
        fetchImpl: async () => jsonResponse(currentWeather),
        now: () => now,
        todayIso
    });
    const cachedOffline = await fetchWeatherForCoords(50.06143, 19.93658, todayIso, {
        storage: seededStorage,
        fetchImpl: async () => {
            throw new Error('should not call network offline');
        },
        now: () => now + 10 * 60 * 1000,
        todayIso,
        online: false
    });
    assert.equal(cachedOffline.ok, true);
    assert.equal(cachedOffline.weather.tempC, 19.4);
});

test('HTTP errors, network failures, parse errors and timeouts return stable reasons without caching', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));

    const httpStorage = memoryStorage();
    const httpResult = await fetchWeatherForCoords(50.06, 19.94, todayIso, {
        storage: httpStorage,
        fetchImpl: async () => jsonResponse({}, 500),
        now: () => now,
        todayIso
    });
    assert.deepEqual(httpResult, { ok: false, reason: 'http' });
    assert.equal(httpStorage.raw(WEATHER_CACHE_KEY), undefined);

    const networkResult = await fetchWeatherForCoords(50.06, 19.94, todayIso, {
        storage: memoryStorage(),
        fetchImpl: async () => {
            throw new TypeError('Failed to fetch');
        },
        now: () => now,
        todayIso
    });
    assert.deepEqual(networkResult, { ok: false, reason: 'network' });

    const parseResult = await fetchWeatherForCoords(50.06, 19.94, todayIso, {
        storage: memoryStorage(),
        fetchImpl: async () => jsonResponse({ current: {} }),
        now: () => now,
        todayIso
    });
    assert.deepEqual(parseResult, { ok: false, reason: 'parse' });

    const hangingFetch = (url, init) => new Promise((resolve, reject) => {
        init.signal.addEventListener('abort', () => {
            const error = new Error('Aborted');
            error.name = 'AbortError';
            reject(error);
        });
    });
    const timeoutResult = await fetchWeatherForCoords(50.06, 19.94, todayIso, {
        storage: memoryStorage(),
        fetchImpl: hangingFetch,
        now: () => now,
        todayIso,
        timeoutMs: 10
    });
    assert.deepEqual(timeoutResult, { ok: false, reason: 'timeout' });
});

test('weather request reuses geocode cache and sends only rounded coordinates and date to Open-Meteo', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const address = 'Kraków, ul. Pszczela 1';
    const geocodeCache = {
        [normalizeGeocodeAddress(address)]: {
            found: true,
            lat: 50.06143,
            lng: 19.93658,
            city: 'Kraków',
            cachedAt: now
        }
    };
    const storage = memoryStorage({ beelog_geocode_cache_v1: JSON.stringify(geocodeCache) });
    const requestedUrls = [];
    const fetchImpl = async url => {
        requestedUrls.push(url);
        return jsonResponse(currentWeather);
    };

    const result = await handleWeatherRequest(
        { target: 'note', address, dateIso: todayIso },
        { storage, fetchImpl, now: () => now, todayIso, online: true }
    );

    assert.equal(result.target, 'note');
    assert.equal(result.ok, true);
    assert.equal(result.weather.tempC, 19.4);
    assert.equal(result.weather.city, 'Kraków');
    assert.equal(requestedUrls.length, 1, 'geocode cache entry should avoid a Nominatim request');
    assert.match(requestedUrls[0], new RegExp(`^${OPEN_METEO_ENDPOINT.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}`));
    assert.match(requestedUrls[0], /latitude=50\.06&longitude=19\.94/);
    assert.ok(!decodeURIComponent(requestedUrls[0]).includes(address), 'Open-Meteo URL must not contain the apiary address');
    assert.ok(!requestedUrls[0].includes('weather-user'));
    assert.ok(!requestedUrls[0].includes('weather@beelog.test'));
});

test('city is extracted from address, Nominatim response and cached for weather', async () => {
    assert.equal(cityFromAddressText('Kraków, ul. Pszczela 1'), 'Kraków');
    assert.equal(cityFromAddressText('ul. Pszczela 1, 31-001 Kraków'), 'Kraków');
    assert.equal(cityFromAddressText('31-001 Kraków'), 'Kraków');
    assert.equal(cityFromAddressText('   '), '');
    assert.equal(extractLocalityFromNominatim({ address: { town: 'Wieliczka', city: 'Kraków' } }), 'Kraków');
    assert.equal(extractLocalityFromNominatim({ address: { village: 'Zabierzów' }, display_name: 'x' }), 'Zabierzów');
    assert.equal(extractLocalityFromNominatim({ display_name: 'Gdańsk, ul. Długa 1, Polska' }), 'Gdańsk');

    resetGeocodeRateLimit();
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const address = 'ul. Długa 1, 80-001 Gdańsk';
    const requestedUrls = [];
    const fetchImpl = async url => {
        requestedUrls.push(url);
        if (url.startsWith('https://nominatim.openstreetmap.org/search')) {
            return jsonResponse([{ lat: '54.352', lon: '18.646', address: { city: 'Gdańsk' } }]);
        }
        return jsonResponse(currentWeather);
    };
    const storage = memoryStorage();
    const result = await handleWeatherRequest(
        { target: 'note', address, dateIso: todayIso },
        { storage, fetchImpl, now: () => now, todayIso, online: true, sleep: async () => {}, minIntervalMs: 0 }
    );

    assert.equal(result.ok, true);
    assert.equal(result.weather.city, 'Gdańsk');
    const cache = JSON.parse(storage.raw(GEOCODE_CACHE_KEY));
    assert.equal(cache[normalizeGeocodeAddress(address)].city, 'Gdańsk');
    assert.equal(requestedUrls.length, 2);
    assert.match(requestedUrls[0], /nominatim\.openstreetmap\.org\/search\?format=jsonv2&addressdetails=1/);
    assert.match(requestedUrls[1], new RegExp(`^${OPEN_METEO_ENDPOINT.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}`));
    assert.ok(!decodeURIComponent(requestedUrls[1]).includes(address));
});

test('weather request falls back to address locality when cached coordinates have no city', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));
    const address = 'ul. Pszczela 1, 31-001 Kraków';
    const geocodeCache = {
        [normalizeGeocodeAddress(address)]: { found: true, lat: 50.06143, lng: 19.93658, cachedAt: now }
    };
    const storage = memoryStorage({ beelog_geocode_cache_v1: JSON.stringify(geocodeCache) });
    const requestedUrls = [];
    const result = await handleWeatherRequest(
        { target: 'note', address, dateIso: todayIso },
        {
            storage,
            fetchImpl: async url => {
                requestedUrls.push(url);
                return jsonResponse(currentWeather);
            },
            now: () => now,
            todayIso,
            online: true
        }
    );

    assert.equal(result.ok, true);
    assert.equal(result.weather.city, 'Kraków');
    assert.equal(requestedUrls.length, 1);
});

test('weather request reports missing address and geocoding failure as non-throwing errors', async () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const todayIso = localDateIso(new Date(now));

    const missing = await handleWeatherRequest(
        { target: 'varroa', address: '   ', dateIso: todayIso },
        { storage: memoryStorage(), fetchImpl: async () => jsonResponse(currentWeather), now: () => now, todayIso, online: true }
    );
    assert.deepEqual(missing, { target: 'varroa', ok: false, reason: 'no-address' });

    const networkFailure = await handleWeatherRequest(
        { target: 'note', address: 'Gdańsk', dateIso: todayIso },
        {
            storage: memoryStorage(),
            fetchImpl: async () => {
                throw new Error('Nominatim offline');
            },
            now: () => now,
            todayIso,
            online: true,
            sleep: async () => {}
        }
    );
    assert.deepEqual(networkFailure, { target: 'note', ok: false, reason: 'geocode' });

    const offline = await handleWeatherRequest(
        { target: 'note', address: 'Gdańsk', dateIso: todayIso },
        {
            storage: memoryStorage(),
            fetchImpl: async () => {
                throw new Error('should not fetch');
            },
            now: () => now,
            todayIso,
            online: false
        }
    );
    assert.deepEqual(offline, { target: 'note', ok: false, reason: 'offline' });
});

test('hosting CSP allows Open-Meteo in connect-src', async () => {
    const config = JSON.parse(await readFile(new URL('../../../firebase.json', import.meta.url), 'utf8'));
    const headers = config.hosting.headers.flatMap(entry => entry.headers || []);
    const csp = headers.find(header => header.key === 'Content-Security-Policy')?.value || '';
    const connectSrc = (csp.match(/connect-src ([^;]+)/) || [])[1] || '';
    assert.match(connectSrc, /(?:^|\s)https:\/\/api\.open-meteo\.com(?:\s|$)/);
});

test('shared geocode cache keeps success for 30 days, failure for 24 hours, and E2E coordinates are deterministic', () => {
    const now = new Date(2026, 5, 10, 12, 0, 0).getTime();
    const storage = memoryStorage();
    const key = normalizeGeocodeAddress('  Kraków,   ul. Pszczela 1 ');
    const cache = {};
    writeGeocodeCacheEntry(cache, key, { found: true, lat: 50.06, lng: 19.94 }, storage, now);
    assert.ok(JSON.parse(storage.raw(GEOCODE_CACHE_KEY))[key]);
    assert.deepEqual(readGeocodeCacheEntry(cache, key, now + 29 * 24 * 60 * 60 * 1000), { found: true, lat: 50.06, lng: 19.94 });
    assert.equal(readGeocodeCacheEntry(cache, key, now + 31 * 24 * 60 * 60 * 1000), null);

    const failureCache = {};
    writeGeocodeCacheEntry(failureCache, key, { found: false }, storage, now);
    assert.deepEqual(readGeocodeCacheEntry(failureCache, key, now + 23 * 60 * 60 * 1000), { found: false, lat: undefined, lng: undefined });
    assert.equal(readGeocodeCacheEntry(failureCache, key, now + 25 * 60 * 60 * 1000), null);
    assert.deepEqual(e2eCoordinateForAddress(key), e2eCoordinateForAddress(key));
});
