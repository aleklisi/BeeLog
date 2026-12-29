import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { buildArdManifest, writeArdManifests } from '../../../scripts/generate-ard-manifest.mjs';

function assertValidManifest(manifest, expectedUrl) {
    assert.equal(manifest.specVersion, '1.0');
    assert.equal(typeof manifest.host?.displayName, 'string');
    assert.ok(Array.isArray(manifest.entries) && manifest.entries.length > 0);
    const entry = manifest.entries[0];
    assert.match(entry.identifier, /^urn:air:/);
    assert.match(entry.type, /^application\//);
    assert.notEqual(entry.type, 'text/html');
    assert.equal(entry.url, expectedUrl);
    assert.ok(Array.isArray(entry.representativeQueries));
    assert.ok(entry.representativeQueries.length >= 2 && entry.representativeQueries.length <= 5);
}

test('buildArdManifest generates dev manifest with absolute URL', () => {
    const manifest = buildArdManifest({ VITE_FIREBASE_ENV: 'dev' });
    assertValidManifest(manifest, 'https://beelog-4ec14.web.app/nasze-pasieki');
});

test('buildArdManifest defaults to dev manifest when env is unset', () => {
    const manifest = buildArdManifest({});
    assertValidManifest(manifest, 'https://beelog-4ec14.web.app/nasze-pasieki');
});

test('buildArdManifest generates prod manifest with absolute URL', () => {
    const manifest = buildArdManifest({ VITE_FIREBASE_ENV: 'prod' });
    assertValidManifest(manifest, 'https://bee-log-prod.web.app/nasze-pasieki');
});

test('writeArdManifests writes identical ard.json and legacy ai-catalog aliases', () => {
    const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'beelog-ard-'));
    try {
        writeArdManifests(tmpDir, { VITE_FIREBASE_ENV: 'prod' });
        const ard = fs.readFileSync(path.join(tmpDir, '.well-known', 'ard.json'), 'utf8');
        const wellKnownAlias = fs.readFileSync(path.join(tmpDir, '.well-known', 'ai-catalog.json'), 'utf8');
        const rootAlias = fs.readFileSync(path.join(tmpDir, 'ai-catalog.json'), 'utf8');

        assert.equal(wellKnownAlias, ard);
        assert.equal(rootAlias, ard);
        assertValidManifest(JSON.parse(ard), 'https://bee-log-prod.web.app/nasze-pasieki');
    } finally {
        fs.rmSync(tmpDir, { recursive: true, force: true });
    }
});
