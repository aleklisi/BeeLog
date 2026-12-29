import { Elm } from './Main.elm';
import './styles.css';
import { register as registerAuth, consentAnalytics, consentDecided, savedDarkMode, savedLanguage } from './js/auth.mjs';
import { register as registerSubscriptions } from './js/subscriptions.mjs';
import { registerPwa } from './js/pwa.mjs';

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

const padTwo = (n) => String(n).padStart(2, '0');
const todayNow = new Date();
const todayStr = `${todayNow.getFullYear()}-${padTwo(todayNow.getMonth() + 1)}-${padTwo(todayNow.getDate())}`;
app.ports.todayReceived?.send(todayStr);
if (app.ports.currentEpochReceived) {
    app.ports.currentEpochReceived.send(Date.now());
    window.setInterval(() => app.ports.currentEpochReceived.send(Date.now()), 60000);
}

const resetHandlers = [];
const ctx = {
    app,
    registerReset: (fn) => {
        if (typeof fn === 'function') resetHandlers.push(fn);
    },
    runResets: () => {
        resetHandlers.forEach((fn) => fn());
    }
};

function lazyRegister(loader, portNames) {
    let loaded = false;
    let loadingPromise = null;
    const pending = [];
    const handlers = {};

    const proxyPorts = new Proxy(app.ports, {
        get(target, prop) {
            const realPort = Reflect.get(target, prop);
            if (!realPort || !portNames.includes(String(prop))) return realPort;
            return {
                ...realPort,
                subscribe(fn) {
                    handlers[String(prop)] = fn;
                    return realPort.subscribe(fn);
                }
            };
        }
    });
    const proxyCtx = { ...ctx, app: { ...app, ports: proxyPorts } };

    function ensureLoaded() {
        if (!loadingPromise) {
            loadingPromise = loader().then((mod) => {
                loaded = true;
                mod.register(proxyCtx);
                const hasSaveSettings = pending.some((item) => item.portName === 'jsSaveUserSettings');
                while (pending.length > 0) {
                    const { portName, payload } = pending.shift();
                    if (hasSaveSettings && portName === 'jsLoadUserSettings') continue;
                    handlers[portName]?.(payload);
                }
            });
        }
        return loadingPromise;
    }

    portNames.forEach((portName) => {
        app.ports[portName]?.subscribe((payload) => {
            if (loaded) return;
            pending.push({ portName, payload });
            ensureLoaded();
        });
    });
}

registerAuth(ctx);
registerSubscriptions(ctx);
registerPwa(app);

lazyRegister(() => import('./js/settings.mjs'), [
    'jsLoadUserSettings', 'jsSaveUserSettings'
]);
lazyRegister(() => import('./js/publicProfile.mjs'), [
    'jsRenderPublicMarkdown', 'jsLoadPublicProfile', 'jsLoadOwnerPublicProfile',
    'jsLoadPublicDirectory', 'jsSavePublicProfile', 'jsDeletePublicProfile',
    'jsCopyPublicProfileLink'
]);
lazyRegister(() => import('./js/apiaryMap.mjs'), [
    'jsGeocodeApiaryAddresses', 'jsInitApiaryMap', 'jsUpdateApiaryMap', 'jsClearApiaryMap'
]);
lazyRegister(() => import('./js/weather.mjs'), [
    'jsFetchWeather'
]);
lazyRegister(() => import('./js/notes.mjs'), [
    'jsWriteNfc', 'jsUpdateNote', 'jsDeleteNote', 'jsStartSpeechRecognition',
    'jsStopSpeechRecognition', 'jsLoadNotes', 'jsLoadMoreNotes', 'jsSaveNote',
    'jsSaveBreedingEvaluation', 'jsLoadBreedingEvaluationNotes', 'jsSaveVarroaMeasurement',
    'jsLoadVarroaMeasurements', 'jsSavePollenCollection', 'jsLoadPollenCollections',
    'jsLoadHarvestCollections', 'jsLoadVarroaTreatments', 'jsSaveVarroaTreatment',
    'jsMarkStripsRemoved', 'jsLoadHiveSpecialNotes'
]);
lazyRegister(() => import('./js/apiaries.mjs'), [
    'jsLoadApiaries', 'jsLoadApiariesDetails', 'jsSaveApiaryOrders',
    'jsCreateApiary', 'jsUpdateApiary', 'jsApplyApiaryPollenTrap', 'jsDeleteApiary'
]);
lazyRegister(() => import('./js/hives.mjs'), [
    'jsLoadHives', 'jsLoadMoreHives', 'jsSaveHiveOrders', 'jsCreateHive',
    'jsUpdateHiveFull', 'jsUpdateHive', 'jsCutWorkFrameSection',
    'jsUpdateHiveName', 'jsDeleteHive'
]);
lazyRegister(() => import('./js/queenRearing.mjs'), [
    'jsLoadQueenRearing', 'jsCreateQueenResource', 'jsUpdateQueenResource',
    'jsDeleteQueenResource', 'jsCreatePlannedRearingBatch', 'jsStartRearingBatch',
    'jsAssignRearingBatchResources', 'jsTransitionRearingBatch', 'jsCombineBatches',
    'jsUpdateBatchNotes', 'jsDeleteRearingBatch'
]);
lazyRegister(() => import('./js/trello.mjs'), [
    'jsFetchTrelloBoards', 'jsFetchTrelloLists', 'jsExportBatchToTrello'
]);
lazyRegister(() => import('./js/uliki.mjs'), [
    'jsLoadUliki', 'jsLoadMoreUliki', 'jsSaveUlikOrders', 'jsCreateUlik',
    'jsUpdateUlik', 'jsUpdateUlikFull', 'jsUpdateUlikName', 'jsDeleteUlik', 'jsMoveUlik'
]);
