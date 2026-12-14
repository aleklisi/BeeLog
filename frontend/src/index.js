import { Elm } from './Main.elm';
import './styles.css';
import 'leaflet/dist/leaflet.css';
import { register as registerAuth, consentAnalytics, consentDecided, savedDarkMode, savedLanguage } from './js/auth.mjs';
import { register as registerSubscriptions } from './js/subscriptions.mjs';
import { register as registerPublicProfile } from './js/publicProfile.mjs';
import { register as registerApiaryMap } from './js/apiaryMap.mjs';
import { register as registerNotes } from './js/notes.mjs';
import { register as registerApiaries } from './js/apiaries.mjs';
import { register as registerHives } from './js/hives.mjs';
import { register as registerQueenRearing } from './js/queenRearing.mjs';
import { register as registerSettings } from './js/settings.mjs';
import { register as registerTrello } from './js/trello.mjs';
import { register as registerUliki } from './js/uliki.mjs';

const app = Elm.Main.init({
    node: document.getElementById('app'),
    flags: {
        darkMode: savedDarkMode,
        language: savedLanguage,
        baseUrl: window.location.href.split('#')[0],
        consentDecided: consentDecided,
        consentAnalytics: consentAnalytics
    }
});
window.app = app;

const ctx = { app };

registerAuth(ctx);
registerSubscriptions(ctx);
registerPublicProfile(ctx);
registerApiaryMap(ctx);
registerNotes(ctx);
registerApiaries(ctx);
registerHives(ctx);
registerQueenRearing(ctx);
registerSettings(ctx);
registerTrello(ctx);
registerUliki(ctx);
