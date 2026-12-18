import { deleteApp, initializeApp } from 'firebase/app';
import { connectAuthEmulator, createUserWithEmailAndPassword, getAuth, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { addDoc, collection, connectFirestoreEmulator, deleteDoc, doc, getDoc, getDocs, getFirestore, limit, orderBy, query, runTransaction, setDoc, updateDoc, where } from 'firebase/firestore';

const projectId = 'demo-beelog';
const config = { apiKey: 'demo-api-key', authDomain: `${projectId}.firebaseapp.com`, projectId };
const ownerApp = initializeApp(config, 'owner-test');
const otherApp = initializeApp(config, 'other-test');
const ownerAuth = getAuth(ownerApp);
const otherAuth = getAuth(otherApp);
connectAuthEmulator(ownerAuth, 'http://127.0.0.1:9099', { disableWarnings: true });
connectAuthEmulator(otherAuth, 'http://127.0.0.1:9099', { disableWarnings: true });
const ownerDb = getFirestore(ownerApp);
const otherDb = getFirestore(otherApp);
connectFirestoreEmulator(ownerDb, '127.0.0.1', 8080);
connectFirestoreEmulator(otherDb, '127.0.0.1', 8080);

function assert(condition, message) {
    if (!condition) throw new Error(message);
}

async function denied(operation, message) {
    try {
        await operation();
    } catch (error) {
        assert(error.code === 'permission-denied', `${message}: expected permission-denied, got ${error.code}`);
        return;
    }
    throw new Error(`${message}: access unexpectedly succeeded`);
}

function encodeValue(value) {
    if (typeof value === 'boolean') return { booleanValue: value };
    if (typeof value === 'string') return { stringValue: value };
    if (value === null) return { nullValue: null };
    if (typeof value === 'number') return { integerValue: String(value) };
    if (Array.isArray(value)) return { arrayValue: { values: value.map(encodeValue) } };
    if (typeof value === 'object') return { mapValue: { fields: encodeFields(value) } };
    throw new Error(`Unsupported test value: ${String(value)}`);
}

function encodeFields(data) {
    return Object.fromEntries(Object.entries(data).map(([key, value]) => [key, encodeValue(value)]));
}

async function adminSetDoc(path, data) {
    const encodedPath = path.split('/').map(encodeURIComponent).join('/');
    const url = `http://127.0.0.1:8080/v1/projects/${projectId}/databases/(default)/documents/${encodedPath}`;
    const response = await fetch(url, {
        method: 'PATCH',
        headers: { Authorization: 'Bearer owner', 'Content-Type': 'application/json' },
        body: JSON.stringify({ fields: encodeFields(data) })
    });
    if (!response.ok) {
        throw new Error(`Admin seeding failed for ${path}: ${response.status} ${await response.text()}`);
    }
}

async function adminDeleteDoc(path) {
    const encodedPath = path.split('/').map(encodeURIComponent).join('/');
    const url = `http://127.0.0.1:8080/v1/projects/${projectId}/databases/(default)/documents/${encodedPath}`;
    const response = await fetch(url, { method: 'DELETE', headers: { Authorization: 'Bearer owner' } });
    if (!response.ok && response.status !== 404) {
        throw new Error(`Admin delete failed for ${path}: ${response.status} ${await response.text()}`);
    }
}

try {
    await createUserWithEmailAndPassword(ownerAuth, 'owner@beelog.test', 'test-password-123');
    await createUserWithEmailAndPassword(otherAuth, 'other@beelog.test', 'test-password-123');
    const ownerUid = ownerAuth.currentUser.uid;
    const otherUid = otherAuth.currentUser.uid;
    const collections = ['breederQueens', 'starterColonies', 'finisherColonies', 'rearingBatches'];

    // Allowlist enforcement: missing configuration denies protected access.
    await adminDeleteDoc('config/accessControl');
    await adminDeleteDoc('allowedEmails/owner@beelog.test');
    await adminDeleteDoc('allowedEmails/other@beelog.test');
    const apiaryRef = doc(ownerDb, 'pasieczyska', 'owner-apiary');
    await denied(
        () => setDoc(apiaryRef, { name: 'Owner apiary', adminId: ownerUid }),
        'Missing access-control configuration allowed a protected write'
    );

    // Malformed configuration (enabled is not a boolean) also denies access.
    await adminSetDoc('config/accessControl', { enabled: 'true' });
    await denied(
        () => setDoc(apiaryRef, { name: 'Owner apiary', adminId: ownerUid }),
        'Malformed access-control configuration allowed a protected write'
    );

    // Enabled allowlist with an empty list is fail-closed.
    await adminSetDoc('config/accessControl', { enabled: true });
    await denied(
        () => setDoc(apiaryRef, { name: 'Owner apiary', adminId: ownerUid }),
        'Enabled empty allowlist allowed a protected write'
    );

    // Allowlisted owner can read/write protected data; non-allowlisted user cannot.
    await adminSetDoc('allowedEmails/owner@beelog.test', {});
    await setDoc(apiaryRef, { name: 'Owner apiary', adminId: ownerUid });
    await denied(
        () => setDoc(doc(otherDb, 'pasieczyska', 'other-apiary'), { name: 'Other apiary', adminId: otherUid }),
        'Non-allowlisted user wrote protected data while allowlist was enabled'
    );
    await denied(
        () => getDoc(doc(otherDb, 'pasieczyska', 'owner-apiary')),
        'Non-allowlisted user read protected data while allowlist was enabled'
    );

    // Clients may read only their own allowlist doc and the access config, never write them.
    assert((await getDoc(doc(ownerDb, 'allowedEmails', 'owner@beelog.test'))).exists(), 'User could not read their own allowlist document');
    await denied(
        () => getDoc(doc(ownerDb, 'allowedEmails', 'other@beelog.test')),
        'User could read another email allowlist document'
    );
    const configRead = await getDoc(doc(otherDb, 'config', 'accessControl'));
    assert(configRead.data().enabled === true, 'Authenticated user could not read access-control configuration');
    await denied(
        () => setDoc(doc(ownerDb, 'config', 'accessControl'), { enabled: false }),
        'Client wrote access-control configuration'
    );
    await denied(
        () => setDoc(doc(ownerDb, 'allowedEmails', 'other@beelog.test'), {}),
        'Client wrote an allowlist entry'
    );
    await denied(
        () => deleteDoc(doc(ownerDb, 'allowedEmails', 'owner@beelog.test')),
        'Client deleted an allowlist entry'
    );

    // Explicitly disabled allowlist opens protected data to every signed-in user.
    await adminSetDoc('config/accessControl', { enabled: false });
    const otherTempRef = doc(otherDb, 'breederQueens', 'disabled-allowlist-record');
    await setDoc(otherTempRef, { userId: otherUid, kind: 'breederQueens' });
    assert((await getDoc(otherTempRef)).exists(), 'Disabled allowlist blocked a signed-in user');
    await deleteDoc(otherTempRef);

    // Restore enabled allowlist for the remaining rules matrix.
    await adminSetDoc('config/accessControl', { enabled: true, admin: 'admin@beelog.test' });

    await setDoc(apiaryRef, { name: 'Owner apiary', adminId: ownerUid });
    await updateDoc(apiaryRef, { name: 'Updated owner apiary' });
    assert((await getDoc(apiaryRef)).data().name === 'Updated owner apiary', 'Apiary owner could not update their apiary');
    assert((await getDoc(apiaryRef)).exists(), 'Apiary owner could not read their apiary');
    await denied(
        () => getDoc(doc(otherDb, 'pasieczyska', 'owner-apiary')),
        'Another user read an apiary they do not own'
    );
    await denied(
        () => updateDoc(doc(otherDb, 'pasieczyska', 'owner-apiary'), { name: 'Forged apiary name' }),
        'Another user updated an apiary they do not own'
    );
    await denied(
        () => setDoc(doc(otherDb, 'pasieczyska', 'forged-apiary'), { adminId: ownerUid }),
        'Another user created an apiary for someone else'
    );
    await denied(
        () => getDoc(doc(ownerDb, 'pasieczyska', 'owner-apiary', 'collaborators', otherUid)),
        'Client read a collaborator record'
    );

    const hiveRef = doc(ownerDb, 'hives', 'owner-hive');
    await setDoc(hiveRef, { apiaryId: 'owner-apiary', name: 'Owner hive' });
    assert((await getDoc(hiveRef)).exists(), 'Apiary owner could not read their hive');
    await denied(
        () => getDoc(doc(otherDb, 'hives', 'owner-hive')),
        'Another user read a hive belonging to someone else'
    );
    const noteRef = await addDoc(collection(ownerDb, 'hives', 'owner-hive', 'notes'), { text: 'Owner note' });
    assert((await getDoc(noteRef)).exists(), 'Apiary owner could not read their hive note');
    await denied(
        () => getDoc(doc(otherDb, 'hives', 'owner-hive', 'notes', noteRef.id)),
        'Another user read a note belonging to someone else'
    );

    for (const name of collections) {
        const ownerRef = doc(ownerDb, name, 'authorized-record');
        await setDoc(ownerRef, { userId: ownerUid, kind: name });
        assert((await getDoc(ownerRef)).exists(), `${name}: owner could not read their document`);

        await denied(
            () => getDoc(doc(otherDb, name, 'authorized-record')),
            `${name}: another user read an owner's document`
        );
        await denied(
            () => setDoc(doc(otherDb, name, 'cross-user-write'), { userId: ownerUid }),
            `${name}: another user wrote to an owner's collection`
        );
    }

    const sequenceRef = doc(ownerDb, 'users', ownerUid, 'rearingSequences', '2026');
    await setDoc(sequenceRef, { year: 2026, lastNumber: 0 });
    const allocations = await Promise.all(['batch-a', 'batch-b'].map((batchId) => runTransaction(ownerDb, async (transaction) => {
        const current = await transaction.get(sequenceRef);
        const nextNumber = (current.exists() ? current.data().lastNumber : 0) + 1;
        transaction.set(sequenceRef, { year: 2026, lastNumber: nextNumber });
        transaction.set(doc(ownerDb, 'rearingBatches', batchId), { userId: ownerUid, number: `2026/${String(nextNumber).padStart(2, '0')}` });
        return nextNumber;
    })));
    assert(new Set(allocations).size === 2, 'Concurrent batch allocations reused a sequence number');
    assert((await getDoc(sequenceRef)).data().lastNumber === 2, 'Concurrent batch allocations lost a sequence update');

    const starterRef = doc(ownerDb, 'starterColonies', 'contended-starter');
    await setDoc(starterRef, { userId: ownerUid, availability: 'PUSTY' });
    const reservations = await Promise.allSettled(['reservation-a', 'reservation-b'].map((batchId) => runTransaction(ownerDb, async (transaction) => {
        const starter = await transaction.get(starterRef);
        if (!starter.exists() || starter.data().availability !== 'PUSTY' || starter.data().activeBatchId) {
            throw new Error('Starter is already reserved');
        }
        transaction.update(starterRef, { availability: 'ZAJETY', activeBatchId: batchId });
        transaction.set(doc(ownerDb, 'rearingBatches', batchId), { userId: ownerUid, status: 'W_STARTERZE', starterColonyId: 'contended-starter' });
    })));
    assert(reservations.filter((result) => result.status === 'fulfilled').length === 1, 'Concurrent starter reservation did not have exactly one winner');
    const winnerId = (await getDoc(starterRef)).data().activeBatchId;
    assert((await getDoc(doc(ownerDb, 'rearingBatches', winnerId))).exists(), 'Starter reservation committed without its batch record');
    const loserId = winnerId === 'reservation-a' ? 'reservation-b' : 'reservation-a';
    const ownerBatches = await getDocs(query(collection(ownerDb, 'rearingBatches'), where('userId', '==', ownerUid)));
    assert(!ownerBatches.docs.some((batch) => batch.id === loserId), 'Losing reservation left a partial batch record');

    const ownerRef = doc(ownerDb, 'users', ownerUid);
    const publicRef = doc(ownerDb, 'publicProfiles', 'owner-apiary-profile');
    await runTransaction(ownerDb, async (transaction) => {
        transaction.set(ownerRef, { publicProfileSlug: 'owner-apiary-profile' });
        transaction.set(publicRef, {
            slug: 'owner-apiary-profile', displayName: 'Owner apiary',
            descriptionMarkdown: '', published: true, updatedAt: new Date()
        });
    });
    await signOut(otherAuth);
    const publicRead = await getDoc(doc(otherDb, 'publicProfiles', 'owner-apiary-profile'));
    assert(publicRead.exists(), 'Another user could not read a published profile');
    assert(!('ownerUid' in publicRead.data()), 'Public profile exposed its owner UID');
    const directory = await getDocs(query(collection(otherDb, 'publicProfiles'), where('published', '==', true), orderBy('updatedAt', 'desc'), limit(100)));
    assert(directory.docs.some(profile => profile.id === 'owner-apiary-profile'), 'Published profile was missing from the indexed directory query');
    await denied(() => getDoc(doc(otherDb, 'users', ownerUid)), 'Another user read the private profile ownership pointer');
    await signInWithEmailAndPassword(otherAuth, 'other@beelog.test', 'test-password-123');
    await denied(
        () => setDoc(doc(otherDb, 'users', otherUid), { publicProfileSlug: 'owner-apiary-profile' }),
        'Another user claimed an existing public profile'
    );

    await updateDoc(publicRef, { published: false });
    assert((await getDoc(publicRef)).exists(), 'Owner could not read their own draft');
    await denied(
        () => getDoc(doc(otherDb, 'publicProfiles', 'owner-apiary-profile')),
        'Another user read an unpublished profile'
    );

    await runTransaction(ownerDb, async (transaction) => {
        const newRef = doc(ownerDb, 'publicProfiles', 'owner-renamed-profile');
        transaction.set(newRef, {
            slug: 'owner-renamed-profile', displayName: 'Owner apiary',
            descriptionMarkdown: '', published: true, updatedAt: new Date()
        });
        transaction.update(ownerRef, { publicProfileSlug: 'owner-renamed-profile' });
        transaction.delete(publicRef);
    });
    assert(!(await getDoc(publicRef)).exists(), 'Slug migration did not remove the previous profile');
    assert((await getDoc(doc(ownerDb, 'publicProfiles', 'owner-renamed-profile'))).exists(), 'Slug migration did not create the new profile');
    await deleteDoc(doc(ownerDb, 'publicProfiles', 'owner-renamed-profile'));
    await updateDoc(ownerRef, { publicProfileSlug: null });
    assert((await getDoc(apiaryRef)).exists(), 'Deleting a public profile also deleted the owner apiary');

    await signOut(ownerAuth);
    await denied(
        () => getDoc(doc(ownerDb, 'breederQueens', 'authorized-record')),
        'Unauthenticated user read a queen-rearing document'
    );
    await signOut(otherAuth);
    console.log('Firestore apiary, hive, note, queen-rearing, and public profile rules passed.');
} finally {
    await deleteApp(ownerApp);
    await deleteApp(otherApp);
}
