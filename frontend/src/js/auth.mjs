import { app as firebaseApp, auth, db, googleClientId, getAnalytics, isSupported, logEvent, setAnalyticsCollectionEnabled, setUserProperties, signOut, deleteUser, collection, doc, getDoc, updateDoc, deleteDoc, deleteField, query, where, getDocs, runTransaction } from '../../../src/firebase.js';
import { GoogleAuthProvider, onAuthStateChanged, signInWithCredential } from 'firebase/auth';
import { getE2EState, saveE2EState } from './e2eState.mjs';
import { releaseAllSubscriptions } from './subscriptions.mjs';
import { resetQueenRearingState } from './queenRearing.mjs';

let app;

let isFirebaseAuthenticated = Boolean(auth.currentUser);

function renderGoogleSignInButton() {
    const container = document.getElementById('google-signin-button');
    if (!container || isFirebaseAuthenticated || !window.google?.accounts?.id) return;
    if (container.dataset.googleButtonRendered === 'true' && container.childElementCount > 0) return;

    window.google.accounts.id.initialize({
        client_id: googleClientId,
        callback: async ({ credential }) => {
            try {
                const firebaseCredential = GoogleAuthProvider.credential(credential);
                await signInWithCredential(auth, firebaseCredential);
            } catch (error) {
                app.ports.operationError.send(error.message);
            }
        }
    });
    window.google.accounts.id.renderButton(container, {
        type: 'standard',
        theme: 'filled_blue',
        size: 'large',
        text: 'signin_with',
        shape: 'rectangular',
        logo_alignment: 'left',
        locale: savedLanguage === 'en' ? 'en' : 'pl'
    });
    container.dataset.googleButtonRendered = 'true';
}

new MutationObserver(renderGoogleSignInButton).observe(document.getElementById('app'), {
    childList: true,
    subtree: true
});
renderGoogleSignInButton();
document.querySelector('script[src="https://accounts.google.com/gsi/client"]')?.addEventListener('load', renderGoogleSignInButton);

export const savedDarkMode = localStorage.getItem('beelog_darkMode') === 'true';
export const savedLanguage = localStorage.getItem('beelog_language') === 'en' ? 'en' : 'pl';

export function applyDarkMode(enabled) {
    document.documentElement.classList.toggle('dark', Boolean(enabled));
}

applyDarkMode(savedDarkMode);

let savedConsent = null;
try {
    const rawConsent = localStorage.getItem('beelog_consent');
    if (rawConsent) savedConsent = JSON.parse(rawConsent);
} catch (e) {}
export const consentDecided = savedConsent !== null && typeof savedConsent === 'object';
export const consentAnalytics = savedConsent ? Boolean(savedConsent.analytics) : false;

let analyticsInstance = null;
let analyticsInitPromise = null;
let latestAnalyticsConsent = consentAnalytics;
let latestUserProperties = {
    app_language: savedLanguage,
    uses_queen_rearing: 'false',
    uses_mating_hives: 'false',
    uses_commercial_hives: 'false'
};
const analyticsEventsLog = [];
let analyticsLastUserProperties = null;
window.__beelogAnalyticsEvents = analyticsEventsLog;
window.__beelogAnalyticsUserProperties = () => analyticsLastUserProperties;

function trackAnalyticsEvent(eventName, params) {
    if (!latestAnalyticsConsent || !analyticsInstance) return;
    try {
        const safeParams = params && typeof params === 'object' ? { ...params } : {};
        logEvent(analyticsInstance, eventName, safeParams);
        analyticsEventsLog.push({ eventName, params: safeParams });
    } catch (e) {}
}

function setAnalyticsUserProperties(props) {
    if (!props || typeof props !== 'object') return;
    latestUserProperties = { ...latestUserProperties, ...props };
    if (!latestAnalyticsConsent || !analyticsInstance) return;
    try {
        setUserProperties(analyticsInstance, latestUserProperties);
        analyticsLastUserProperties = { ...latestUserProperties };
    } catch (e) {}
}

async function syncAnalyticsConsent(enabled) {
    const shouldEnable = Boolean(enabled);
    latestAnalyticsConsent = shouldEnable;
    if (shouldEnable) {
        if (!analyticsInstance) {
            if (!analyticsInitPromise) {
                analyticsInitPromise = isSupported()
                    .then(supported => (supported ? getAnalytics(firebaseApp) : null))
                    .catch(() => null);
            }
            analyticsInstance = await analyticsInitPromise;
        }
        if (analyticsInstance) {
            try {
                setAnalyticsCollectionEnabled(analyticsInstance, latestAnalyticsConsent);
            } catch (e) {}
            setAnalyticsUserProperties(latestUserProperties);
        }
    } else if (analyticsInstance) {
        try {
            setAnalyticsCollectionEnabled(analyticsInstance, false);
        } catch (e) {}
    }
    window.__beelogAnalyticsState = {
        initialized: Boolean(analyticsInstance),
        collectionEnabled: Boolean(analyticsInstance && latestAnalyticsConsent)
    };
}

syncAnalyticsConsent(consentAnalytics);

export function register(ctx) {
    app = ctx.app;
    renderGoogleSignInButton();
if (app.ports && app.ports.jsSaveConsent) {
    app.ports.jsSaveConsent.subscribe(consent => {
        const analyticsEnabled = Boolean(consent.analytics);
        localStorage.setItem('beelog_consent', JSON.stringify({
            necessary: true,
            analytics: analyticsEnabled,
            decidedAt: new Date().toISOString()
        }));
        syncAnalyticsConsent(analyticsEnabled);
    });
}

if (app.ports && app.ports.jsTrackAnalyticsEvent) {
    app.ports.jsTrackAnalyticsEvent.subscribe(({ eventName, params }) => {
        trackAnalyticsEvent(eventName, params);
    });
}

if (app.ports && app.ports.jsSetAnalyticsUserProperties) {
    app.ports.jsSetAnalyticsUserProperties.subscribe(props => {
        setAnalyticsUserProperties({
            app_language: props.appLanguage === 'en' ? 'en' : 'pl',
            uses_queen_rearing: String(props.usesQueenRearing),
            uses_mating_hives: String(props.usesMatingHives),
            uses_commercial_hives: String(props.usesCommercialHives)
        });
    });
}


function normalizeEmail(email) {
    return String(email || '').trim().toLowerCase();
}

async function resolveRealAccess(user) {
    const email = user.email || '';
    let configSnap;
    try {
        configSnap = await getDoc(doc(db, 'config', 'accessControl'));
    } catch (error) {
        return { status: 'config-error', email, adminEmail: '' };
    }
    if (!configSnap.exists()) {
        return { status: 'config-error', email, adminEmail: '' };
    }
    const config = configSnap.data() || {};
    const adminEmail = typeof config.admin === 'string' ? config.admin.trim() : '';
    if (typeof config.enabled !== 'boolean') {
        return { status: 'config-error', email, adminEmail };
    }
    if (config.enabled === false) {
        return { status: 'allowed', email, adminEmail };
    }
    const normalizedEmail = normalizeEmail(email);
    if (!normalizedEmail) {
        return { status: 'denied', email, adminEmail };
    }
    try {
        const allowedSnap = await getDoc(doc(db, 'allowedEmails', normalizedEmail));
        return allowedSnap.exists()
            ? { status: 'allowed', email, adminEmail }
            : { status: 'denied', email, adminEmail };
    } catch (error) {
        return { status: 'config-error', email, adminEmail };
    }
}

function resolveE2EAccess(email, allowlist) {
    const adminEmail = typeof allowlist?.admin === 'string' ? allowlist.admin.trim() : '';
    if (!allowlist) return { status: 'allowed', email, adminEmail };
    if (allowlist.missing === true || allowlist.configError === true) {
        return { status: 'config-error', email, adminEmail };
    }
    if (typeof allowlist.enabled !== 'boolean') {
        return { status: 'config-error', email, adminEmail };
    }
    if (allowlist.enabled === false) {
        return { status: 'allowed', email, adminEmail };
    }
    const emails = Array.isArray(allowlist.emails) ? allowlist.emails.map(normalizeEmail) : [];
    return emails.includes(normalizeEmail(email))
        ? { status: 'allowed', email, adminEmail }
        : { status: 'denied', email, adminEmail };
}

function deliverAccessDecision(result, uid) {
    if (result.status === 'allowed') {
        app.ports.authStateChanged.send({
            uid,
            email: result.email || ''
        });
        return;
    }
    releaseAllSubscriptions();
    resetQueenRearingState();
    const payload = { email: result.email || '', adminEmail: result.adminEmail || '' };
    if (result.status === 'denied') {
        app.ports.accessDenied.send(payload);
    } else {
        app.ports.accessConfigError.send(payload);
    }
}

let accessCheckToken = 0;

// Auth state observer
onAuthStateChanged(auth, (user) => {
    isFirebaseAuthenticated = Boolean(user);
    const token = ++accessCheckToken;
    if (user) {
        document.getElementById('google-signin-button')?.replaceChildren();
    }
    if (window.__E2E__) {
        if (!window.__E2E_AUTH_SEEN__) {
            try {
                const savedAuth = JSON.parse(localStorage.getItem('__E2E_AUTH__') || 'null');
                if (savedAuth && savedAuth.uid) {
                    const result = resolveE2EAccess(savedAuth.email || '', getE2EState().allowlist);
                    deliverAccessDecision(result, savedAuth.uid);
                }
            } catch (e) {}
        }
        return;
    }
    if (user) {
        resolveRealAccess(user).then((result) => {
            if (token !== accessCheckToken) return;
            if (auth.currentUser?.uid !== user.uid) return;
            deliverAccessDecision(result, user.uid);
        }).catch(() => {
            if (token !== accessCheckToken) return;
            releaseAllSubscriptions();
            resetQueenRearingState();
            app.ports.accessConfigError.send({ email: user.email || '', adminEmail: '' });
        });
    } else {
        releaseAllSubscriptions();
        resetQueenRearingState();
        app.ports.authStateChanged.send({
            uid: "",
            email: ""
        });
    }
});

// Outgoing port handlers from Elm
app.ports.jsLogout.subscribe(async () => {
    if (window.__E2E__) {
        try { localStorage.removeItem('__E2E_AUTH__'); } catch (e) {}
    }
    releaseAllSubscriptions();
    try {
        await signOut(auth);
    } catch (error) {
        app.ports.operationError.send(error.message);
    } finally {
        requestAnimationFrame(renderGoogleSignInButton);
    }
});

app.ports.jsDeleteAccount.subscribe(async (confirmation) => {
    if (window.__E2E__) {
        const isEnglish = localStorage.getItem('beelog_language') === 'en';
        if (confirmation !== 'Tak, usuwam konto!') {
            app.ports.accountDeletionResult.send({
                success: false,
                error: isEnglish ? 'The confirmation phrase is incorrect.' : 'Wpisana fraza jest nieprawidłowa.'
            });
            return;
        }
        const state = getE2EState();
        const current = window.__E2E_CURRENT_USER__ || null;
        const deletingUid = current?.uid || auth.currentUser?.uid || '';
        const slug = state.publicProfileSlugs?.[deletingUid];
        state.publicProfiles = (state.publicProfiles || []).filter(profile => profile.slug !== slug);
        if (state.publicProfileSlugs) delete state.publicProfileSlugs[deletingUid];
        if (deletingUid) {
            state.apiaries = (state.apiaries || []).filter(apiary => {
                if (deletingUid && apiary.adminId === deletingUid) return false;
                return true;
            });
            if (state.hives && deletingUid) {
                Object.keys(state.hives).forEach(apiaryId => {
                    if (!state.apiaries.some(apiary => apiary.id === apiaryId)) delete state.hives[apiaryId];
                });
            }
        }
        if ((state.apiaries || []).length === 0) {
            localStorage.removeItem('__E2E_STATE__');
        } else {
            saveE2EState(state);
        }
        window.__E2E_CURRENT_USER__ = null;
        app.ports.accountDeletionResult.send({ success: true, error: '' });
        return;
    }
    try {
        if (confirmation !== 'Tak, usuwam konto!') {
            throw Object.assign(new Error('Invalid confirmation phrase.'), { code: 'invalid-confirmation' });
        }
        const user = auth.currentUser;
        if (!user) throw new Error('No authenticated user.');
        releaseAllSubscriptions();

        const removeCollection = async (collectionRef) => {
            const snapshot = await getDocs(collectionRef);
            await Promise.all(snapshot.docs.map((item) => deleteDoc(item.ref)));
        };

        const uid = user.uid;
        const userRef = doc(db, 'users', uid);
        const userSnapshot = await getDoc(userRef);
        const publicProfileSlug = userSnapshot.data()?.publicProfileSlug;
        if (publicProfileSlug) {
            await deleteDoc(doc(db, 'publicProfiles', publicProfileSlug));
            await updateDoc(userRef, { publicProfileSlug: deleteField() });
        }
        const apiaries = await getDocs(query(collection(db, 'pasieczyska'), where('adminId', '==', uid)));
        for (const apiary of apiaries.docs) {
            const hives = await getDocs(query(collection(db, 'hives'), where('apiaryId', '==', apiary.id)));
            for (const hive of hives.docs) {
                await removeCollection(collection(db, 'hives', hive.id, 'notes'));
                await deleteDoc(hive.ref);
            }
            await deleteDoc(apiary.ref);
        }


        for (const name of ['breederQueens', 'starterColonies', 'finisherColonies', 'breedingFrames', 'rearingBatches']) {
            await removeCollection(query(collection(db, name), where('userId', '==', uid)));
            await removeCollection(collection(db, 'users', uid, name));
        }
        await removeCollection(collection(db, 'users', uid, 'rearingSequences'));
        await deleteDoc(doc(db, 'users', uid));
        await deleteUser(user);
        app.ports.accountDeletionResult.send({ success: true, error: '' });
    } catch (error) {
        const isEnglish = localStorage.getItem('beelog_language') === 'en';
        const message = error.code === 'invalid-confirmation'
            ? (isEnglish ? 'The confirmation phrase is incorrect.' : 'Wpisana fraza jest nieprawidłowa.')
            : (error.code === 'auth/requires-recent-login'
                ? (isEnglish ? 'Please sign in again, then retry account deletion.' : 'Zaloguj się ponownie, a następnie spróbuj usunąć konto jeszcze raz.')
                : (isEnglish ? 'Account deletion failed. You can retry.' : 'Nie udało się usunąć konta. Możesz spróbować ponownie.'));
        app.ports.accountDeletionResult.send({ success: false, error: message });
    }
});
}
