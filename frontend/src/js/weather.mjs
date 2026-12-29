// On-demand weather context from Open-Meteo. Loaded lazily by index.js.
// Pure helpers are exported for Node tests; register(ctx) wires Elm ports.
import { cityFromAddressText, resolveGeocodeCoordinates } from './geocodeCache.mjs';

export const WEATHER_CACHE_KEY = 'beelog_weather_cache_v1';
export const WEATHER_TODAY_TTL_MS = 30 * 60 * 1000;
export const WEATHER_PAST_TTL_MS = 30 * 24 * 60 * 60 * 1000;
export const WEATHER_TIMEOUT_MS = 8000;
export const OPEN_METEO_ENDPOINT = 'https://api.open-meteo.com/v1/forecast';

const WMO_SUMMARIES = new Map([
    [0, 'Clear sky'],
    [1, 'Mainly clear'],
    [2, 'Partly cloudy'],
    [3, 'Overcast'],
    [45, 'Fog'],
    [48, 'Depositing rime fog'],
    [51, 'Light drizzle'],
    [53, 'Moderate drizzle'],
    [55, 'Dense drizzle'],
    [56, 'Light freezing drizzle'],
    [57, 'Dense freezing drizzle'],
    [61, 'Slight rain'],
    [63, 'Moderate rain'],
    [65, 'Heavy rain'],
    [66, 'Light freezing rain'],
    [67, 'Heavy freezing rain'],
    [71, 'Slight snow fall'],
    [73, 'Moderate snow fall'],
    [75, 'Heavy snow fall'],
    [77, 'Snow grains'],
    [80, 'Slight rain showers'],
    [81, 'Moderate rain showers'],
    [82, 'Violent rain showers'],
    [85, 'Slight snow showers'],
    [86, 'Heavy snow showers'],
    [95, 'Thunderstorm'],
    [96, 'Thunderstorm with slight hail'],
    [99, 'Thunderstorm with heavy hail']
]);

function defaultStorage() {
    try {
        return typeof localStorage !== 'undefined' ? localStorage : null;
    } catch (error) {
        return null;
    }
}

function defaultFetch(...args) {
    if (typeof fetch !== 'function') throw new Error('fetch is not available');
    return fetch(...args);
}

export function localDateIso(date = new Date()) {
    const pad = value => String(value).padStart(2, '0');
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export function weatherSummary(code) {
    return WMO_SUMMARIES.get(Number(code)) || 'Unknown';
}

export function weatherCacheKey(lat, lon, dateIso) {
    return `${Number(lat).toFixed(2)}|${Number(lon).toFixed(2)}|${dateIso}`;
}

export function buildOpenMeteoUrl(lat, lon, dateIso, todayIso = localDateIso()) {
    const latitude = Number(lat).toFixed(2);
    const longitude = Number(lon).toFixed(2);
    const base = `${OPEN_METEO_ENDPOINT}?latitude=${latitude}&longitude=${longitude}`;
    if (dateIso === todayIso) {
        return `${base}&current=temperature_2m,precipitation,wind_speed_10m,weather_code&timezone=auto`;
    }
    return `${base}&start_date=${encodeURIComponent(dateIso)}&end_date=${encodeURIComponent(dateIso)}&daily=temperature_2m_mean,precipitation_sum,wind_speed_10m_max,weather_code&timezone=auto`;
}

function finiteNumber(value) {
    if (value === null || value === undefined || value === '') return null;
    const number = Number(value);
    return Number.isFinite(number) ? number : null;
}

export function parseOpenMeteoResponse(data, { isToday = true } = {}) {
    if (!data || typeof data !== 'object') return null;
    const source = isToday ? data.current : data.daily;
    if (!source || typeof source !== 'object') return null;
    const pick = key => {
        const value = source[key];
        if (isToday) return value;
        return Array.isArray(value) ? value[0] : undefined;
    };
    const tempKey = isToday ? 'temperature_2m' : 'temperature_2m_mean';
    const windKey = isToday ? 'wind_speed_10m' : 'wind_speed_10m_max';
    const precipKey = isToday ? 'precipitation' : 'precipitation_sum';
    const tempC = finiteNumber(pick(tempKey));
    const windKmh = finiteNumber(pick(windKey));
    const precipMm = finiteNumber(pick(precipKey));
    const rawCode = finiteNumber(pick('weather_code'));
    if (tempC === null || windKmh === null || precipMm === null) return null;
    const code = rawCode === null ? 0 : Math.round(rawCode);
    return { tempC, windKmh, precipMm, code, summary: weatherSummary(code) };
}

export function loadWeatherCache(storage = defaultStorage()) {
    if (!storage || typeof storage.getItem !== 'function') return {};
    try {
        const raw = storage.getItem(WEATHER_CACHE_KEY);
        if (!raw) return {};
        const parsed = JSON.parse(raw);
        if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return {};
        return parsed;
    } catch (error) {
        try { storage.removeItem(WEATHER_CACHE_KEY); } catch (ignored) {}
        return {};
    }
}

export function saveWeatherCache(cache, storage = defaultStorage()) {
    if (!storage || typeof storage.setItem !== 'function') return;
    try {
        storage.setItem(WEATHER_CACHE_KEY, JSON.stringify(cache));
    } catch (error) {
        // Storage may be unavailable (private mode) or full; weather still works without it.
    }
}

export function readWeatherCacheEntry(cache, key, now = Date.now()) {
    const entry = cache[key];
    if (!entry || typeof entry !== 'object') return null;
    const dateIso = String(key).split('|').pop();
    const ttl = dateIso === localDateIso(new Date(now)) ? WEATHER_TODAY_TTL_MS : WEATHER_PAST_TTL_MS;
    if (typeof entry.cachedAt !== 'number' || now - entry.cachedAt > ttl) return null;
    const tempC = finiteNumber(entry.tempC);
    const windKmh = finiteNumber(entry.windKmh);
    const precipMm = finiteNumber(entry.precipMm);
    const code = finiteNumber(entry.code);
    if (tempC === null || windKmh === null || precipMm === null || code === null) return null;
    return {
        tempC,
        windKmh,
        precipMm,
        code: Math.round(code),
        summary: typeof entry.summary === 'string' ? entry.summary : weatherSummary(code)
    };
}

export function writeWeatherCacheEntry(cache, key, weather, storage = defaultStorage(), now = Date.now()) {
    cache[key] = {
        tempC: weather.tempC,
        windKmh: weather.windKmh,
        precipMm: weather.precipMm,
        code: weather.code,
        summary: weather.summary,
        cachedAt: now
    };
    saveWeatherCache(cache, storage);
}

export async function fetchWeatherForCoords(lat, lon, dateIso, options = {}) {
    const {
        storage = defaultStorage(),
        fetchImpl = defaultFetch,
        now = () => Date.now(),
        todayIso,
        timeoutMs = WEATHER_TIMEOUT_MS,
        online = true
    } = options;
    const latitude = finiteNumber(lat);
    const longitude = finiteNumber(lon);
    if (latitude === null || longitude === null || !/^\d{4}-\d{2}-\d{2}$/.test(String(dateIso || ''))) {
        return { ok: false, reason: 'invalid' };
    }
    const currentTime = now();
    const today = todayIso || localDateIso(new Date(currentTime));
    const key = weatherCacheKey(latitude, longitude, dateIso);
    const cache = loadWeatherCache(storage);
    const cached = readWeatherCacheEntry(cache, key, currentTime);
    if (cached) return { ok: true, weather: cached };
    if (!online) return { ok: false, reason: 'offline' };

    const url = buildOpenMeteoUrl(latitude, longitude, dateIso, today);
    const controller = typeof AbortController !== 'undefined' ? new AbortController() : null;
    let timedOut = false;
    const timeout = controller
        ? setTimeout(() => {
            timedOut = true;
            controller.abort();
        }, timeoutMs)
        : null;
    try {
        const response = await fetchImpl(url, {
            ...(controller ? { signal: controller.signal } : {}),
            headers: { Accept: 'application/json' }
        });
        if (!response || !response.ok) return { ok: false, reason: 'http' };
        let data;
        try {
            data = await response.json();
        } catch (error) {
            return { ok: false, reason: 'parse' };
        }
        const weather = parseOpenMeteoResponse(data, { isToday: dateIso === today });
        if (!weather) return { ok: false, reason: 'parse' };
        writeWeatherCacheEntry(cache, key, weather, storage, currentTime);
        return { ok: true, weather };
    } catch (error) {
        if (timedOut || error?.name === 'AbortError') return { ok: false, reason: 'timeout' };
        return { ok: false, reason: online ? 'network' : 'offline' };
    } finally {
        if (timeout) clearTimeout(timeout);
    }
}

export async function handleWeatherRequest(payload, options = {}) {
    const target = typeof payload?.target === 'string' && payload.target !== '' ? payload.target : 'note';
    const address = String(payload?.address || '').trim().replace(/\s+/g, ' ');
    const dateIso = String(payload?.dateIso || '').trim();
    if (!address) return { target, ok: false, reason: 'no-address' };
    if (!/^\d{4}-\d{2}-\d{2}$/.test(dateIso)) return { target, ok: false, reason: 'invalid' };

    const online = options.online !== undefined
        ? Boolean(options.online)
        : (typeof navigator === 'undefined' ? true : navigator.onLine !== false);
    const now = options.now || (() => Date.now());
    const currentTime = typeof now === 'function' ? now() : now;
    const todayIso = options.todayIso || localDateIso(new Date(currentTime));

    const coordinate = await resolveGeocodeCoordinates(address, {
        storage: options.storage,
        fetchImpl: options.fetchImpl,
        e2e: Boolean(options.e2e),
        online,
        now: () => (typeof now === 'function' ? now() : now),
        sleep: options.sleep,
        minIntervalMs: options.minIntervalMs,
        timeoutMs: options.geocodeTimeoutMs
    });
    if (!coordinate) {
        return { target, ok: false, reason: online ? 'geocode' : 'offline' };
    }
    const city = String(coordinate.city || cityFromAddressText(address) || '').trim();
    const result = await fetchWeatherForCoords(coordinate.lat, coordinate.lng, dateIso, {
        storage: options.storage,
        fetchImpl: options.fetchImpl,
        now: () => (typeof now === 'function' ? now() : now),
        todayIso,
        timeoutMs: options.timeoutMs,
        online
    });
    if (result.ok) return { target, ok: true, weather: { ...result.weather, city } };
    return { target, ok: false, reason: result.reason };
}

export function register(ctx) {
    const app = ctx.app;
    const win = (ctx && ctx.window) || (typeof window !== 'undefined' ? window : null);
    app.ports.jsFetchWeather?.subscribe(async payload => {
        let storage = null;
        try {
            storage = win?.localStorage || (typeof localStorage !== 'undefined' ? localStorage : null);
        } catch (error) {
            storage = null;
        }
        const fetchImpl = win && typeof win.fetch === 'function'
            ? win.fetch.bind(win)
            : defaultFetch;
        const e2e = Boolean(win && win.__E2E__);
        const online = win?.navigator ? win.navigator.onLine !== false : true;
        const result = await handleWeatherRequest(payload, {
            storage,
            fetchImpl,
            e2e,
            online
        });
        app.ports.weatherReceived?.send(result);
    });
}
