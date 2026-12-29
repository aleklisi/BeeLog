import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const repoRoot = path.resolve(import.meta.dirname, '..', '..', '..');

function readRepoFile(relPath) {
    return fs.readFileSync(path.join(repoRoot, relPath), 'utf8');
}

test('firebaseAuth initializes without browserPopupRedirectResolver or signInWithPopup', () => {
    const src = readRepoFile('src/firebaseAuth.js')
        .replace(/\/\/.*$/gm, '')
        .replace(/\/\*[\s\S]*?\*\//g, '');
    assert.match(src, /initializeAuth\(/);
    assert.doesNotMatch(src, /browserPopupRedirectResolver/);
    assert.doesNotMatch(src, /signInWithPopup/);
    assert.doesNotMatch(src, /\bgetAuth\(/);
    assert.match(src, /connectAuthEmulator/);
    assert.match(src, /signInWithEmailAndPassword/);
});

test('entry graph modules do not statically import Firestore, Analytics, or apiaries.mjs', () => {
    for (const relPath of [
        'frontend/src/index.js',
        'frontend/src/js/auth.mjs',
        'frontend/src/js/subscriptions.mjs'
    ]) {
        const src = readRepoFile(relPath);
        const staticImports = src
            .split('\n')
            .filter((line) => /^\s*import\b/.test(line) && !/import\(/.test(line))
            .join('\n');
        assert.doesNotMatch(staticImports, /firebaseFirestore|firebaseAnalytics|firebase\.js|['"]\.\/apiaries\.mjs['"]/);
    }
});

test('frontend/index.html removes unused firestore preconnect and keeps at most 4 preconnect hints', () => {
    const html = readRepoFile('frontend/index.html');
    const preconnects = [...html.matchAll(/<link[^>]*rel=["']preconnect["'][^>]*>/gi)].map((m) => m[0]);
    assert.ok(preconnects.length <= 4, `Expected <= 4 preconnect hints, got ${preconnects.length}`);
    for (const tag of preconnects) {
        assert.doesNotMatch(tag, /firestore\.googleapis\.com/);
    }
});

test('built dist/ separates Firebase chunks and keeps Firestore/Analytics out of entry and auth', (t) => {
    const distDir = path.join(repoRoot, 'dist');
    const assetsDir = path.join(distDir, 'assets');
    if (!fs.existsSync(assetsDir)) {
        t.skip('dist/assets does not exist yet');
        return;
    }
    const files = fs.readdirSync(assetsDir);
    for (const prefix of ['firebase-core-', 'firebase-auth-', 'firebase-firestore-', 'firebase-analytics-']) {
        assert.ok(files.some((f) => f.startsWith(prefix) && f.endsWith('.js')), `Missing chunk ${prefix}*.js`);
    }

    const indexHtml = fs.readFileSync(path.join(distDir, 'index.html'), 'utf8');
    assert.doesNotMatch(indexHtml, /modulepreload[^>]*firebase-firestore-/);
    assert.doesNotMatch(indexHtml, /modulepreload[^>]*firebase-analytics-/);

    for (const pattern of [/^index-.*\.js\.map$/, /^firebase-core-.*\.js\.map$/, /^firebase-auth-.*\.js\.map$/]) {
        const mapFile = files.find((f) => pattern.test(f));
        assert.ok(mapFile, `Missing sourcemap matching ${pattern}`);
        const map = JSON.parse(fs.readFileSync(path.join(assetsDir, mapFile), 'utf8'));
        const forbidden = map.sources.filter((s) =>
            /firestore|analytics|re2js|webchannel|installations/i.test(s)
        );
        assert.deepEqual(forbidden, [], `Forbidden sources found in ${mapFile}: ${forbidden.join(', ')}`);
    }
});
