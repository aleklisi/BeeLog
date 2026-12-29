import { auth } from '../../../src/firebaseAuth.js';
import { db, doc, getDoc, setDoc } from '../../../src/firebaseFirestore.js';
import { applyDarkMode } from './auth.mjs';
import { getE2EState, saveE2EState } from './e2eState.mjs';

let app;
let settingsSavedInSession = false;

function setLocalStorageIfChanged(key, value) {
    if (localStorage.getItem(key) !== value) {
        localStorage.setItem(key, value);
    }
}

const defaultVarroaThresholds = {
    version: 1,
    osyp: { safe: [0.5, 0.5, 0.5, 2, 2, 2, 0.5, 0.5, 0.5], alarm: [1, 1, 1, 3, 3, 3, 1, 1, 1] },
    na100pszczol: { safe: [1, 1, 1, 2, 2, 2, 1, 1, 1], alarm: [1, 1, 1, 3, 3, 3, 2, 2, 2] }
};

export function register(ctx) {
    app = ctx.app;
app.ports.jsLoadUserSettings.subscribe(async ({ uid, email }) => {
    let currentDarkMode = localStorage.getItem('beelog_darkMode') === 'true';
    let currentLanguage = localStorage.getItem('beelog_language') === 'en' ? 'en' : 'pl';
    const defaultFrameTypes = ["Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant"];
    const defaultUlikTypes = [{ name: "Mini plus", chambers: 1 }, { name: "Odkład wielkopolski", chambers: 1 }, { name: "Apidea", chambers: 1 }];
    const defaultBreedLines = ["car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka"];
    const defaultHatchingToMatingDays = 12;
    const defaultMaxUlikHistoryLimit = 40;
    const defaultEnableTrutowiska = true;
    const defaultEnablePasieczyskaTowarowe = true;
    const defaultEnablePollenTrapping = false;
    const defaultEnableFeedingWintering = false;
    const defaultEnableQueenRearing = false;
    const defaultGraftCount = 24;
    const defaultStarterDurationDays = 1;
    const defaultIsolationDay = 10;
    const defaultEmergenceDay = 12;
    if (window.__E2E__) {
        window.__E2E_AUTH_SEEN__ = true;
        try { setLocalStorageIfChanged('__E2E_AUTH__', JSON.stringify({ uid, email: email || '' })); } catch (e) {}
        if (settingsSavedInSession) return;
        const state = getE2EState();
        const settings = state.userSettings || {
            frameTypes: defaultFrameTypes,
            ulikTypes: defaultUlikTypes,
            breedLines: defaultBreedLines,
            darkMode: currentDarkMode,
            language: currentLanguage,
            hatchingToMatingDays: defaultHatchingToMatingDays,
            maxUlikHistoryLimit: defaultMaxUlikHistoryLimit,
            enableTrutowiska: defaultEnableTrutowiska,
            enablePasieczyskaTowarowe: defaultEnablePasieczyskaTowarowe
            , enablePollenTrapping: defaultEnablePollenTrapping
            , enableFeedingWintering: defaultEnableFeedingWintering
            , enableQueenRearing: defaultEnableQueenRearing
            , enableBreedingEvaluation: false
            , enableVarroaMonitoring: false
            , varroaThresholds: defaultVarroaThresholds
            , defaultGraftCount, starterDurationDays: defaultStarterDurationDays
            , isolationDay: defaultIsolationDay, emergenceDay: defaultEmergenceDay
            , trelloApiKey: ''
            , trelloToken: ''
            , trelloBoardUrl: ''
            , trelloBoardId: ''
            , trelloListId: ''
            , trelloListStarterId: ''
            , trelloListFinisherId: ''
            , trelloListIncubatorId: ''
            , trelloListCompletedId: ''
        };
        if (!settings.varroaThresholds) settings.varroaThresholds = defaultVarroaThresholds;
        setLocalStorageIfChanged('beelog_darkMode', settings.darkMode ? 'true' : 'false');
        applyDarkMode(settings.darkMode);
        setLocalStorageIfChanged('beelog_language', settings.language === 'en' ? 'en' : 'pl');
        app.ports.userSettingsReceived.send(settings);
        return;
    }
    try {
        const docRef = doc(db, "users", uid);
        const docSnap = await getDoc(docRef);
        let frameTypesVal = defaultFrameTypes;
        let ulikTypesVal = defaultUlikTypes;
        let breedLinesVal = defaultBreedLines;
        let hatchingToMatingDaysVal = defaultHatchingToMatingDays;
        let maxUlikHistoryLimitVal = defaultMaxUlikHistoryLimit;
        let enableTrutowiskaVal = defaultEnableTrutowiska;
        let enablePasieczyskaTowaroweVal = defaultEnablePasieczyskaTowarowe;
        let enablePollenTrappingVal = false;
        let enableFeedingWinteringVal = defaultEnableFeedingWintering;
        let enableQueenRearingVal = defaultEnableQueenRearing;
        let enableBreedingEvaluationVal = false;
        let enableVarroaMonitoringVal = false;
        let varroaThresholdsVal = defaultVarroaThresholds;
        let defaultGraftCountVal = defaultGraftCount;
        let starterDurationDaysVal = defaultStarterDurationDays;
        let isolationDayVal = defaultIsolationDay;
        let emergenceDayVal = defaultEmergenceDay;
        let languageVal = currentLanguage;
        let trelloApiKeyVal = '';
        let trelloTokenVal = '';
        let trelloBoardUrlVal = '';
        let trelloBoardIdVal = '';
        let trelloListIdVal = '';
        let trelloListStarterIdVal = '';
        let trelloListFinisherIdVal = '';
        let trelloListIncubatorIdVal = '';
        let trelloListCompletedIdVal = '';
        const emailToSave = email || (auth.currentUser ? auth.currentUser.email : "");
        if (docSnap.exists()) {
            const data = docSnap.data();
            const legacyUlikChambers = Number.isInteger(data.defaultUlikChambers) ? data.defaultUlikChambers : 1;
            if (data.frameTypes) frameTypesVal = data.frameTypes;
            if (data.ulikTypes === undefined) {
                ulikTypesVal = defaultUlikTypes.map(t => ({ ...t, chambers: legacyUlikChambers }));
            } else if (Array.isArray(data.ulikTypes)) {
                ulikTypesVal = data.ulikTypes.map(t => typeof t === 'string'
                    ? { name: t, chambers: legacyUlikChambers }
                    : { ...t, chambers: typeof t.chambers === 'number' ? t.chambers : legacyUlikChambers });
            } else {
                ulikTypesVal = defaultUlikTypes.map(t => ({ ...t, chambers: legacyUlikChambers }));
            }
            if (data.breedLines) breedLinesVal = data.breedLines;
            if (data.hatchingToMatingDays !== undefined) hatchingToMatingDaysVal = data.hatchingToMatingDays;
            if (data.maxUlikHistoryLimit !== undefined) maxUlikHistoryLimitVal = data.maxUlikHistoryLimit;
            if (data.enableTrutowiska !== undefined) enableTrutowiskaVal = data.enableTrutowiska;
            if (data.enablePasieczyskaTowarowe !== undefined) enablePasieczyskaTowaroweVal = data.enablePasieczyskaTowarowe;
            if (data.enablePollenTrapping !== undefined) enablePollenTrappingVal = data.enablePollenTrapping === true || data.enablePollenTrapping === 'true';
            if (data.enableFeedingWintering !== undefined) enableFeedingWinteringVal = data.enableFeedingWintering === true || data.enableFeedingWintering === 'true';
            if (data.enableQueenRearing !== undefined) enableQueenRearingVal = data.enableQueenRearing;
            if (data.enableBreedingEvaluation !== undefined) enableBreedingEvaluationVal = data.enableBreedingEvaluation;
            if (data.enableVarroaMonitoring !== undefined) enableVarroaMonitoringVal = data.enableVarroaMonitoring === true || data.enableVarroaMonitoring === 'true';
            if (data.varroaThresholds !== undefined) varroaThresholdsVal = data.varroaThresholds;
            if (data.defaultGraftCount !== undefined) defaultGraftCountVal = data.defaultGraftCount;
            if (data.starterDurationDays !== undefined) starterDurationDaysVal = data.starterDurationDays;
            if (data.isolationDay !== undefined) isolationDayVal = data.isolationDay;
            if (data.emergenceDay !== undefined) emergenceDayVal = data.emergenceDay;
            if (data.language === 'en' || data.language === 'pl') languageVal = data.language;
            if (typeof data.trelloApiKey === 'string') trelloApiKeyVal = data.trelloApiKey;
            if (typeof data.trelloToken === 'string') trelloTokenVal = data.trelloToken;
            if (typeof data.trelloBoardUrl === 'string') trelloBoardUrlVal = data.trelloBoardUrl;
            if (typeof data.trelloBoardId === 'string') trelloBoardIdVal = data.trelloBoardId;
            if (typeof data.trelloListId === 'string') trelloListIdVal = data.trelloListId;
            if (typeof data.trelloListStarterId === 'string') trelloListStarterIdVal = data.trelloListStarterId;
            if (typeof data.trelloListFinisherId === 'string') trelloListFinisherIdVal = data.trelloListFinisherId;
            if (typeof data.trelloListIncubatorId === 'string') trelloListIncubatorIdVal = data.trelloListIncubatorId;
            if (typeof data.trelloListCompletedId === 'string') trelloListCompletedIdVal = data.trelloListCompletedId;
            const missingQueenDefaults = {};
            if (data.enableQueenRearing === undefined) missingQueenDefaults.enableQueenRearing = defaultEnableQueenRearing;
            if (data.defaultGraftCount === undefined) missingQueenDefaults.defaultGraftCount = defaultGraftCount;
            if (data.starterDurationDays === undefined) missingQueenDefaults.starterDurationDays = defaultStarterDurationDays;
            if (data.isolationDay === undefined) missingQueenDefaults.isolationDay = defaultIsolationDay;
            if (data.emergenceDay === undefined) missingQueenDefaults.emergenceDay = defaultEmergenceDay;
            if (Object.keys(missingQueenDefaults).length) await setDoc(docRef, missingQueenDefaults, { merge: true });
            if (data.language === undefined) await setDoc(docRef, { language: languageVal }, { merge: true });
            if (data.darkMode !== undefined) {
                currentDarkMode = data.darkMode;
            } else {
                await setDoc(docRef, { darkMode: currentDarkMode, email: emailToSave }, { merge: true });
            }
            if (emailToSave && data.email !== emailToSave) {
                await setDoc(docRef, { email: emailToSave }, { merge: true });
            }
        } else {
            await setDoc(docRef, { email: emailToSave, frameTypes: frameTypesVal, ulikTypes: ulikTypesVal, breedLines: breedLinesVal, darkMode: currentDarkMode, language: languageVal, hatchingToMatingDays: hatchingToMatingDaysVal, maxUlikHistoryLimit: maxUlikHistoryLimitVal,             enableTrutowiska: enableTrutowiskaVal, enablePasieczyskaTowarowe: enablePasieczyskaTowaroweVal, enablePollenTrapping: false, enableFeedingWintering: defaultEnableFeedingWintering, enableQueenRearing: defaultEnableQueenRearing, enableBreedingEvaluation: false, defaultGraftCount, starterDurationDays: defaultStarterDurationDays, isolationDay: defaultIsolationDay, emergenceDay: defaultEmergenceDay });
        }
        if (settingsSavedInSession) return;
        setLocalStorageIfChanged('beelog_darkMode', currentDarkMode ? 'true' : 'false');
        applyDarkMode(currentDarkMode);
        setLocalStorageIfChanged('beelog_language', languageVal);
        app.ports.userSettingsReceived.send({ frameTypes: frameTypesVal, ulikTypes: ulikTypesVal, breedLines: breedLinesVal, darkMode: currentDarkMode, language: languageVal, hatchingToMatingDays: hatchingToMatingDaysVal, maxUlikHistoryLimit: maxUlikHistoryLimitVal,             enableTrutowiska: enableTrutowiskaVal, enablePasieczyskaTowarowe: enablePasieczyskaTowaroweVal, enablePollenTrapping: enablePollenTrappingVal, enableFeedingWintering: enableFeedingWinteringVal, enableQueenRearing: enableQueenRearingVal, enableBreedingEvaluation: enableBreedingEvaluationVal, enableVarroaMonitoring: enableVarroaMonitoringVal, varroaThresholds: varroaThresholdsVal, defaultGraftCount: defaultGraftCountVal, starterDurationDays: starterDurationDaysVal, isolationDay: isolationDayVal, emergenceDay: emergenceDayVal, trelloApiKey: trelloApiKeyVal, trelloToken: trelloTokenVal, trelloBoardUrl: trelloBoardUrlVal, trelloBoardId: trelloBoardIdVal, trelloListId: trelloListIdVal, trelloListStarterId: trelloListStarterIdVal, trelloListFinisherId: trelloListFinisherIdVal, trelloListIncubatorId: trelloListIncubatorIdVal, trelloListCompletedId: trelloListCompletedIdVal });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});

app.ports.jsSaveUserSettings.subscribe(async ({ uid, email, frameTypes, ulikTypes, breedLines, darkMode, language, hatchingToMatingDays, maxUlikHistoryLimit, enableTrutowiska, enablePasieczyskaTowarowe, enablePollenTrapping, enableFeedingWintering, enableQueenRearing, enableBreedingEvaluation, enableVarroaMonitoring, varroaThresholds, defaultGraftCount, starterDurationDays, isolationDay, emergenceDay, trelloApiKey, trelloToken, trelloBoardUrl, trelloBoardId, trelloListId, trelloListStarterId, trelloListFinisherId, trelloListIncubatorId, trelloListCompletedId }) => {
    settingsSavedInSession = true;
    if (darkMode !== undefined) {
        setLocalStorageIfChanged('beelog_darkMode', darkMode ? 'true' : 'false');
        applyDarkMode(darkMode);
    }
    if (language !== undefined) setLocalStorageIfChanged('beelog_language', language === 'en' ? 'en' : 'pl');
    const defaultFrameTypes = ["Wielkopolska", "Wielkopolska 18", "Wielkopolska 1/2", "Warszawska zwykła", "MiniPlus", "Dadant"];
    const defaultUlikTypes = [{ name: "Mini plus", chambers: 1 }, { name: "Odkład wielkopolski", chambers: 1 }, { name: "Apidea", chambers: 1 }];
    const defaultBreedLines = ["car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka"];
    const defaultHatchingToMatingDays = 12;
    const defaultMaxUlikHistoryLimit = 40;
    const defaultEnableTrutowiska = true;
    const defaultEnablePasieczyskaTowarowe = true;
    const defaultEnablePollenTrapping = false;
    if (window.__E2E__) {
        const state = getE2EState();
        state.userSettings = {
            frameTypes: frameTypes !== undefined ? frameTypes : (state.userSettings ? state.userSettings.frameTypes : defaultFrameTypes),
            ulikTypes: ulikTypes !== undefined ? ulikTypes : (state.userSettings ? state.userSettings.ulikTypes : defaultUlikTypes),
            breedLines: breedLines !== undefined ? breedLines : (state.userSettings ? state.userSettings.breedLines : defaultBreedLines),
            darkMode: darkMode !== undefined ? darkMode : (state.userSettings ? state.userSettings.darkMode : false),
            language: language !== undefined ? language : (state.userSettings ? (state.userSettings.language || 'pl') : 'pl'),
            hatchingToMatingDays: hatchingToMatingDays !== undefined ? hatchingToMatingDays : (state.userSettings ? state.userSettings.hatchingToMatingDays : defaultHatchingToMatingDays),
            maxUlikHistoryLimit: maxUlikHistoryLimit !== undefined ? maxUlikHistoryLimit : (state.userSettings ? state.userSettings.maxUlikHistoryLimit : defaultMaxUlikHistoryLimit),
            enableTrutowiska: enableTrutowiska !== undefined ? enableTrutowiska : (state.userSettings ? state.userSettings.enableTrutowiska : defaultEnableTrutowiska),
            enablePasieczyskaTowarowe: enablePasieczyskaTowarowe !== undefined ? enablePasieczyskaTowarowe : (state.userSettings ? state.userSettings.enablePasieczyskaTowarowe : defaultEnablePasieczyskaTowarowe)
            , enablePollenTrapping: enablePollenTrapping !== undefined ? enablePollenTrapping : (state.userSettings ? state.userSettings.enablePollenTrapping : false)
            , enableFeedingWintering: enableFeedingWintering !== undefined ? enableFeedingWintering : (state.userSettings ? state.userSettings.enableFeedingWintering : false)
            , enableQueenRearing: enableQueenRearing !== undefined ? enableQueenRearing : (state.userSettings ? state.userSettings.enableQueenRearing : false)
            , enableBreedingEvaluation: enableBreedingEvaluation !== undefined ? enableBreedingEvaluation : (state.userSettings ? state.userSettings.enableBreedingEvaluation : false)
            , enableVarroaMonitoring: enableVarroaMonitoring !== undefined ? enableVarroaMonitoring : (state.userSettings ? state.userSettings.enableVarroaMonitoring : false)
            , varroaThresholds: varroaThresholds !== undefined ? varroaThresholds : (state.userSettings?.varroaThresholds ?? defaultVarroaThresholds)
            , defaultGraftCount: defaultGraftCount ?? (state.userSettings?.defaultGraftCount ?? 24)
            , starterDurationDays: starterDurationDays ?? (state.userSettings?.starterDurationDays ?? 1)
            , isolationDay: isolationDay ?? (state.userSettings?.isolationDay ?? 10)
            , emergenceDay: emergenceDay ?? (state.userSettings?.emergenceDay ?? 12)
            , trelloApiKey: trelloApiKey !== undefined ? trelloApiKey : (state.userSettings?.trelloApiKey ?? '')
            , trelloToken: trelloToken !== undefined ? trelloToken : (state.userSettings?.trelloToken ?? '')
            , trelloBoardUrl: trelloBoardUrl !== undefined ? trelloBoardUrl : (state.userSettings?.trelloBoardUrl ?? '')
            , trelloBoardId: trelloBoardId !== undefined ? trelloBoardId : (state.userSettings?.trelloBoardId ?? '')
            , trelloListId: trelloListId !== undefined ? trelloListId : (state.userSettings?.trelloListId ?? '')
            , trelloListStarterId: trelloListStarterId !== undefined ? trelloListStarterId : (state.userSettings?.trelloListStarterId ?? '')
            , trelloListFinisherId: trelloListFinisherId !== undefined ? trelloListFinisherId : (state.userSettings?.trelloListFinisherId ?? '')
            , trelloListIncubatorId: trelloListIncubatorId !== undefined ? trelloListIncubatorId : (state.userSettings?.trelloListIncubatorId ?? '')
            , trelloListCompletedId: trelloListCompletedId !== undefined ? trelloListCompletedId : (state.userSettings?.trelloListCompletedId ?? '')
        };
        saveE2EState(state);
        return;
    }
    try {
        const docRef = doc(db, "users", uid);
        const dataToSave = {};
        const emailToSave = email || (auth.currentUser ? auth.currentUser.email : "");
        if (emailToSave) dataToSave.email = emailToSave;
        if (frameTypes !== undefined) dataToSave.frameTypes = frameTypes;
        if (ulikTypes !== undefined) dataToSave.ulikTypes = ulikTypes;
        if (breedLines !== undefined) dataToSave.breedLines = breedLines;
        if (darkMode !== undefined) dataToSave.darkMode = darkMode;
        if (language !== undefined) dataToSave.language = language === 'en' ? 'en' : 'pl';
        if (hatchingToMatingDays !== undefined) dataToSave.hatchingToMatingDays = hatchingToMatingDays;
        if (maxUlikHistoryLimit !== undefined) dataToSave.maxUlikHistoryLimit = maxUlikHistoryLimit;
        if (enableTrutowiska !== undefined) dataToSave.enableTrutowiska = enableTrutowiska;
        if (enablePasieczyskaTowarowe !== undefined) dataToSave.enablePasieczyskaTowarowe = enablePasieczyskaTowarowe;
        if (enablePollenTrapping !== undefined) dataToSave.enablePollenTrapping = enablePollenTrapping;
        if (enableFeedingWintering !== undefined) dataToSave.enableFeedingWintering = enableFeedingWintering;
        if (enableQueenRearing !== undefined) dataToSave.enableQueenRearing = enableQueenRearing;
        if (enableBreedingEvaluation !== undefined) dataToSave.enableBreedingEvaluation = enableBreedingEvaluation;
        if (enableVarroaMonitoring !== undefined) dataToSave.enableVarroaMonitoring = enableVarroaMonitoring;
        if (varroaThresholds !== undefined) dataToSave.varroaThresholds = varroaThresholds;
        if (defaultGraftCount !== undefined) dataToSave.defaultGraftCount = defaultGraftCount;
        if (starterDurationDays !== undefined) dataToSave.starterDurationDays = starterDurationDays;
        if (isolationDay !== undefined) dataToSave.isolationDay = isolationDay;
        if (emergenceDay !== undefined) dataToSave.emergenceDay = emergenceDay;
        if (trelloApiKey !== undefined) dataToSave.trelloApiKey = trelloApiKey;
        if (trelloToken !== undefined) dataToSave.trelloToken = trelloToken;
        if (trelloBoardUrl !== undefined) dataToSave.trelloBoardUrl = trelloBoardUrl;
        if (trelloBoardId !== undefined) dataToSave.trelloBoardId = trelloBoardId;
        if (trelloListId !== undefined) dataToSave.trelloListId = trelloListId;
        if (trelloListStarterId !== undefined) dataToSave.trelloListStarterId = trelloListStarterId;
        if (trelloListFinisherId !== undefined) dataToSave.trelloListFinisherId = trelloListFinisherId;
        if (trelloListIncubatorId !== undefined) dataToSave.trelloListIncubatorId = trelloListIncubatorId;
        if (trelloListCompletedId !== undefined) dataToSave.trelloListCompletedId = trelloListCompletedId;
        await setDoc(docRef, dataToSave, { merge: true });
    } catch (error) {
        app.ports.operationError.send(error.message);
    }
});
}
