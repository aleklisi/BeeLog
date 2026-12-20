import test from 'node:test';
import assert from 'node:assert/strict';
import { mapUlikData, mapUlikDoc } from '../../src/js/ulikMapper.mjs';

const base = {
    apiaryId: 'apiary-1',
    name: 'Ulik Test',
    hiveType: 'Mini plus',
    hasQueen: false,
    queen: { breedLine: '', hasOpalit: false, color: '', number: '' },
    state: 'bezmatek',
    expectedHatchDate: '',
    expectedMatingDate: '',
    queenIntroducedAt: null,
    nfcLink: '',
    order: 3,
    history: []
};

test('mapUlikData preserves chambers and chambersCount', () => {
    const chambers = [
        { id: 'c-a', label: 'Komora A', state: 'bezmatek', queen: { breedLine: '', hasOpalit: false, color: '', number: '' }, expectedHatchDate: '', expectedMatingDate: '', history: [] },
        { id: 'c-b', label: 'Komora B', state: 'pnu', queen: { breedLine: 'Carnica', hasOpalit: true, color: 'czerwony', number: '7' }, expectedHatchDate: '', expectedMatingDate: '', history: [] }
    ];
    const mapped = mapUlikData({ ...base, chambers, chambersCount: 2 }, 'ulik-1', 'apiary-1', 'https://beelog.test/');
    assert.equal(mapped.id, 'ulik-1');
    assert.equal(mapped.apiaryId, 'apiary-1');
    assert.equal(mapped.chambers, chambers);
    assert.equal(mapped.chambersCount, 2);
    assert.equal(mapped.order, 3);
    assert.equal(mapped.nfcLink, 'https://beelog.test/#ulik/apiary-1/ulik-1');
});

test('mapUlikData falls back to chambers.length when chambersCount is missing', () => {
    const chambers = [{ id: 'c-a' }, { id: 'c-b' }];
    const mapped = mapUlikData({ ...base, chambers }, 'ulik-2', 'apiary-1', 'https://beelog.test/');
    assert.equal(mapped.chambers, chambers);
    assert.equal(mapped.chambersCount, 2);
});

test('mapUlikData does not invent chambers for legacy documents', () => {
    const mapped = mapUlikData({ ...base, chambersCount: undefined }, 'ulik-3', 'apiary-1', 'https://beelog.test/');
    assert.equal(mapped.chambers, undefined);
    assert.equal(mapped.chambersCount, undefined);
});

test('mapUlikDoc reads the document snapshot', () => {
    const docSnap = {
        id: 'ulik-4',
        data: () => ({ ...base, chambers: [{ id: 'c-a' }], chambersCount: 1 })
    };
    const mapped = mapUlikDoc(docSnap, 'apiary-1', 'https://beelog.test/');
    assert.equal(mapped.id, 'ulik-4');
    assert.equal(mapped.chambersCount, 1);
    assert.equal(mapped.chambers.length, 1);
});