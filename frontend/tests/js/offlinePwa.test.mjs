import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {
    BYPASSED_HOST_SUFFIXES,
    buildPrecacheList,
    computeCacheVersion,
    generateServiceWorkerSource,
    writeServiceWorker
} from '../../../scripts/generate-sw.mjs';

const repoRoot = path.resolve(import.meta.dirname, '..', '..', '..');

test('public/manifest.webmanifest is valid and references existing icons', () => {
    const manifestPath = path.join(repoRoot, 'public', 'manifest.webmanifest');
    const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
    assert.equal(manifest.display, 'standalone');
    assert.equal(manifest.start_url, '/');
    assert.ok(manifest.name);
    assert.ok(manifest.short_name);
    assert.ok(manifest.theme_color);
    assert.ok(manifest.background_color);
    const sizes = manifest.icons.map((i) => i.sizes);
    assert.ok(sizes.includes('192x192'));
    assert.ok(sizes.includes('512x512'));
    assert.ok(manifest.icons.some((i) => i.purpose === 'maskable'));
    for (const icon of manifest.icons) {
        const iconPath = path.join(repoRoot, 'public', icon.src.replace(/^\//, ''));
        assert.ok(fs.existsSync(iconPath), `Missing icon file: ${icon.src}`);
    }
});

test('frontend/index.html links manifest and theme-color', () => {
    const html = fs.readFileSync(path.join(repoRoot, 'frontend', 'index.html'), 'utf8');
    assert.match(html, /<link[^>]*rel=["']manifest["'][^>]*href=["']\/manifest\.webmanifest["']/i);
    assert.match(html, /<meta[^>]*name=["']theme-color["']/i);
});

test('firebase.json sets Cache-Control: no-cache for /sw.js and /manifest.webmanifest', () => {
    const config = JSON.parse(fs.readFileSync(path.join(repoRoot, 'firebase.json'), 'utf8'));
    const headers = config.hosting.headers;
    for (const source of ['/sw.js', '/manifest.webmanifest']) {
        const rule = headers.find((h) => h.source === source);
        assert.ok(rule, `Missing header rule for ${source}`);
        const cc = rule.headers.find((h) => h.key.toLowerCase() === 'cache-control');
        assert.equal(cc?.value, 'no-cache');
    }
});

test('generate-sw precaches shell assets, excludes sourcemaps, and bypasses external APIs', () => {
    const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'beelog-sw-test-'));
    try {
        fs.mkdirSync(path.join(tmpDir, 'assets'), { recursive: true });
        fs.mkdirSync(path.join(tmpDir, 'icons'), { recursive: true });
        fs.writeFileSync(path.join(tmpDir, 'index.html'), '<html></html>');
        fs.writeFileSync(path.join(tmpDir, 'manifest.webmanifest'), '{}');
        fs.writeFileSync(path.join(tmpDir, 'icons', 'icon-192.png'), 'png');
        fs.writeFileSync(path.join(tmpDir, 'assets', 'index-abc.js'), 'js');
        fs.writeFileSync(path.join(tmpDir, 'assets', 'index-abc.js.map'), '{}');
        fs.writeFileSync(path.join(tmpDir, 'assets', 'index-abc.css'), 'css');

        const precacheUrls = buildPrecacheList(tmpDir);
        assert.ok(precacheUrls.includes('/'));
        assert.ok(precacheUrls.includes('/index.html'));
        assert.ok(precacheUrls.includes('/manifest.webmanifest'));
        assert.ok(precacheUrls.includes('/icons/icon-192.png'));
        assert.ok(precacheUrls.includes('/assets/index-abc.js'));
        assert.ok(precacheUrls.includes('/assets/index-abc.css'));
        assert.ok(!precacheUrls.some((u) => u.endsWith('.map')), 'Sourcemaps must not be precached');

        const version = computeCacheVersion(precacheUrls);
        assert.equal(version.length, 12);

        const source = generateServiceWorkerSource({ version, precacheUrls });
        assert.match(source, /SKIP_WAITING/);
        assert.match(source, /caches\.match\('\/index\.html'\)/);
        for (const host of ['googleapis.com', 'firebaseio.com', 'api.trello.com', 'nominatim.openstreetmap.org']) {
            assert.ok(BYPASSED_HOST_SUFFIXES.includes(host), `Missing bypassed host: ${host}`);
        }

        const written = writeServiceWorker(tmpDir);
        assert.ok(fs.existsSync(written.target));
    } finally {
        fs.rmSync(tmpDir, { recursive: true, force: true });
    }
});

test('src/firebaseFirestore.js configures persistentLocalCache with memoryLocalCache fallback', () => {
    const src = fs.readFileSync(path.join(repoRoot, 'src', 'firebaseFirestore.js'), 'utf8');
    assert.match(src, /initializeFirestore/);
    assert.match(src, /persistentLocalCache/);
    assert.match(src, /persistentMultipleTabManager/);
    assert.match(src, /memoryLocalCache/);
    assert.match(src, /clearIndexedDbPersistence/);
    assert.match(src, /catch \(error\)/);
});

test('createFirestoreInstance falls back to memoryLocalCache when persistent cache throws', () => {
    const src = fs.readFileSync(path.join(repoRoot, 'src', 'firebaseFirestore.js'), 'utf8');
    const fnMatch = src.match(/export function createFirestoreInstance[\s\S]*?\n\}/);
    assert.ok(fnMatch, 'createFirestoreInstance function must exist');

    const body = fnMatch[0]
        .replace(/^export\s+/, '')
        .replace(/import\.meta\.env\.VITE_USE_EMULATOR\s*===\s*"true"/, 'false');
    const createFirestoreInstance = new Function(
        'initializeFirestore',
        'persistentLocalCache',
        'persistentMultipleTabManager',
        'memoryLocalCache',
        `${body}; return createFirestoreInstance;`
    )(() => {}, () => {}, () => {}, () => {});

    const warnings = [];
    const calls = [];
    const result = createFirestoreInstance(
        { name: 'mock-app' },
        {
            useEmulator: false,
            isE2E: false,
            persistentCache: (cfg) => ({ kind: 'persistent', cfg }),
            multiTabManager: () => ({ kind: 'multi-tab' }),
            memoryCache: () => ({ kind: 'memory' }),
            logger: { warn: (...args) => warnings.push(args.join(' ')) },
            init: (_app, options) => {
                calls.push(options.localCache.kind);
                if (options.localCache.kind === 'persistent') {
                    throw new Error('IndexedDB unavailable');
                }
                return { mockDb: true, cache: options.localCache.kind };
            }
        }
    );

    assert.deepEqual(calls, ['persistent', 'memory']);
    assert.equal(result.persistenceMode, 'memory');
    assert.equal(result.db.cache, 'memory');
    assert.equal(warnings.length, 1);
    assert.match(warnings[0], /memoryLocalCache/);
});
