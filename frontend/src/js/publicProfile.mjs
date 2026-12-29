import { db, collection, doc, getDoc, updateDoc, deleteField, query, where, orderBy, limit, getDocs, runTransaction, Timestamp } from '../../../src/firebaseFirestore.js';
import { marked } from 'marked';
import DOMPurify from 'dompurify';
import { savedLanguage } from './auth.mjs';
import { getE2EState, saveE2EState } from './e2eState.mjs';

let app;

const profileErrorText = error => {
    if (error?.code === 'permission-denied') return savedLanguage === 'en' ? 'This profile is not available.' : 'Ten profil jest niedostępny.';
    return savedLanguage === 'en' ? 'Could not load or save the profile. Check your connection and retry.' : 'Nie udało się pobrać ani zapisać profilu. Sprawdź połączenie i spróbuj ponownie.';
};

const sendProfileResult = (port, profile, error = null) => {
    port?.send(error ? { error: profileErrorText(error) } : { profile });
};

const profileFromSnapshot = snapshot => snapshot.exists() ? { slug: snapshot.id, ...snapshot.data() } : null;

const applyPublicMarkdown = html => {
    window.__publicProfileMarkdownHtml = html;
    requestAnimationFrame(() => {
        document.querySelectorAll('.public-profile-markdown, .public-profile-preview-markdown').forEach(node => {
            if (node.innerHTML !== html) node.innerHTML = html;
        });
    });
};

const clearPublicMarkdown = () => applyPublicMarkdown('');


const publicMarkdownRoot = document.getElementById('app');
if (publicMarkdownRoot) {
    new MutationObserver(() => {
        const html = window.__publicProfileMarkdownHtml;
        if (typeof html !== 'string') return;
        document.querySelectorAll('.public-profile-markdown, .public-profile-preview-markdown').forEach(node => {
            if (node.innerHTML !== html) node.innerHTML = html;
        });
    }).observe(publicMarkdownRoot, { childList: true, subtree: true });
}

export function register(ctx) {
    app = ctx.app;
app.ports.jsRenderPublicMarkdown?.subscribe(markdown => {
    const rawHtml = marked.parse(String(markdown || ''), { async: false, gfm: true, breaks: false, pedantic: false });
    const cleanHtml = DOMPurify.sanitize(rawHtml, {
        ALLOWED_TAGS: ['p', 'br', 'strong', 'em', 'ul', 'ol', 'li', 'blockquote', 'code', 'pre', 'h1', 'h2', 'h3', 'h4', 'a'],
        ALLOWED_ATTR: ['href', 'title']
    });
    const template = document.createElement('template');
    template.innerHTML = cleanHtml;
    template.content.querySelectorAll('a').forEach(anchor => {
        const href = anchor.getAttribute('href') || '';
        try {
            const parsed = new URL(href, window.location.origin);
            if (!['http:', 'https:', 'mailto:', 'tel:'].includes(parsed.protocol)) anchor.removeAttribute('href');
        } catch (_) {
            anchor.removeAttribute('href');
        }
        anchor.setAttribute('target', '_blank');
        anchor.setAttribute('rel', 'noopener noreferrer');
    });
    applyPublicMarkdown(template.innerHTML);
});
app.ports.jsLoadPublicProfile?.subscribe(async slug => {
    clearPublicMarkdown();
    try {
        if (window.__E2E__) {
            const profile = (getE2EState().publicProfiles || []).find(item => item.slug === slug && item.published) || null;
            sendProfileResult(app.ports.publicProfileReceived, profile);
            return;
        }
        const snapshot = await getDoc(doc(db, 'publicProfiles', slug));
        sendProfileResult(app.ports.publicProfileReceived, snapshot.exists() && snapshot.data().published ? profileFromSnapshot(snapshot) : null);
    } catch (error) {
        sendProfileResult(app.ports.publicProfileReceived, null, error);
    }
});

app.ports.jsLoadOwnerPublicProfile?.subscribe(async uid => {
    clearPublicMarkdown();
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            const slug = state.publicProfileSlugs?.[uid];
            const profile = slug ? (state.publicProfiles || []).find(item => item.slug === slug) || null : null;
            sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
            return;
        }
        const userRef = doc(db, 'users', uid);
        const userSnapshot = await getDoc(userRef);
        const slug = userSnapshot.data()?.publicProfileSlug;
        if (!slug) {
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            return;
        }
        const profileRef = doc(db, 'publicProfiles', slug);
        const profileSnapshot = await getDoc(profileRef);
        if (!profileSnapshot.exists()) {
            await updateDoc(userRef, { publicProfileSlug: deleteField() });
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            return;
        }
        sendProfileResult(app.ports.ownerPublicProfileReceived, profileFromSnapshot(profileSnapshot));
    } catch (error) {
        sendProfileResult(app.ports.ownerPublicProfileReceived, null, error);
    }
});

app.ports.jsLoadPublicDirectory?.subscribe(async () => {
    try {
        if (window.__E2E__) {
            const profiles = (getE2EState().publicProfiles || []).filter(profile => profile.published).sort((a, b) => Number(b.updatedAt || 0) - Number(a.updatedAt || 0)).slice(0, 100);
            app.ports.publicDirectoryReceived.send({ profiles });
            return;
        }
        const request = query(collection(db, 'publicProfiles'), where('published', '==', true), orderBy('updatedAt', 'desc'), limit(100));
        const snapshot = await getDocs(request);
        app.ports.publicDirectoryReceived.send({ profiles: snapshot.docs.map(profileFromSnapshot) });
    } catch (error) {
        app.ports.publicDirectoryReceived.send({ error: profileErrorText(error) });
    }
});

app.ports.jsSavePublicProfile?.subscribe(async payload => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            state.publicProfiles ||= [];
            state.publicProfileSlugs ||= {};
            const collision = state.publicProfiles.some(profile => profile.slug === payload.slug && profile.slug !== payload.oldSlug);
            if (collision) throw Object.assign(new Error('Slug already exists'), { code: 'already-exists' });
            const profile = {
                slug: payload.slug, displayName: payload.displayName, descriptionMarkdown: payload.descriptionMarkdown,
                photoDataUrl: payload.photoDataUrl, addressText: payload.addressText, phone: payload.phone,
                published: payload.published, updatedAt: Date.now()
            };
            state.publicProfiles = state.publicProfiles.filter(item => item.slug !== payload.oldSlug && item.slug !== payload.slug).concat(profile);
            state.publicProfileSlugs[payload.uid] = payload.slug;
            saveE2EState(state);
            sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile saved.' : 'Zapisano profil publiczny.');
            return;
        }
        const userRef = doc(db, 'users', payload.uid);
        const newProfileRef = doc(db, 'publicProfiles', payload.slug);
        const oldProfileRef = payload.oldSlug ? doc(db, 'publicProfiles', payload.oldSlug) : null;
        const profile = {
            slug: payload.slug, displayName: payload.displayName, descriptionMarkdown: payload.descriptionMarkdown,
            ...(payload.photoDataUrl ? { photoDataUrl: payload.photoDataUrl } : {}),
            ...(payload.addressText ? { addressText: payload.addressText } : {}),
            ...(payload.phone ? { phone: payload.phone } : {}),
            published: Boolean(payload.published), updatedAt: Timestamp.now()
        };
        await runTransaction(db, async transaction => {
            const [userSnapshot, newSnapshot, oldSnapshot] = await Promise.all([
                transaction.get(userRef), transaction.get(newProfileRef), oldProfileRef && payload.oldSlug !== payload.slug ? transaction.get(oldProfileRef) : Promise.resolve(null)
            ]);
            const currentSlug = userSnapshot.data()?.publicProfileSlug || '';
            if (currentSlug !== payload.oldSlug) throw new Error('Profile ownership changed. Reload Settings and retry.');
            if (newSnapshot.exists() && payload.slug !== currentSlug) throw Object.assign(new Error('Slug already exists'), { code: 'already-exists' });
            if (payload.oldSlug && payload.oldSlug !== payload.slug && (!oldSnapshot?.exists() || currentSlug !== payload.oldSlug)) throw new Error('The previous profile could not be verified.');
            transaction.set(newProfileRef, profile);
            transaction.set(userRef, { publicProfileSlug: payload.slug }, { merge: true });
            if (oldProfileRef && payload.oldSlug !== payload.slug) transaction.delete(oldProfileRef);
        });
        sendProfileResult(app.ports.ownerPublicProfileReceived, profile);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile saved.' : 'Zapisano profil publiczny.');
    } catch (error) {
        app.ports.ownerPublicProfileReceived.send({ error: error.code === 'already-exists' ? (savedLanguage === 'en' ? 'That public address is already in use.' : 'Ten adres publiczny jest już zajęty.') : profileErrorText(error) });
    }
});

app.ports.jsDeletePublicProfile?.subscribe(async ({ uid, slug }) => {
    try {
        if (window.__E2E__) {
            const state = getE2EState();
            state.publicProfiles = (state.publicProfiles || []).filter(profile => profile.slug !== slug);
            if (state.publicProfileSlugs?.[uid] === slug) delete state.publicProfileSlugs[uid];
            saveE2EState(state);
            sendProfileResult(app.ports.ownerPublicProfileReceived, null);
            app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile deleted.' : 'Usunięto profil publiczny.');
            return;
        }
        const userRef = doc(db, 'users', uid);
        const profileRef = doc(db, 'publicProfiles', slug);
        await runTransaction(db, async transaction => {
            const userSnapshot = await transaction.get(userRef);
            if (userSnapshot.data()?.publicProfileSlug !== slug) throw new Error('Profile ownership changed.');
            transaction.delete(profileRef);
            transaction.update(userRef, { publicProfileSlug: deleteField() });
        });
        sendProfileResult(app.ports.ownerPublicProfileReceived, null);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Public profile deleted.' : 'Usunięto profil publiczny.');
    } catch (error) {
        app.ports.ownerPublicProfileReceived.send({ error: profileErrorText(error) });
    }
});

app.ports.jsCopyPublicProfileLink?.subscribe(async slug => {
    const url = `${window.location.origin}/${encodeURIComponent(slug)}`;
    try {
        await navigator.clipboard.writeText(url);
        app.ports.successMessageReceived.send(savedLanguage === 'en' ? 'Copied to clipboard.' : 'Skopiowano do schowka.');
    } catch (_) {
        prompt(savedLanguage === 'en' ? 'Copy this link:' : 'Skopiuj ten link:', url);
    }
});

document.addEventListener('change', async event => {
    const input = event.target;
    if (!input.matches?.('.public-profile-photo-input') || !input.files?.[0]) return;
    try {
        const image = new Image();
        const source = await new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = () => resolve(reader.result);
            reader.onerror = reject;
            reader.readAsDataURL(input.files[0]);
        });
        image.src = source;
        await new Promise((resolve, reject) => { image.onload = resolve; image.onerror = reject; });
        let scale = Math.min(1, 1200 / Math.max(image.naturalWidth, image.naturalHeight));
        let quality = 0.82;
        let output = null;
        for (let attempt = 0; attempt < 12; attempt += 1) {
            const canvas = document.createElement('canvas');
            canvas.width = Math.max(1, Math.round(image.naturalWidth * scale));
            canvas.height = Math.max(1, Math.round(image.naturalHeight * scale));
            canvas.getContext('2d').drawImage(image, 0, 0, canvas.width, canvas.height);
            output = await new Promise(resolve => canvas.toBlob(resolve, 'image/jpeg', quality));
            if (output && output.size <= 400 * 1024) break;
            if (quality > 0.5) quality -= 0.08;
            else { quality = 0.82; scale *= 0.85; }
        }
        if (!output || output.size > 400 * 1024) throw new Error(savedLanguage === 'en' ? 'The compressed image exceeds 400 KB. Choose a smaller photo.' : 'Skompresowane zdjęcie przekracza 400 KB. Wybierz mniejszy plik.');
        const dataUrl = await new Promise((resolve, reject) => {
            const reader = new FileReader(); reader.onload = () => resolve(reader.result); reader.onerror = reject; reader.readAsDataURL(output);
        });
        app.ports.publicProfilePhotoReceived.send({ dataUrl });
    } catch (error) {
        app.ports.publicProfilePhotoReceived.send({ error: error.message || (savedLanguage === 'en' ? 'Could not process this image.' : 'Nie udało się przetworzyć tego zdjęcia.') });
    } finally {
        input.value = '';
    }
});
}
