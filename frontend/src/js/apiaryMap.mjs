import { savedLanguage } from './auth.mjs';

let app;
let leafletPromise = null;
let leafletLib = null;

function loadLeaflet() {
    if (!leafletPromise) {
        leafletPromise = Promise.all([
            import('leaflet'),
            import('leaflet/dist/leaflet.css')
        ]).then(([mod]) => {
            leafletLib = mod.default || mod;
            return leafletLib;
        });
    }
    return leafletPromise;
}

// ---------------------------------------------------------------------------
// Apiary map: address geocoding (Nominatim/OpenStreetMap) + Leaflet markers.
// Addresses are geocoded client-side, one request per second, cached in
// localStorage, and rendered progressively as results arrive.
// ---------------------------------------------------------------------------

const GEOCODE_CACHE_KEY = 'beelog_geocode_cache_v1';
const GEOCODE_SUCCESS_TTL_MS = 30 * 24 * 60 * 60 * 1000;
const GEOCODE_FAILURE_TTL_MS = 24 * 60 * 60 * 1000;
const GEOCODE_MIN_INTERVAL_MS = 1100;
const GEOCODE_TIMEOUT_MS = 10000;
const NOMINATIM_ENDPOINT = 'https://nominatim.openstreetmap.org/search';

let apiaryMapInstance = null;
let apiaryMarkerLayer = null;
let apiaryMapGeneration = 0;
let apiaryMapInitGeneration = 0;
let lastGeocodeStartedAt = 0;
let lastMarkerCount = -1;
let pendingMapLocations = null;

function normalizeGeocodeAddress(value) {
    return String(value || '').trim().replace(/\s+/g, ' ').toLowerCase();
}

function loadGeocodeCache() {
    try {
        const raw = localStorage.getItem(GEOCODE_CACHE_KEY);
        if (!raw) return {};
        const parsed = JSON.parse(raw);
        if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return {};
        return parsed;
    } catch (error) {
        try { localStorage.removeItem(GEOCODE_CACHE_KEY); } catch (ignored) {}
        return {};
    }
}

function saveGeocodeCache(cache) {
    try {
        localStorage.setItem(GEOCODE_CACHE_KEY, JSON.stringify(cache));
    } catch (error) {
        // Storage may be unavailable (private mode) or full; the map keeps working without it.
    }
}

function readGeocodeCacheEntry(cache, key) {
    const entry = cache[key];
    if (!entry || typeof entry !== 'object') return null;
    const ttl = entry.found ? GEOCODE_SUCCESS_TTL_MS : GEOCODE_FAILURE_TTL_MS;
    if (typeof entry.cachedAt !== 'number' || Date.now() - entry.cachedAt > ttl) return null;
    if (entry.found && (!Number.isFinite(entry.lat) || !Number.isFinite(entry.lng))) return null;
    return { found: Boolean(entry.found), lat: entry.lat, lng: entry.lng };
}

function writeGeocodeCacheEntry(cache, key, result) {
    cache[key] = { found: result.found, lat: result.lat, lng: result.lng, cachedAt: Date.now() };
    saveGeocodeCache(cache);
}

function e2eCoordinateForAddress(address) {
    let hash = 0;
    for (let index = 0; index < address.length; index += 1) {
        hash = (hash * 31 + address.charCodeAt(index)) >>> 0;
    }
    const lat = 49 + (hash % 600) / 100;
    const lng = 15 + (Math.floor(hash / 600) % 800) / 100;
    return { lat, lng };
}

async function fetchGeocodeCoordinate(address) {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), GEOCODE_TIMEOUT_MS);
    try {
        const url = `${NOMINATIM_ENDPOINT}?format=jsonv2&limit=1&q=${encodeURIComponent(address)}`;
        const response = await fetch(url, { signal: controller.signal, headers: { Accept: 'application/json' } });
        if (!response.ok) throw new Error(`Nominatim request failed with status ${response.status}`);
        const data = await response.json();
        const match = Array.isArray(data) ? data[0] : null;
        if (!match) return null;
        const lat = Number(match.lat);
        const lng = Number(match.lon);
        if (!Number.isFinite(lat) || !Number.isFinite(lng)) return null;
        return { lat, lng };
    } finally {
        clearTimeout(timeout);
    }
}

function startApiaryGeocoding(candidates) {
    const generation = (apiaryMapGeneration += 1);
    const safeCandidates = Array.isArray(candidates)
        ? candidates.filter(candidate => normalizeGeocodeAddress(candidate.addressText) !== '')
        : [];
    const cache = loadGeocodeCache();
    const results = new Map();
    const queue = [];
    const queued = new Set();

    const emitSnapshot = () => {
        if (generation !== apiaryMapGeneration) return;
        const locations = [];
        let failed = 0;
        safeCandidates.forEach(candidate => {
            const key = normalizeGeocodeAddress(candidate.addressText);
            if (!results.has(key)) return;
            const result = results.get(key);
            if (result) {
                locations.push({
                    slug: candidate.slug,
                    displayName: candidate.displayName,
                    addressText: candidate.addressText,
                    lat: result.lat,
                    lng: result.lng
                });
            } else {
                failed += 1;
            }
        });
        const pending = Math.max(0, safeCandidates.length - locations.length - failed);
        app.ports.apiaryMapLocationsReceived.send({ locations, pending, failed });
    };

    safeCandidates.forEach(candidate => {
        const key = normalizeGeocodeAddress(candidate.addressText);
        if (results.has(key) || queued.has(key)) return;
        const cached = readGeocodeCacheEntry(cache, key);
        if (cached) {
            results.set(key, cached.found ? { lat: cached.lat, lng: cached.lng } : null);
        } else {
            queue.push(key);
            queued.add(key);
        }
    });

    emitSnapshot();

    const runQueue = async () => {
        for (const key of queue) {
            if (generation !== apiaryMapGeneration) return;
            if (window.__E2E__) {
                const coordinate = e2eCoordinateForAddress(key);
                results.set(key, coordinate);
                writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng });
                emitSnapshot();
                continue;
            }
            const wait = Math.max(0, lastGeocodeStartedAt + GEOCODE_MIN_INTERVAL_MS - Date.now());
            if (wait > 0) await new Promise(resolve => setTimeout(resolve, wait));
            if (generation !== apiaryMapGeneration) return;
            lastGeocodeStartedAt = Date.now();
            let coordinate = null;
            try {
                coordinate = await fetchGeocodeCoordinate(key);
            } catch (error) {
                coordinate = null;
            }
            if (generation !== apiaryMapGeneration) return;
            if (coordinate) {
                results.set(key, coordinate);
                writeGeocodeCacheEntry(cache, key, { found: true, lat: coordinate.lat, lng: coordinate.lng });
            } else {
                results.set(key, null);
                writeGeocodeCacheEntry(cache, key, { found: false });
            }
            emitSnapshot();
        }
    };

    runQueue();
}

function waitForMapElement(attempts = 120) {
    return new Promise(resolve => {
        const tick = remaining => {
            const element = document.getElementById('public-directory-map');
            if (element) return resolve(element);
            if (remaining <= 0) return resolve(null);
            requestAnimationFrame(() => tick(remaining - 1));
        };
        tick(attempts);
    });
}

function createApiaryMarkerIcon(L) {
    const marker = document.createElement('span');
    marker.className = 'apiary-map-marker';
    marker.setAttribute('aria-hidden', 'true');
    marker.textContent = '🐝';
    return L.divIcon({ className: 'apiary-map-div-icon', html: marker, iconSize: [28, 28], iconAnchor: [14, 14], popupAnchor: [0, -14] });
}

function createApiaryPopup(location) {
    const wrapper = document.createElement('div');
    wrapper.className = 'apiary-map-popup';
    const title = document.createElement('strong');
    title.textContent = location.displayName;
    wrapper.appendChild(title);
    if (location.addressText) {
        const address = document.createElement('div');
        address.textContent = location.addressText;
        wrapper.appendChild(address);
    }
    const link = document.createElement('a');
    link.href = `/${location.slug}`;
    link.dataset.publicPath = `/${location.slug}`;
    link.textContent = savedLanguage === 'en' ? 'View profile' : 'Zobacz profil';
    wrapper.appendChild(link);
    return wrapper;
}

function updateApiaryMarkers(locations) {
    const safeLocations = Array.isArray(locations)
        ? locations.filter(location => Number.isFinite(location.lat) && Number.isFinite(location.lng))
        : [];
    if (!apiaryMapInstance || !apiaryMarkerLayer || !leafletLib) {
        pendingMapLocations = locations;
        return;
    }
    const L = leafletLib;
    apiaryMarkerLayer.clearLayers();
    const bounds = [];
    const markerReport = [];
    safeLocations.forEach(location => {
        const point = [location.lat, location.lng];
        const marker = L.marker(point, { icon: createApiaryMarkerIcon(L), title: location.displayName, alt: location.displayName, keyboard: true });
        marker.bindPopup(createApiaryPopup(location));
        marker.addTo(apiaryMarkerLayer);
        const element = marker.getElement();
        if (element) element.dataset.testid = 'public-directory-map-mark';
        bounds.push(point);
        markerReport.push({ slug: location.slug, lat: location.lat, lng: location.lng });
    });
    window.__E2E_MAP__ = { markers: markerReport };
    if (bounds.length > 0 && bounds.length !== lastMarkerCount) {
        apiaryMapInstance.fitBounds(L.latLngBounds(bounds), { padding: [24, 24], maxZoom: 12 });
    }
    lastMarkerCount = safeLocations.length;
    pendingMapLocations = null;
}

export function register(ctx) {
    app = ctx.app;
app.ports.jsGeocodeApiaryAddresses?.subscribe(candidates => {
    startApiaryGeocoding(candidates);
});

app.ports.jsInitApiaryMap?.subscribe(async () => {
    const initGeneration = (apiaryMapInitGeneration += 1);
    const [container, L] = await Promise.all([waitForMapElement(), loadLeaflet()]);
    if (!container || initGeneration !== apiaryMapInitGeneration) return;
    if (apiaryMapInstance && apiaryMapInstance.getContainer() === container) return;
    if (apiaryMapInstance) {
        apiaryMapInstance.remove();
        apiaryMapInstance = null;
    }
    lastMarkerCount = -1;
    apiaryMapInstance = L.map(container, { scrollWheelZoom: false, worldCopyJump: true }).setView([52.1, 19.4], 6);
    if (!window.__E2E__) {
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        }).addTo(apiaryMapInstance);
    }
    apiaryMarkerLayer = L.layerGroup().addTo(apiaryMapInstance);
    if (pendingMapLocations) {
        const locations = pendingMapLocations;
        pendingMapLocations = null;
        updateApiaryMarkers(locations);
    }
});

app.ports.jsUpdateApiaryMap?.subscribe(locations => {
    updateApiaryMarkers(locations);
});

app.ports.jsClearApiaryMap?.subscribe(() => {
    apiaryMapGeneration += 1;
    apiaryMapInitGeneration += 1;
    if (apiaryMapInstance) {
        apiaryMapInstance.remove();
        apiaryMapInstance = null;
    }
    apiaryMarkerLayer = null;
    lastMarkerCount = -1;
    pendingMapLocations = null;
    window.__E2E_MAP__ = { markers: [] };
});
}
