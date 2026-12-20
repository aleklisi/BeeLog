module Update.Apiary exposing (initApiaryDraft, updateApiary)

import Analytics exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, navigateToView)
import ModelSync exposing (refreshTodo)
import Pollen.Bulk exposing (..)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.User exposing (..)


initApiaryDraft : Apiary -> Model -> Model
initApiaryDraft apiary model =
    { model
        | showEditApiaryModal = Just apiary
        , editApiaryNameInput = apiary.name
        , editApiaryVarroaMethodInput =
            if apiary.varroaMonitoringMethod == "na100pszczol" then
                "na100pszczol"

            else
                "osyp"
        , editApiaryPollenBottomInput = String.fromInt apiary.pollenBottomTrapIntervalDays
        , editApiaryPollenTopInput = String.fromInt apiary.pollenTopTrapIntervalDays
        , editApiaryPollenTrappingEnabled = apiary.pollenTrappingEnabled
        , editApiaryPollenError = Nothing
        , editApiaryBulkPollenTrapInput = ""
        , bulkPollenTrapConfirm = Nothing
    }


updateApiary : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateApiary msg model =
    case msg of
        NavigateTo state ->
            Just (navigateToView state model)

        NavigateBack fallback ->
            Just
                (case model.viewHistory of
                    next :: rest ->
                        applyNavigation KeepHistory next { model | viewHistory = rest }

                    [] ->
                        applyNavigation KeepHistory fallback model
                )

        OpenNewApiaryModal ->
            Just
                ( { model
                    | showNewApiaryModal = True
                    , newApiaryName = ""
                    , newApiaryError = Nothing
                    , newApiaryType =
                        if model.viewState == MatingApiariesView then
                            "trutowisko"

                        else if model.viewState == CommercialApiariesView then
                            "towarowe"

                        else if model.enablePasieczyskaTowarowe then
                            "towarowe"

                        else
                            "trutowisko"
                  }
                , Cmd.none
                )

        SetApiaryFilter filter ->
            Just
                ( { model | apiaryFilter = filter }, Cmd.none )

        CloseNewApiaryModal ->
            Just
                ( { model | showNewApiaryModal = False, newApiaryError = Nothing }, Cmd.none )

        UpdateNewApiaryName name ->
            Just
                ( { model | newApiaryName = name, newApiaryError = Nothing }, Cmd.none )

        UpdateNewApiaryType t ->
            Just
                ( { model | newApiaryType = t }, Cmd.none )

        SubmitCreateApiary ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        if String.isEmpty (String.trim model.newApiaryName) then
                            ( { model | newApiaryError = Just "Nazwa pasieczyska jest wymagana" }, Cmd.none )

                        else
                            let
                                apiarySection =
                                    if model.newApiaryType == "trutowisko" then
                                        "mating_hives"

                                    else
                                        "commercial_hives"
                            in
                            ( { model | showNewApiaryModal = False, newApiaryError = Nothing }
                            , Cmd.batch
                                [ jsCreateApiary { name = model.newApiaryName, apiaryType = model.newApiaryType, uid = user.uid }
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
                    model.commercialHiveSubView == CHSubViewSettings || model.matingApiarySubView == MatingSubViewSettings

                savedApiary =
                    case model.showEditApiaryModal of
                        Just apiary ->
                            List.head (List.filter (\a -> a.id == apiary.id) model.apiaries)

                        Nothing ->
                            Nothing
            in
            Just
                (case ( inSettingsTab, savedApiary ) of
                    ( True, Just apiary ) ->
                        ( initApiaryDraft apiary model, Cmd.none )

                    _ ->
                        ( { model
                            | showEditApiaryModal = Nothing
                            , editApiaryVarroaMethodInput = "osyp"
                            , editApiaryPollenBottomInput = ""
                            , editApiaryPollenTopInput = ""
                            , editApiaryPollenTrappingEnabled = False
                            , editApiaryPollenError = Nothing
                            , editApiaryBulkPollenTrapInput = ""
                            , bulkPollenTrapConfirm = Nothing
                          }
                        , Cmd.none
                        )
                )

        UpdateEditApiaryNameInput name ->
            Just
                ( { model | editApiaryNameInput = name }, Cmd.none )

        UpdateEditApiaryVarroaMethodInput method ->
            Just
                ( { model
                    | editApiaryVarroaMethodInput =
                        if method == "na100pszczol" then
                            "na100pszczol"

                        else
                            "osyp"
                  }
                , Cmd.none
                )

        UpdateEditApiaryPollenBottomInput value ->
            Just
                ( { model | editApiaryPollenBottomInput = value, editApiaryPollenError = Nothing }, Cmd.none )

        UpdateEditApiaryPollenTopInput value ->
            Just
                ( { model | editApiaryPollenTopInput = value, editApiaryPollenError = Nothing }, Cmd.none )

        UpdateEditApiaryPollenTrappingEnabled value ->
            Just
                ( { model | editApiaryPollenTrappingEnabled = value, editApiaryPollenError = Nothing }, Cmd.none )

        UpdateEditApiaryBulkPollenTrapInput value ->
            Just
                ( { model
                    | editApiaryBulkPollenTrapInput = value
                    , bulkPollenTrapConfirm = Nothing
                  }
                , Cmd.none
                )

        OpenBulkPollenTrapConfirm ->
            Just
                (case model.showEditApiaryModal of
                    Just apiary ->
                        ( { model
                            | bulkPollenTrapConfirm = Just { apiaryId = apiary.id, trap = model.editApiaryBulkPollenTrapInput, hiveCount = apiary.hiveCount }
                          }
                        , jsFocusElement "apiary-bulk-pollen-trap-confirm"
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        CloseBulkPollenTrapConfirm ->
            Just
                ( { model | bulkPollenTrapConfirm = Nothing }
                , jsFocusElement "apiary-bulk-pollen-trap-apply"
                )

        SubmitBulkPollenTrap ->
            Just
                (case model.bulkPollenTrapConfirm of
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
                                            Pollen.Bulk.applyTrap model.currentDate normalizedTrap [ h ]
                                                |> List.head
                                                |> Maybe.withDefault h

                                        else
                                            h
                                    )
                                    model.hives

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
                                    model.apiaries

                            baseModel =
                                { model
                                    | hives = updatedHives
                                    , apiaries = updatedApiaries
                                    , editApiaryPollenTrappingEnabled = enabled
                                    , bulkPollenTrapConfirm = Nothing
                                    , performanceCacheKey = ""
                                  }
                        in
                        ( refreshTodo baseModel
                        , Cmd.batch
                            [ jsApplyApiaryPollenTrap { apiaryId = apiaryId, trap = normalizedTrap, date = model.currentDate }
                            , jsFocusElement "apiary-bulk-pollen-trap-apply"
                            ]
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        CopyApiaryNfcLink ->
            Just
                (case model.showEditApiaryModal of
                    Just apiary ->
                        ( model, jsCopyText (model.baseUrl ++ "#apiary/" ++ apiary.id) )

                    Nothing ->
                        ( model, Cmd.none )
                )

        WriteApiaryNfcLink ->
            Just
                (case model.showEditApiaryModal of
                    Just apiary ->
                        ( { model | nfcOperation = "writing" }, jsWriteNfc (model.baseUrl ++ "#apiary/" ++ apiary.id) )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SubmitUpdateApiary ->
            Just
                (case model.showEditApiaryModal of
                    Just apiary ->
                        let
                            normalizedVarroaMethod =
                                if apiary.apiaryType == "trutowisko" then
                                    if apiary.varroaMonitoringMethod == "na100pszczol" then
                                        "na100pszczol"

                                    else
                                        "osyp"

                                else if model.editApiaryVarroaMethodInput == "na100pszczol" then
                                    "na100pszczol"

                                else
                                    "osyp"

                            effectivePollenEnabled =
                                if apiary.apiaryType == "trutowisko" then
                                    apiary.pollenTrappingEnabled

                                else
                                    model.editApiaryPollenTrappingEnabled

                            maybeIntervals =
                                if apiary.apiaryType == "trutowisko" || not effectivePollenEnabled then
                                    Just ( apiary.pollenBottomTrapIntervalDays, apiary.pollenTopTrapIntervalDays )

                                else
                                    Maybe.map2 Tuple.pair
                                        (parseInterval model.editApiaryPollenBottomInput)
                                        (parseInterval model.editApiaryPollenTopInput)
                        in
                        case maybeIntervals of
                            Nothing ->
                                ( { model | editApiaryPollenError = Just "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1." }, Cmd.none )

                            Just ( bottom, top ) ->
                                let
                                    updatedApiary =
                                        { apiary
                                            | name = model.editApiaryNameInput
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
                                            model.apiaries
                                in
                                ( { model
                                    | showEditApiaryModal = Just updatedApiary
                                    , editApiaryVarroaMethodInput = normalizedVarroaMethod
                                    , editApiaryPollenBottomInput = String.fromInt bottom
                                    , editApiaryPollenTopInput = String.fromInt top
                                    , editApiaryPollenTrappingEnabled = effectivePollenEnabled
                                    , editApiaryPollenError = Nothing
                                    , errorMessage = Nothing
                                    , successMessage = Nothing
                                    , apiaries = updatedApiaries
                                  }
                                , jsUpdateApiary { apiaryId = apiary.id, name = model.editApiaryNameInput, varroaMonitoringMethod = normalizedVarroaMethod, pollenBottomTrapIntervalDays = bottom, pollenTopTrapIntervalDays = top, pollenTrappingEnabled = effectivePollenEnabled }
                                )

                    Nothing ->
                        ( model, Cmd.none )
                )

        OpenDeleteApiaryModal apiary ->
            Just
                ( { model | showDeleteApiaryModal = Just apiary }, Cmd.none )

        CloseDeleteApiaryModal ->
            Just
                ( { model | showDeleteApiaryModal = Nothing }, Cmd.none )

        SubmitDeleteApiary apiaryId ->
            Just
                ( { model | showDeleteApiaryModal = Nothing }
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
