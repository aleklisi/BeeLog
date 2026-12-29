module Update.Settings exposing (updateSettings)

import ModelUpdate
import ModelSync exposing (..)
import Ports exposing (jsFetchTrelloBoards)
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.User exposing (..)
import Types.Helpers exposing (..)
import Varroa.Thresholds as VarroaThresholds


updateSettings : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateSettings msg model =
    case msg of
        ToggleDarkMode ->
            Just
                (let
                    newDarkMode =
                        not model.shell.darkMode

                    newModel =
                        (ModelUpdate.updateShell (\sliceShellUpdate222 -> { sliceShellUpdate222 | darkMode = newDarkMode }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ChangeLanguage language ->
            Just
                (let
                    newModel =
                        refreshTodo (ModelUpdate.updateShell (\sliceShellUpdate221 -> { sliceShellUpdate221 | language = language }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ToggleEnableTrutowiska ->
            Just
                (let
                    newEnable =
                        not model.config.enableTrutowiska

                    newFilter =
                        if not newEnable && model.apiaryList.apiaryFilter == "trutowisko" then
                            "all"

                        else
                            model.apiaryList.apiaryFilter

                    disablingCurrent =
                        not newEnable && (model.shell.viewState == MatingApiariesView || model.shell.previousPrimaryView == Just MatingApiariesView)

                    nextView =
                        if disablingCurrent then
                            if model.config.enablePasieczyskaTowarowe then
                                CommercialApiariesView

                            else
                                SettingsView

                        else
                            model.shell.viewState

                    fallbackFilter =
                        if disablingCurrent && model.config.enablePasieczyskaTowarowe then
                            "towarowe"

                        else
                            newFilter

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate220 -> { sliceConfigUpdate220 | enableTrutowiska = newEnable }) (ModelUpdate.updateShell (\sliceShellUpdate219 -> { sliceShellUpdate219 | viewState = nextView, previousPrimaryView = if disablingCurrent then
                                    Nothing

                                else
                                    model.shell.previousPrimaryView, viewHistory = if newEnable then
                                    model.shell.viewHistory

                                else
                                    [] }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate342 -> { sliceApiaryListUpdate342 | apiaryFilter = fallbackFilter }) (model)))))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ToggleEnablePasieczyskaTowarowe ->
            Just
                (let
                    newEnable =
                        not model.config.enablePasieczyskaTowarowe

                    newFilter =
                        if not newEnable && model.apiaryList.apiaryFilter == "towarowe" then
                            if model.config.enableTrutowiska then
                                "trutowisko"

                            else
                                "all"

                        else
                            model.apiaryList.apiaryFilter

                    disablingCurrent =
                        not newEnable && (model.shell.viewState == CommercialApiariesView || model.shell.previousPrimaryView == Just CommercialApiariesView)

                    nextView =
                        if disablingCurrent then
                            if model.config.enableTrutowiska then
                                MatingApiariesView

                            else
                                SettingsView

                        else
                            model.shell.viewState

                    fallbackFilter =
                        if disablingCurrent && model.config.enableTrutowiska then
                            "trutowisko"

                        else
                            newFilter

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate219 -> { sliceConfigUpdate219 | enablePasieczyskaTowarowe = newEnable }) (ModelUpdate.updateShell (\sliceShellUpdate216 -> { sliceShellUpdate216 | viewState = nextView, previousPrimaryView = if disablingCurrent then
                                    Nothing

                                else
                                    model.shell.previousPrimaryView, viewHistory = if newEnable then
                                    model.shell.viewHistory

                                else
                                    [] }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate341 -> { sliceApiaryListUpdate341 | apiaryFilter = fallbackFilter }) (model)))))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ToggleEnableQueenRearing ->
            Just
                (let
                    enabled =
                        not model.config.enableQueenRearing

                    disablingCurrent =
                        not enabled && (model.shell.viewState == QueenRearingView || model.shell.previousPrimaryView == Just QueenRearingView)

                    fallback =
                        if disablingCurrent then
                            if model.config.enablePasieczyskaTowarowe then
                                CommercialApiariesView

                            else if model.config.enableTrutowiska then
                                MatingApiariesView

                            else
                                SettingsView

                        else
                            model.shell.viewState

                    fallbackFilter =
                        if disablingCurrent then
                            if model.config.enablePasieczyskaTowarowe then
                                "towarowe"

                            else if model.config.enableTrutowiska then
                                "trutowisko"

                            else
                                model.apiaryList.apiaryFilter

                        else
                            model.apiaryList.apiaryFilter

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate217 -> { sliceConfigUpdate217 | enableQueenRearing = enabled }) (ModelUpdate.updateShell (\sliceShellUpdate212 -> { sliceShellUpdate212 | viewState = fallback, previousPrimaryView = if disablingCurrent then
                                    Nothing

                                else
                                    model.shell.previousPrimaryView, viewHistory = if enabled then
                                    model.shell.viewHistory

                                else
                                    [] }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate339 -> { sliceApiaryListUpdate339 | apiaryFilter = fallbackFilter }) (model)))))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ToggleEnableBreedingEvaluation ->
            Just
                (if not model.config.enablePasieczyskaTowarowe then
                    ( model, Cmd.none )

                 else
                    let
                        updated =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate214 -> { sliceConfigUpdate214 | enableBreedingEvaluation = not model.config.enableBreedingEvaluation }) (model))
                    in
                    case model.shell.authState of
                        LoggedIn user ->
                            ( updated, saveSettings user updated )

                        LoggedOut ->
                            ( updated, Cmd.none )
                )

        ToggleEnablePollenTrapping ->
            Just
                (if not model.config.enablePasieczyskaTowarowe then
                    ( model, Cmd.none )

                 else
                    let
                        newEnable =
                            not model.config.enablePollenTrapping

                        updated =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate210 -> { sliceConfigUpdate210 | enablePollenTrapping = newEnable }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate194 -> { sliceCommercialHiveUpdate194 | pollenSelectedHiveId = if newEnable then
                                        model.commercialHive.pollenSelectedHiveId

                                    else
                                        Nothing, commercialHiveSubView = if not newEnable && model.commercialHive.commercialHiveSubView == CHSubViewPollen then
                                        CHSubViewHives

                                    else
                                        model.commercialHive.commercialHiveSubView }) (model))))
                    in
                    case model.shell.authState of
                        LoggedIn user ->
                            ( refreshTodo updated, saveSettings user updated )

                        LoggedOut ->
                            ( refreshTodo updated, Cmd.none )
                )

        ToggleEnableFeedingWintering ->
            Just
                (if not model.config.enablePasieczyskaTowarowe then
                    ( model, Cmd.none )

                 else
                    let
                        newEnable =
                            not model.config.enableFeedingWintering

                        updated =
                            ModelUpdate.updateConfig (\sliceConfigUpdate212 -> { sliceConfigUpdate212 | enableFeedingWintering = newEnable }) model
                    in
                    case model.shell.authState of
                        LoggedIn user ->
                            ( refreshTodo updated, saveSettings user updated )

                        LoggedOut ->
                            ( updated, Cmd.none )
                )

        ToggleMainMenu ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate197 -> { sliceShellUpdate197 | menuExpanded = not model.shell.menuExpanded }) (model)), Cmd.none )

        SwitchSettingsTab tab ->
            let
                shouldFetchTrello =
                    tab == TabQueenRearing
                        && String.trim model.config.trelloApiKey /= ""
                        && String.trim model.config.trelloToken /= ""
                        && List.isEmpty model.settings.trelloBoards

                fetchCmd =
                    if shouldFetchTrello then
                        jsFetchTrelloBoards
                            { apiKey = String.trim model.config.trelloApiKey
                            , token = String.trim model.config.trelloToken
                            }

                    else
                        Cmd.none
            in
            Just
                ( ModelUpdate.updateSettings
                    (\sliceSettingsUpdate179 ->
                        { sliceSettingsUpdate179
                            | activeSettingsTab = tab
                            , trelloBusy = sliceSettingsUpdate179.trelloBusy || shouldFetchTrello
                        }
                    )
                    model
                , fetchCmd
                )

        ToggleHiveSection section ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate191 -> { sliceShellUpdate191 | expandedHiveSections = toggleHiveSection section model.shell.expandedHiveSections }) (model)), Cmd.none )

        UpdateQueenSetting setting raw ->
            Just
                (case String.toInt raw of
                    Nothing ->
                        ( model, Cmd.none )

                    Just parsed ->
                        let
                            candidate =
                                case setting of
                                    "graft" ->
                                        (ModelUpdate.updateConfig (\sliceConfigUpdate195 -> { sliceConfigUpdate195 | defaultGraftCount = Basics.max 1 parsed }) (model))

                                    "starter" ->
                                        (ModelUpdate.updateConfig (\sliceConfigUpdate189 -> { sliceConfigUpdate189 | starterDurationDays = clamp 1 10 parsed }) (model))

                                    "isolation" ->
                                        (ModelUpdate.updateConfig (\sliceConfigUpdate182 -> { sliceConfigUpdate182 | isolationDay = parsed }) (model))

                                    _ ->
                                        (ModelUpdate.updateConfig (\sliceConfigUpdate174 -> { sliceConfigUpdate174 | emergenceDay = parsed }) (model))

                            valid =
                                candidate.config.isolationDay > candidate.config.starterDurationDays && candidate.config.emergenceDay >= candidate.config.isolationDay

                            newModel =
                                if valid then
                                    candidate

                                else
                                    ModelUpdate.updateShell (\slice -> { slice | errorMessage = Just "Isolation must follow starter transfer and emergence must not precede isolation." }) candidate

                            cmd =
                                if valid then
                                    case model.shell.authState of
                                        LoggedIn user ->
                                            saveSettings user newModel

                                        _ ->
                                            Cmd.none

                                else
                                    Cmd.none
                        in
                        ( newModel, cmd )
                )

        UpdateVarroaThresholdDraft month method_ level text ->
            Just
                (if model.config.enableVarroaMonitoring && model.config.enablePasieczyskaTowarowe then
                    let
                        updatedDraft =
                            List.map
                                (\row ->
                                    if row.month /= month then
                                        row

                                    else
                                        case ( method_, level ) of
                                            ( "osyp", "safe" ) ->
                                                { row | osypSafe = text }

                                            ( "osyp", "alarm" ) ->
                                                { row | osypAlarm = text }

                                            ( "na100pszczol", "safe" ) ->
                                                { row | powderSafe = text }

                                            ( "na100pszczol", "alarm" ) ->
                                                { row | powderAlarm = text }

                                            _ ->
                                                row
                                )
                                model.settings.varroaThresholdDraft
                    in
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate178 -> { sliceSettingsUpdate178 | varroaThresholdDraft = updatedDraft, varroaThresholdError = Nothing, varroaThresholdNotice = Nothing }) (model)), Cmd.none )

                 else
                    ( model, Cmd.none )
                )

        ToggleVarroaThresholdTable method_ ->
            Just
                (let
                    newExpanded =
                        if List.member method_ model.settings.varroaThresholdTablesExpanded then
                            List.filter (\m -> m /= method_) model.settings.varroaThresholdTablesExpanded

                        else
                            method_ :: model.settings.varroaThresholdTablesExpanded
                 in
                 ( (ModelUpdate.updateSettings (\sliceSettingsUpdate176 -> { sliceSettingsUpdate176 | varroaThresholdTablesExpanded = newExpanded }) (model)), Cmd.none )
                )

        RestoreDefaultVarroaThresholds ->
            Just
                (if model.config.enableVarroaMonitoring && model.config.enablePasieczyskaTowarowe then
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate173 -> { sliceSettingsUpdate173 | varroaThresholdDraft = VarroaThresholds.draftFromThresholds (model.shell.language == EN) VarroaThresholds.defaults, varroaThresholdError = Nothing, varroaThresholdNotice = Nothing }) (model))
                    , Cmd.none
                    )

                 else
                    ( model, Cmd.none )
                )

        SaveVarroaThresholds ->
            Just
                (if not (model.config.enableVarroaMonitoring && model.config.enablePasieczyskaTowarowe) then
                    ( model, Cmd.none )

                 else
                    case VarroaThresholds.thresholdsFromDraft model.settings.varroaThresholdDraft of
                        Err _ ->
                            ( (ModelUpdate.updateSettings (\sliceSettingsUpdate169 -> { sliceSettingsUpdate169 | varroaThresholdError = Just "Nieprawidłowe wartości progów. Popraw pola oznaczone na czerwono i zapisz ponownie.", varroaThresholdNotice = Nothing }) (model))
                            , Cmd.none
                            )

                        Ok parsed ->
                            case VarroaThresholds.validate parsed of
                                Err _ ->
                                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate164 -> { sliceSettingsUpdate164 | varroaThresholdError = Just "Nieprawidłowe wartości progów. Popraw pola oznaczone na czerwono i zapisz ponownie.", varroaThresholdNotice = Nothing }) (model))
                                    , Cmd.none
                                    )

                                Ok valid ->
                                    let
                                        newModel =
                                            (ModelUpdate.updateConfig (\sliceConfigUpdate165 -> { sliceConfigUpdate165 | varroaThresholds = valid }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate158 -> { sliceSettingsUpdate158 | varroaThresholdDraft = VarroaThresholds.draftFromThresholds (model.shell.language == EN) valid, varroaThresholdError = Nothing, varroaThresholdNotice = Just "Zapisano progi." }) (model))))

                                        cmd =
                                            case model.shell.authState of
                                                LoggedIn user ->
                                                    saveSettings user newModel

                                                _ ->
                                                    Cmd.none
                                    in
                                    ( newModel, cmd )
                )

        ToggleEnableVarroaMonitoring ->
            Just
                (let
                    newEnable =
                        not model.config.enableVarroaMonitoring

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate155 -> { sliceConfigUpdate155 | enableVarroaMonitoring = newEnable }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate186 -> { sliceCommercialHiveUpdate186 | commercialHiveSubView = if not newEnable && model.commercialHive.commercialHiveSubView == CHSubViewVarroa then
                                    CHSubViewHives

                                else
                                    model.commercialHive.commercialHiveSubView, varroaSelectedHiveId = if not newEnable then
                                    Nothing

                                else
                                    model.commercialHive.varroaSelectedHiveId, varroaChartDateFrom = if not newEnable then
                                    ""

                                else
                                    model.commercialHive.varroaChartDateFrom, varroaChartDateTo = if not newEnable then
                                    ""

                                else
                                    model.commercialHive.varroaChartDateTo }) (model))))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewFrameTypeInput val ->
            Just
                ( (ModelUpdate.updateSettings (\sliceSettingsUpdate144 -> { sliceSettingsUpdate144 | newFrameTypeInput = val }) (model)), Cmd.none )

        AddFrameType ft ->
            Just
                (if String.trim ft /= "" && not (List.member (String.trim ft) model.config.frameTypes) then
                    let
                        updated =
                            model.config.frameTypes ++ [ String.trim ft ]

                        newModel =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate144 -> { sliceConfigUpdate144 | frameTypes = updated }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate136 -> { sliceSettingsUpdate136 | newFrameTypeInput = "" }) (model))))

                        cmd =
                            case model.shell.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate127 -> { sliceSettingsUpdate127 | newFrameTypeInput = "" }) (model)), Cmd.none )
                )

        RemoveFrameType ft ->
            Just
                (let
                    updated =
                        List.filter (\x -> x /= ft) model.config.frameTypes

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate132 -> { sliceConfigUpdate132 | frameTypes = updated }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewUlikTypeInput val ->
            Just
                ( (ModelUpdate.updateSettings (\sliceSettingsUpdate117 -> { sliceSettingsUpdate117 | newUlikTypeInput = val }) (model)), Cmd.none )

        AddUlikType ut ->
            Just
                (if String.trim ut /= "" && not (List.any (\t -> t.name == String.trim ut) model.config.ulikTypes) then
                    let
                        updated =
                            model.config.ulikTypes ++ [ { name = String.trim ut, chambers = 1 } ]

                        newModel =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate119 -> { sliceConfigUpdate119 | ulikTypes = updated }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate106 -> { sliceSettingsUpdate106 | newUlikTypeInput = "" }) (model))))

                        cmd =
                            case model.shell.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate94 -> { sliceSettingsUpdate94 | newUlikTypeInput = "" }) (model)), Cmd.none )
                )

        RemoveUlikType ut ->
            Just
                (let
                    updated =
                        List.filter (\x -> x.name /= ut) model.config.ulikTypes

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate105 -> { sliceConfigUpdate105 | ulikTypes = updated }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewBreedLineInput val ->
            Just
                ( (ModelUpdate.updateSettings (\sliceSettingsUpdate81 -> { sliceSettingsUpdate81 | newBreedLineInput = val }) (model)), Cmd.none )

        AddBreedLine bl ->
            Just
                (if String.trim bl /= "" && not (List.member (String.trim bl) model.config.breedLines) then
                    let
                        updated =
                            model.config.breedLines ++ [ String.trim bl ]

                        newModel =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate90 -> { sliceConfigUpdate90 | breedLines = updated }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate67 -> { sliceSettingsUpdate67 | newBreedLineInput = "" }) (model))))

                        cmd =
                            case model.shell.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( (ModelUpdate.updateSettings (\sliceSettingsUpdate52 -> { sliceSettingsUpdate52 | newBreedLineInput = "" }) (model)), Cmd.none )
                )

        RemoveBreedLine bl ->
            Just
                (let
                    updated =
                        List.filter (\x -> x /= bl) model.config.breedLines

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate74 -> { sliceConfigUpdate74 | breedLines = updated }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateHatchingToMatingDaysInput str ->
            Just
                (let
                    val =
                        case String.toInt str of
                            Just n ->
                                if n < 1 then
                                    1

                                else if n > 30 then
                                    30

                                else
                                    n

                            Nothing ->
                                model.config.hatchingToMatingDays

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate57 -> { sliceConfigUpdate57 | hatchingToMatingDays = val }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateMaxUlikHistoryLimitInput str ->
            Just
                (let
                    val =
                        case String.toInt str of
                            Just n ->
                                if n < 10 then
                                    10

                                else if n > 60 then
                                    60

                                else
                                    n

                            Nothing ->
                                model.config.maxUlikHistoryLimit

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate39 -> { sliceConfigUpdate39 | maxUlikHistoryLimit = val }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateUlikTypeChambers typeName newChambers ->
            Just
                (let
                    clampedChambers =
                        newChambers
                            |> max 1
                            |> min 4

                    updated =
                        List.map
                            (\ut ->
                                if ut.name == typeName then
                                    { ut | chambers = clampedChambers }

                                else
                                    ut
                            )
                            model.config.ulikTypes

                    newModel =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate20 -> { sliceConfigUpdate20 | ulikTypes = updated }) (model))

                    cmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        _ ->
            Nothing
