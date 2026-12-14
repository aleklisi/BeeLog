module Update.Settings exposing (updateSettings)

import ModelSync exposing (..)
import Types.Core exposing (..)
import Types.User exposing (..)
import Types.Helpers exposing (..)


updateSettings : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateSettings msg model =
    case msg of
        ToggleDarkMode ->
            Just
                (let
                    newDarkMode =
                        not model.darkMode

                    newModel =
                        { model | darkMode = newDarkMode }

                    cmd =
                        case model.authState of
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
                        refreshTodo { model | language = language }

                    cmd =
                        case model.authState of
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
                        not model.enableTrutowiska

                    newFilter =
                        if not newEnable && model.apiaryFilter == "trutowisko" then
                            "all"

                        else
                            model.apiaryFilter

                    disablingCurrent =
                        not newEnable && (model.viewState == MatingApiariesView || model.previousPrimaryView == Just MatingApiariesView)

                    nextView =
                        if disablingCurrent then
                            if model.enablePasieczyskaTowarowe then
                                CommercialApiariesView

                            else
                                SettingsView

                        else
                            model.viewState

                    fallbackFilter =
                        if disablingCurrent && model.enablePasieczyskaTowarowe then
                            "towarowe"

                        else
                            newFilter

                    newModel =
                        { model
                            | enableTrutowiska = newEnable
                            , apiaryFilter = fallbackFilter
                            , viewState = nextView
                            , previousPrimaryView =
                                if disablingCurrent then
                                    Nothing

                                else
                                    model.previousPrimaryView
                            , viewHistory =
                                if newEnable then
                                    model.viewHistory

                                else
                                    []
                        }

                    cmd =
                        case model.authState of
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
                        not model.enablePasieczyskaTowarowe

                    newFilter =
                        if not newEnable && model.apiaryFilter == "towarowe" then
                            if model.enableTrutowiska then
                                "trutowisko"

                            else
                                "all"

                        else
                            model.apiaryFilter

                    disablingCurrent =
                        not newEnable && (model.viewState == CommercialApiariesView || model.previousPrimaryView == Just CommercialApiariesView)

                    nextView =
                        if disablingCurrent then
                            if model.enableTrutowiska then
                                MatingApiariesView

                            else
                                SettingsView

                        else
                            model.viewState

                    fallbackFilter =
                        if disablingCurrent && model.enableTrutowiska then
                            "trutowisko"

                        else
                            newFilter

                    newModel =
                        { model
                            | enablePasieczyskaTowarowe = newEnable
                            , apiaryFilter = fallbackFilter
                            , viewState = nextView
                            , previousPrimaryView =
                                if disablingCurrent then
                                    Nothing

                                else
                                    model.previousPrimaryView
                            , viewHistory =
                                if newEnable then
                                    model.viewHistory

                                else
                                    []
                        }

                    cmd =
                        case model.authState of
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
                        not model.enableQueenRearing

                    disablingCurrent =
                        not enabled && (model.viewState == QueenRearingView || model.previousPrimaryView == Just QueenRearingView)

                    fallback =
                        if disablingCurrent then
                            if model.enablePasieczyskaTowarowe then
                                CommercialApiariesView

                            else if model.enableTrutowiska then
                                MatingApiariesView

                            else
                                SettingsView

                        else
                            model.viewState

                    fallbackFilter =
                        if disablingCurrent then
                            if model.enablePasieczyskaTowarowe then
                                "towarowe"

                            else if model.enableTrutowiska then
                                "trutowisko"

                            else
                                model.apiaryFilter

                        else
                            model.apiaryFilter

                    newModel =
                        { model
                            | enableQueenRearing = enabled
                            , viewState = fallback
                            , apiaryFilter = fallbackFilter
                            , previousPrimaryView =
                                if disablingCurrent then
                                    Nothing

                                else
                                    model.previousPrimaryView
                            , viewHistory =
                                if enabled then
                                    model.viewHistory

                                else
                                    []
                        }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        ToggleEnableBreedingEvaluation ->
            Just
                (if not model.enablePasieczyskaTowarowe then
                    ( model, Cmd.none )

                 else
                    let
                        updated =
                            { model | enableBreedingEvaluation = not model.enableBreedingEvaluation }
                    in
                    case model.authState of
                        LoggedIn user ->
                            ( updated, saveSettings user updated )

                        LoggedOut ->
                            ( updated, Cmd.none )
                )

        ToggleMainMenu ->
            Just
                ( { model | menuExpanded = not model.menuExpanded }, Cmd.none )

        ToggleSettingsSection section ->
            Just
                (let
                    newExpanded =
                        if List.member section model.expandedSettingsSections then
                            List.filter (\s -> s /= section) model.expandedSettingsSections

                        else
                            section :: model.expandedSettingsSections
                 in
                 ( { model | expandedSettingsSections = newExpanded }, Cmd.none )
                )

        ToggleHiveSection section ->
            Just
                ( { model | expandedHiveSections = toggleHiveSection section model.expandedHiveSections }, Cmd.none )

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
                                        { model | defaultGraftCount = Basics.max 1 parsed }

                                    "starter" ->
                                        { model | starterDurationDays = clamp 1 10 parsed }

                                    "isolation" ->
                                        { model | isolationDay = parsed }

                                    _ ->
                                        { model | emergenceDay = parsed }

                            valid =
                                candidate.isolationDay > candidate.starterDurationDays && candidate.emergenceDay >= candidate.isolationDay

                            newModel =
                                if valid then
                                    candidate

                                else
                                    { candidate | errorMessage = Just "Isolation must follow starter transfer and emergence must not precede isolation." }

                            cmd =
                                if valid then
                                    case model.authState of
                                        LoggedIn user ->
                                            saveSettings user newModel

                                        _ ->
                                            Cmd.none

                                else
                                    Cmd.none
                        in
                        ( newModel, cmd )
                )

        ToggleEnableVarroaMonitoring ->
            Just
                (let
                    newEnable =
                        not model.enableVarroaMonitoring

                    newModel =
                        { model
                            | enableVarroaMonitoring = newEnable
                            , commercialHiveSubView =
                                if not newEnable && model.commercialHiveSubView == CHSubViewVarroa then
                                    CHSubViewHives

                                else
                                    model.commercialHiveSubView
                            , varroaSelectedHiveId =
                                if not newEnable then
                                    Nothing

                                else
                                    model.varroaSelectedHiveId
                            , varroaChartDateFrom =
                                if not newEnable then
                                    ""

                                else
                                    model.varroaChartDateFrom
                            , varroaChartDateTo =
                                if not newEnable then
                                    ""

                                else
                                    model.varroaChartDateTo
                        }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewFrameTypeInput val ->
            Just
                ( { model | newFrameTypeInput = val }, Cmd.none )

        AddFrameType ft ->
            Just
                (if String.trim ft /= "" && not (List.member (String.trim ft) model.frameTypes) then
                    let
                        updated =
                            model.frameTypes ++ [ String.trim ft ]

                        newModel =
                            { model | frameTypes = updated, newFrameTypeInput = "" }

                        cmd =
                            case model.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( { model | newFrameTypeInput = "" }, Cmd.none )
                )

        RemoveFrameType ft ->
            Just
                (let
                    updated =
                        List.filter (\x -> x /= ft) model.frameTypes

                    newModel =
                        { model | frameTypes = updated }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewUlikTypeInput val ->
            Just
                ( { model | newUlikTypeInput = val }, Cmd.none )

        AddUlikType ut ->
            Just
                (if String.trim ut /= "" && not (List.member (String.trim ut) model.ulikTypes) then
                    let
                        updated =
                            model.ulikTypes ++ [ String.trim ut ]

                        newModel =
                            { model | ulikTypes = updated, newUlikTypeInput = "" }

                        cmd =
                            case model.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( { model | newUlikTypeInput = "" }, Cmd.none )
                )

        RemoveUlikType ut ->
            Just
                (let
                    updated =
                        List.filter (\x -> x /= ut) model.ulikTypes

                    newModel =
                        { model | ulikTypes = updated }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        UpdateNewBreedLineInput val ->
            Just
                ( { model | newBreedLineInput = val }, Cmd.none )

        AddBreedLine bl ->
            Just
                (if String.trim bl /= "" && not (List.member (String.trim bl) model.breedLines) then
                    let
                        updated =
                            model.breedLines ++ [ String.trim bl ]

                        newModel =
                            { model | breedLines = updated, newBreedLineInput = "" }

                        cmd =
                            case model.authState of
                                LoggedIn user ->
                                    saveSettings user newModel

                                _ ->
                                    Cmd.none
                    in
                    ( newModel, cmd )

                 else
                    ( { model | newBreedLineInput = "" }, Cmd.none )
                )

        RemoveBreedLine bl ->
            Just
                (let
                    updated =
                        List.filter (\x -> x /= bl) model.breedLines

                    newModel =
                        { model | breedLines = updated }

                    cmd =
                        case model.authState of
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
                                model.hatchingToMatingDays

                    newModel =
                        { model | hatchingToMatingDays = val }

                    cmd =
                        case model.authState of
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
                                model.maxUlikHistoryLimit

                    newModel =
                        { model | maxUlikHistoryLimit = val }

                    cmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user newModel

                            _ ->
                                Cmd.none
                 in
                 ( newModel, cmd )
                )

        _ ->
            Nothing
