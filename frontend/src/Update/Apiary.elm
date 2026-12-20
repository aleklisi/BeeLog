module Update.Apiary exposing (initApiaryDraft, updateApiary)

import ModelUpdate
import Analytics exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, navigateToView)
import ModelSync exposing (refreshTodo)
import Pollen.Bulk exposing (..)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.User exposing (..)


initApiaryDraft : Apiary -> Model -> Model
initApiaryDraft apiary model =
    (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate282 -> { sliceApiaryListUpdate282 | showEditApiaryModal = Just apiary, editApiaryNameInput = apiary.name, editApiaryVarroaMethodInput = if apiary.varroaMonitoringMethod == "na100pszczol" then
                "na100pszczol"

            else
                "osyp", editApiaryPollenBottomInput = String.fromInt apiary.pollenBottomTrapIntervalDays, editApiaryPollenTopInput = String.fromInt apiary.pollenTopTrapIntervalDays, editApiaryPollenTrappingEnabled = apiary.pollenTrappingEnabled, editApiaryPollenError = Nothing, editApiaryBulkPollenTrapInput = "", bulkPollenTrapConfirm = Nothing }) (model))


updateApiary : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateApiary msg model =
    case msg of
        NavigateTo state ->
            Just (navigateToView state model)

        NavigateBack fallback ->
            Just
                (case model.shell.viewHistory of
                    next :: rest ->
                        applyNavigation KeepHistory next (ModelUpdate.updateShell (\sliceShellUpdate79 -> { sliceShellUpdate79 | viewHistory = rest }) (model))

                    [] ->
                        applyNavigation KeepHistory fallback model
                )

        OpenNewApiaryModal ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate281 -> { sliceApiaryListUpdate281 | showNewApiaryModal = True, newApiaryName = "", newApiaryError = Nothing, newApiaryType = if model.shell.viewState == MatingApiariesView then
                            "trutowisko"

                        else if model.shell.viewState == CommercialApiariesView then
                            "towarowe"

                        else if model.config.enablePasieczyskaTowarowe then
                            "towarowe"

                        else
                            "trutowisko" }) (model))
                , Cmd.none
                )

        SetApiaryFilter filter ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate279 -> { sliceApiaryListUpdate279 | apiaryFilter = filter }) (model)), Cmd.none )

        CloseNewApiaryModal ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate276 -> { sliceApiaryListUpdate276 | showNewApiaryModal = False, newApiaryError = Nothing }) (model)), Cmd.none )

        UpdateNewApiaryName name ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate272 -> { sliceApiaryListUpdate272 | newApiaryName = name, newApiaryError = Nothing }) (model)), Cmd.none )

        UpdateNewApiaryType t ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate267 -> { sliceApiaryListUpdate267 | newApiaryType = t }) (model)), Cmd.none )

        SubmitCreateApiary ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        if String.isEmpty (String.trim model.apiaryList.newApiaryName) then
                            ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate261 -> { sliceApiaryListUpdate261 | newApiaryError = Just "Nazwa pasieczyska jest wymagana" }) (model)), Cmd.none )

                        else
                            let
                                apiarySection =
                                    if model.apiaryList.newApiaryType == "trutowisko" then
                                        "mating_hives"

                                    else
                                        "commercial_hives"
                            in
                            ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate254 -> { sliceApiaryListUpdate254 | showNewApiaryModal = False, newApiaryError = Nothing }) (model))
                            , Cmd.batch
                                [ jsCreateApiary { name = model.apiaryList.newApiaryName, apiaryType = model.apiaryList.newApiaryType, uid = user.uid }
                                , trackFeatureUsedCmd apiarySection "create_apiary"
                                ]
                            )

                    _ ->
                        ( model, Cmd.none )
                )

        OpenEditApiaryModal apiary ->
            Just
                ( initApiaryDraft apiary model
                , Cmd.none
                )

        CloseEditApiaryModal ->
            let
                inSettingsTab =
                    model.commercialHive.commercialHiveSubView == CHSubViewSettings || model.matingApiary.matingApiarySubView == MatingSubViewSettings

                savedApiary =
                    case model.apiaryList.showEditApiaryModal of
                        Just apiary ->
                            List.head (List.filter (\a -> a.id == apiary.id) model.data.apiaries)

                        Nothing ->
                            Nothing
            in
            Just
                (case ( inSettingsTab, savedApiary ) of
                    ( True, Just apiary ) ->
                        ( initApiaryDraft apiary model, Cmd.none )

                    _ ->
                        ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate246 -> { sliceApiaryListUpdate246 | showEditApiaryModal = Nothing, editApiaryVarroaMethodInput = "osyp", editApiaryPollenBottomInput = "", editApiaryPollenTopInput = "", editApiaryPollenTrappingEnabled = False, editApiaryPollenError = Nothing, editApiaryBulkPollenTrapInput = "", bulkPollenTrapConfirm = Nothing }) (model))
                        , Cmd.none
                        )
                )

        UpdateEditApiaryNameInput name ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate237 -> { sliceApiaryListUpdate237 | editApiaryNameInput = name }) (model)), Cmd.none )

        UpdateEditApiaryVarroaMethodInput method ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate227 -> { sliceApiaryListUpdate227 | editApiaryVarroaMethodInput = if method == "na100pszczol" then
                            "na100pszczol"

                        else
                            "osyp" }) (model))
                , Cmd.none
                )

        UpdateEditApiaryPollenBottomInput value ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate216 -> { sliceApiaryListUpdate216 | editApiaryPollenBottomInput = value, editApiaryPollenError = Nothing }) (model)), Cmd.none )

        UpdateEditApiaryPollenTopInput value ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate204 -> { sliceApiaryListUpdate204 | editApiaryPollenTopInput = value, editApiaryPollenError = Nothing }) (model)), Cmd.none )

        UpdateEditApiaryPollenTrappingEnabled value ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate191 -> { sliceApiaryListUpdate191 | editApiaryPollenTrappingEnabled = value, editApiaryPollenError = Nothing }) (model)), Cmd.none )

        UpdateEditApiaryBulkPollenTrapInput value ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate177 -> { sliceApiaryListUpdate177 | editApiaryBulkPollenTrapInput = value, bulkPollenTrapConfirm = Nothing }) (model))
                , Cmd.none
                )

        OpenBulkPollenTrapConfirm ->
            Just
                (case model.apiaryList.showEditApiaryModal of
                    Just apiary ->
                        ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate162 -> { sliceApiaryListUpdate162 | bulkPollenTrapConfirm = Just { apiaryId = apiary.id, trap = model.apiaryList.editApiaryBulkPollenTrapInput, hiveCount = apiary.hiveCount } }) (model))
                        , jsFocusElement "apiary-bulk-pollen-trap-confirm"
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        CloseBulkPollenTrapConfirm ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate146 -> { sliceApiaryListUpdate146 | bulkPollenTrapConfirm = Nothing }) (model))
                , jsFocusElement "apiary-bulk-pollen-trap-apply"
                )

        SubmitBulkPollenTrap ->
            Just
                (case model.apiaryList.bulkPollenTrapConfirm of
                    Just { apiaryId, trap, hiveCount } ->
                        let
                            normalizedTrap =
                                Pollen.Bulk.normalizeTrap trap

                            enabled =
                                Pollen.Bulk.apiaryEnabledAfterApply normalizedTrap

                            updatedHives =
                                List.map
                                    (\h ->
                                        if h.apiaryId == apiaryId then
                                            Pollen.Bulk.applyTrap model.shell.currentDate normalizedTrap [ h ]
                                                |> List.head
                                                |> Maybe.withDefault h

                                        else
                                            h
                                    )
                                    model.data.hives

                            updatedApiaries =
                                List.map
                                    (\a ->
                                        if a.id == apiaryId then
                                            { a
                                            | pollenTrappingEnabled = enabled
                                            , hives = List.filter (\h -> h.apiaryId == apiaryId) updatedHives
                                            }

                                        else
                                            a
                                    )
                                    model.data.apiaries

                            baseModel =
                                (ModelUpdate.updateData (\sliceDataUpdate33 -> { sliceDataUpdate33 | hives = updatedHives, apiaries = updatedApiaries }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate7 -> { slicePerformanceUpdate7 | performanceCacheKey = "" }) (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate129 -> { sliceApiaryListUpdate129 | editApiaryPollenTrappingEnabled = enabled, bulkPollenTrapConfirm = Nothing }) (model)))))
                        in
                        ( refreshTodo baseModel
                        , Cmd.batch
                            [ jsApplyApiaryPollenTrap { apiaryId = apiaryId, trap = normalizedTrap, date = model.shell.currentDate }
                            , jsFocusElement "apiary-bulk-pollen-trap-apply"
                            ]
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        CopyApiaryNfcLink ->
            Just
                (case model.apiaryList.showEditApiaryModal of
                    Just apiary ->
                        ( model, jsCopyText (model.shell.baseUrl ++ "#apiary/" ++ apiary.id) )

                    Nothing ->
                        ( model, Cmd.none )
                )

        WriteApiaryNfcLink ->
            Just
                (case model.apiaryList.showEditApiaryModal of
                    Just apiary ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate77 -> { sliceShellUpdate77 | nfcOperation = "writing" }) (model)), jsWriteNfc (model.shell.baseUrl ++ "#apiary/" ++ apiary.id) )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SubmitUpdateApiary ->
            Just
                (case model.apiaryList.showEditApiaryModal of
                    Just apiary ->
                        let
                            normalizedVarroaMethod =
                                if apiary.apiaryType == "trutowisko" then
                                    if apiary.varroaMonitoringMethod == "na100pszczol" then
                                        "na100pszczol"

                                    else
                                        "osyp"

                                else if model.apiaryList.editApiaryVarroaMethodInput == "na100pszczol" then
                                    "na100pszczol"

                                else
                                    "osyp"

                            effectivePollenEnabled =
                                if apiary.apiaryType == "trutowisko" then
                                    apiary.pollenTrappingEnabled

                                else
                                    model.apiaryList.editApiaryPollenTrappingEnabled

                            maybeIntervals =
                                if apiary.apiaryType == "trutowisko" || not effectivePollenEnabled then
                                    Just ( apiary.pollenBottomTrapIntervalDays, apiary.pollenTopTrapIntervalDays )

                                else
                                    Maybe.map2 Tuple.pair
                                        (parseInterval model.apiaryList.editApiaryPollenBottomInput)
                                        (parseInterval model.apiaryList.editApiaryPollenTopInput)
                        in
                        case maybeIntervals of
                            Nothing ->
                                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate111 -> { sliceApiaryListUpdate111 | editApiaryPollenError = Just "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1." }) (model)), Cmd.none )

                            Just ( bottom, top ) ->
                                let
                                    updatedApiary =
                                        { apiary
                                            | name = model.apiaryList.editApiaryNameInput
                                            , varroaMonitoringMethod = normalizedVarroaMethod
                                            , pollenBottomTrapIntervalDays = bottom
                                            , pollenTopTrapIntervalDays = top
                                            , pollenTrappingEnabled = effectivePollenEnabled
                                        }

                                    updatedApiaries =
                                        List.map
                                            (\a ->
                                                if a.id == apiary.id then
                                                    updatedApiary

                                                else
                                                    a
                                            )
                                            model.data.apiaries
                                in
                                ( (ModelUpdate.updateData (\sliceDataUpdate31 -> { sliceDataUpdate31 | apiaries = updatedApiaries }) (ModelUpdate.updateShell (\sliceShellUpdate75 -> { sliceShellUpdate75 | errorMessage = Nothing, successMessage = Nothing }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate92 -> { sliceApiaryListUpdate92 | showEditApiaryModal = Just updatedApiary, editApiaryVarroaMethodInput = normalizedVarroaMethod, editApiaryPollenBottomInput = String.fromInt bottom, editApiaryPollenTopInput = String.fromInt top, editApiaryPollenTrappingEnabled = effectivePollenEnabled, editApiaryPollenError = Nothing }) (model)))))
                                , jsUpdateApiary { apiaryId = apiary.id, name = model.apiaryList.editApiaryNameInput, varroaMonitoringMethod = normalizedVarroaMethod, pollenBottomTrapIntervalDays = bottom, pollenTopTrapIntervalDays = top, pollenTrappingEnabled = effectivePollenEnabled }
                                )

                    Nothing ->
                        ( model, Cmd.none )
                )

        OpenDeleteApiaryModal apiary ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate72 -> { sliceApiaryListUpdate72 | showDeleteApiaryModal = Just apiary }) (model)), Cmd.none )

        CloseDeleteApiaryModal ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate51 -> { sliceApiaryListUpdate51 | showDeleteApiaryModal = Nothing }) (model)), Cmd.none )

        SubmitDeleteApiary apiaryId ->
            Just
                ( (ModelUpdate.updateApiaryList (\sliceApiaryListUpdate29 -> { sliceApiaryListUpdate29 | showDeleteApiaryModal = Nothing }) (model))
                , jsDeleteApiary { apiaryId = apiaryId }
                )

        _ ->
            Nothing


parseInterval : String -> Maybe Int
parseInterval value =
    case String.toInt (String.trim value) of
        Just days ->
            if days >= 1 then
                Just days

            else
                Nothing

        Nothing ->
            Nothing
