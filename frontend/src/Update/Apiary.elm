module Update.Apiary exposing (updateApiary)

import Analytics exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation, navigateToView)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.User exposing (..)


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
                ( { model | showNewApiaryModal = False }, Cmd.none )

        UpdateNewApiaryName name ->
            Just
                ( { model | newApiaryName = name }, Cmd.none )

        UpdateNewApiaryType t ->
            Just
                ( { model | newApiaryType = t }, Cmd.none )

        SubmitCreateApiary ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        let
                            apiarySection =
                                if model.newApiaryType == "trutowisko" then
                                    "mating_hives"

                                else
                                    "commercial_hives"
                        in
                        ( { model | showNewApiaryModal = False }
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
                ( { model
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
                  }
                , Cmd.none
                )

        CloseEditApiaryModal ->
            Just
                ( { model
                    | showEditApiaryModal = Nothing
                    , editApiaryVarroaMethodInput = "osyp"
                    , editApiaryPollenBottomInput = ""
                    , editApiaryPollenTopInput = ""
                    , editApiaryPollenTrappingEnabled = False
                    , editApiaryPollenError = Nothing
                  }
                , Cmd.none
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
                                if apiary.apiaryType == "trutowisko" then
                                    Just ( apiary.pollenBottomTrapIntervalDays, apiary.pollenTopTrapIntervalDays )

                                else
                                    case Maybe.map2 Tuple.pair
                                        (parseInterval model.editApiaryPollenBottomInput)
                                        (parseInterval model.editApiaryPollenTopInput)
                                    of
                                        Just pair ->
                                            Just pair

                                        Nothing ->
                                            if effectivePollenEnabled then
                                                Nothing

                                            else
                                                Just ( apiary.pollenBottomTrapIntervalDays, apiary.pollenTopTrapIntervalDays )
                        in
                        case maybeIntervals of
                            Nothing ->
                                ( { model | editApiaryPollenError = Just "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1." }, Cmd.none )

                            Just ( bottom, top ) ->
                                ( { model
                                    | showEditApiaryModal = Nothing
                                    , editApiaryPollenError = Nothing
                                    , errorMessage = Nothing
                                    , successMessage = Nothing
                                    , apiaries =
                                        List.map
                                            (\a ->
                                                if a.id == apiary.id then
                                                    { a
                                                        | name = model.editApiaryNameInput
                                                        , varroaMonitoringMethod = normalizedVarroaMethod
                                                        , pollenBottomTrapIntervalDays = bottom
                                                        , pollenTopTrapIntervalDays = top
                                                        , pollenTrappingEnabled = effectivePollenEnabled
                                                    }

                                                else
                                                    a
                                            )
                                            model.apiaries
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
