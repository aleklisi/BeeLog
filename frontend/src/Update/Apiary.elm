module Update.Apiary exposing (updateApiary)

import Types.Core exposing (Model, Msg(..), User, ViewState(..), Apiary, AuthState(..))
import Ports exposing (..)
import Navigation exposing (applyNavigation, NavigationHistoryMode(..))
import Analytics exposing (..)


updateApiary : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateApiary msg model =
    case msg of
        NavigateTo viewState ->
            let
                ( nextModel, cmd ) = applyNavigation RecordView viewState model
            in
            Just ( nextModel, cmd )

        NavigateBack previousView ->
            let
                ( nextModel, cmd ) = applyNavigation KeepHistory previousView model
            in
            Just ( nextModel, cmd )

        OpenNewApiaryModal ->
            Just ( { model | showNewApiaryModal = True, newApiaryName = "", newApiaryType = "towarowe" }, Cmd.none )

        CloseNewApiaryModal ->
            Just ( { model | showNewApiaryModal = False, newApiaryName = "", newApiaryType = "towarowe" }, Cmd.none )

        UpdateNewApiaryName name ->
            Just ( { model | newApiaryName = name }, Cmd.none )

        UpdateNewApiaryType apiaryType ->
            Just ( { model | newApiaryType = apiaryType }, Cmd.none )

        SubmitCreateApiary ->
            if String.trim model.newApiaryName /= "" then
                case model.authState of
                    LoggedIn user ->
                        let
                            apiaryType = model.newApiaryType
                        in
                        Just ( { model | showNewApiaryModal = False }, jsCreateApiary { uid = user.uid, name = String.trim model.newApiaryName, apiaryType = apiaryType } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        OpenEditApiaryModal apiary ->
            Just ( { model | showEditApiaryModal = Just apiary, editApiaryNameInput = apiary.name, editApiaryVarroaMethodInput = if apiary.varroaMonitoringMethod == "na100pszczol" then "na100pszczol" else "osyp" }, Cmd.none )

        CloseEditApiaryModal ->
            Just ( { model | showEditApiaryModal = Nothing, editApiaryNameInput = "", editApiaryVarroaMethodInput = "osyp" }, Cmd.none )

        UpdateEditApiaryNameInput name ->
            Just ( { model | editApiaryNameInput = name }, Cmd.none )

        UpdateEditApiaryVarroaMethodInput method ->
            Just ( { model | editApiaryVarroaMethodInput = if method == "na100pszczol" then "na100pszczol" else "osyp" }, Cmd.none )

        SubmitUpdateApiary ->
            case model.showEditApiaryModal of
                Just apiary ->
                    if String.trim model.editApiaryNameInput /= "" then
                        case model.authState of
                            LoggedIn user ->
                                Just ( { model | showEditApiaryModal = Nothing, editApiaryNameInput = "", editApiaryVarroaMethodInput = "osyp" }, jsUpdateApiary { apiaryId = apiary.id, name = String.trim model.editApiaryNameInput, varroaMonitoringMethod = if apiary.apiaryType == "trutowisko" then (if apiary.varroaMonitoringMethod == "na100pszczol" then "na100pszczol" else "osyp") else if model.editApiaryVarroaMethodInput == "na100pszczol" then "na100pszczol" else "osyp" } )

                            _ ->
                                Just ( model, Cmd.none )
                    else
                        Just ( model, Cmd.none )

                Nothing ->
                    Just ( model, Cmd.none )

        OpenDeleteApiaryModal apiary ->
            Just ( { model | showDeleteApiaryModal = Just apiary }, Cmd.none )

        CloseDeleteApiaryModal ->
            Just ( { model | showDeleteApiaryModal = Nothing }, Cmd.none )

        SubmitDeleteApiary apiaryId ->
            case model.authState of
                LoggedIn user ->
                    Just ( { model | showDeleteApiaryModal = Nothing }, jsDeleteApiary { apiaryId = apiaryId } )

                _ ->
                    Just ( model, Cmd.none )

        CopyApiaryNfcLink ->
            case model.viewState of
                ApiariesView ->
                    Just ( model, jsCopyText (model.baseUrl ++ "#apiary/" ++ "") )

                _ ->
                    Just ( model, Cmd.none )

        WriteApiaryNfcLink ->
            case model.viewState of
                ApiariesView ->
                    Just ( model, jsWriteNfc (model.baseUrl ++ "#apiary/" ++ "") )

                _ ->
                    Just ( model, Cmd.none )

        SetApiaryVarroaMethod apiaryId rawMethod ->
            let
                normalizedMethod =
                    if rawMethod == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"
            in
            case List.head (List.filter (\a -> a.id == apiaryId) model.apiaries) of
                Just apiary ->
                    if apiary.apiaryType == "trutowisko" then
                        Just ( model, Cmd.none )

                    else
                        Just ( { model
                            | apiaries =
                                List.map
                                    (\a ->
                                        if a.id == apiaryId then
                                            { a | varroaMonitoringMethod = normalizedMethod }

                                        else
                                            a
                                    )
                                    model.apiaries
                            , varroaFormError = Nothing
                            , varroaFormResultPreview = ""
                          }
                        , jsUpdateApiary { apiaryId = apiary.id, name = apiary.name, varroaMonitoringMethod = normalizedMethod }
                        )

                Nothing ->
                    Just ( model, Cmd.none )

        SetApiaryFilter filter ->
            Just ( { model | apiaryFilter = filter }, Cmd.none )

        _ ->
            Nothing