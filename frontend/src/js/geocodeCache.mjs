// Shared geocoding cache and Nominatim helper used by the public map and weather context.
// Pure module: storage and fetch can be injected so it is testable in Node.

export const GEOCODE_CACHE_KEY = 'beelog_geocode_cache_v1';
export const GEOCODE_SUCCESS_TTL_MS = 30 * 24 * 60 * 60 * 1000;
export const GEOCODE_FAILURE_TTL_MS = 24 * 60 * 60 * 1000;
export const GEOCODE_MIN_INTERVAL_MS = 1100;
export const GEOCODE_TIMEOUT_MS = 10000;
export const NOMINATIM_ENDPOINT = 'https://nominatim.openstreetmap.org/search';

let lastGeocodeStartedAt = 0;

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

export function normalizeGeocodeAddress(value) {
    return String(value || '').trim().replace(/\s+/g, ' ').toLowerCase();
}

// Derives a human-readable locality (city/town/village) from a free-form address.
// Handles common formats such as "Kraków, ul. Pszczela 1" and "ul. Pszczela 1, 31-001 Kraków".
export function cityFromAddressText(value) {
    const segments = String(value || '')
        .split(',')
        .map(segment => segment.trim())
        .filter(Boolean);
    const cleaned = segments
        .map(segment => segment.replace(/^\d{2}-\d{3}\s+/, '').trim())
        .filter(Boolean);
    const streetPrefix = /^(?:ul\.|al\.|aleja|os\.|osiedle|pl\.|plac|rondo|droga|trakt|szosa|most)\b/i;
    const looksLikeStreet = segment => streetPrefix.test(segment) || /\d/.test(segment);
    return cleaned.find(segment => !looksLikeStreet(segment))
        || cleaned.find(segment => !streetPrefix.test(segment))
        || cleaned[0]
        || '';
}

// Extracts the locality from a Nominatim search result (with addressdetails=1).
export function extractLocalityFromNominatim(result) {
    const address = result && typeof result === 'object' ? result.address : null;
    if (address && typeof address === 'object') {
        for (const key of ['city', 'town', 'village', 'hamlet', 'municipality']) {
            const value = typeof address[key] === 'string' ? address[key].trim() : '';
            if (value) return value;
        }
    }
    const displayName = result && typeof result.display_name === 'string' ? result.display_name.trim() : '';
    return displayName ? cityFromAddressText(displayName) : '';
}

export function loadGeocodeCache(storage = defaultStorage()) {
    if (!storage || typeof storage.getItem !== 'function') return {};
    try {
        const raw = storage.getItem(GEOCODE_CACHE_KEY);
        if (!raw) return {};
        const parsed = JSON.parse(raw);
        if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return {};
        return parsed;
    } catch (error) {
        try { storage.removeItem(GEOCODE_CACHE_KEY); } catch (ignored) {}
        return {};
    }
}

export function saveGeocodeCache(cache, storage = defaultStorage()) {
    if (!storage || typeof storage.setItem !== 'function') return;
    try {
        storage.setItem(GEOCODE_CACHE_KEY, JSON.stringify(cache));
    } catch (error) {
        // Storage may be unavailable (private mode) or full; geocoding keeps working without it.
    }
}

export function readGeocodeCacheEntry(cache, key, now = Date.now()) {
    const entry = cache[key];
    if (!entry || typeof entry !== 'object') return null;
    const ttl = entry.found ? GEOCODE_SUCCESS_TTL_MS : GEOCODE_FAILURE_TTL_MS;
    if (typeof entry.cachedAt !== 'number' || now - entry.cachedAt > ttl) return null;
    if (entry.found && (!Number.isFinite(entry.lat) || !Number.isFinite(entry.lng))) return null;
    const result = { found: Boolean(entry.found), lat: entry.lat, lng: entry.lng };
    if (entry.found && typeof entry.city === 'string' && entry.city.trim()) {
        result.city = entry.city.trim();
    }
    return result;
}

export function writeGeocodeCacheEntry(cache, key, result, storage = defaultStorage(), now = Date.now()) {
    const entry = { found: result.found, lat: result.lat, lng: result.lng, cachedAt: now };
    if (typeof result.city === 'string' && result.city.trim()) {
        entry.city = result.city.trim();
    }
    cache[key] = entry;
    saveGeocodeCache(cache, storage);
}

export function e2eCoordinateForAddress(address) {
    let hash = 0;
    for (let index = 0; index < address.length; index += 1) {
        hash = (hash * 31 + address.charCodeAt(index)) >>> 0;
    }
    const lat = 49 + (hash % 600) / 100;
    const lng = 15 + (Math.floor(hash / 600) % 800) / 100;
    return { lat, lng };
}

export async function fetchGeocodeCoordinate(address, { fetchImpl = defaultFetch, timeoutMs = GEOCODE_TIMEOUT_MS } = {}) {
    const controller = typeof AbortController !== 'undefined' ? new AbortController() : null;
    const timeout = controller ? setTimeout(() => controller.abort(), timeoutMs) : null;
    try {
        const url = `${NOMINATIM_ENDPOINT}?format=jsonv2&addressdetails=1&limit=1&q=${encodeURIComponent(address)}`;
        const response = await fetchImpl(url, {
            ...(controller ? { signal: controller.signal } : {}),
            headers: { Accept: 'application/json' }
        });
        if (!response || !response.ok) throw new Error(`Nominatim request failed with status ${response?.status}`);
        const data = await response.json();
        const match = Array.isArray(data) ? data[0] : null;
        if (!match) return null;
        const lat = Number(match.lat);
        const lng = Number(match.lon);
        if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
        const city = extractLocalityFromNominatim(match);
        return { lat, lng, city };
    } finally {
        if (timeout) clearTimeout(timeout);
    }
}

export function resetGeocodeRateLimit() {
    lastGeocodeStartedAt = 0;
}

// Resolves coordinates and (when available) the locality name for a free-form address
// using the shared cache first. Returns { lat, lng, city } or null. No request is made
// when a negative cache entry exists, when the browser is offline, or when geocoding fails.
export async function resolveGeocodeCoordinates(address, options = {}) {
    const {
        storage = defaultStorage(),
        fetchImpl = defaultFetch,
        e2e = false,
        online = true,
        now = () => Date.now(),
        sleep = ms => new Promise(resolve => setTimeout(resolve, ms)),
        minIntervalMs = GEOCODE_MIN_INTERVAL_MS,
        timeoutMs = GEOCODE_TIMEOUT_MS
    } = options;
    const key = normalizeGeocodeAddress(address);
    if (!key) return null;
    const cache = loadGeocodeCache(storage);
    const cached = readGeocodeCacheEntry(cache, key, now());
    if (cached) {
        return cached.found
            ? { lat: cached.lat, lng: cached.lng, city: cached.city || cityFromAddressText(address) }
            : null;
    }
    if (e2e) {
        const coordinate = e2eCoordinateForAddress(key);
        const city = cityFromAddressText(address);
        writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng, city }, storage, now());
        return { lat: coordinate.lat, lng: coordinate.lng, city };
    }
    if (!online) return null;
    const wait = Math.max(0, lastGeocodeStartedAt + minIntervalMs - now());
    if (wait > 0) await sleep(wait);
    lastGeocodeStartedAt = now();
    let coordinate = null;
    try {
        coordinate = await fetchGeocodeCoordinate(key, { fetchImpl, timeoutMs });
    } catch (error) {
        coordinate = null;
    }
    if (coordinate) {
        const city = coordinate.city || cityFromAddressText(address);
        writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng, city }, storage, now());
        return { lat: coordinate.lat, lng: coordinate.lng, city };
    }
    writeGeocodeCacheEntry(cache, key, { found: false }, storage, now());
    return null;
}
