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
            Just ( { model | showEditApiaryModal = Just apiary, editApiaryNameInput = apiary.name }, Cmd.none )

        CloseEditApiaryModal ->
            Just ( { model | showEditApiaryModal = Nothing, editApiaryNameInput = "" }, Cmd.none )

        UpdateEditApiaryNameInput name ->
            Just ( { model | editApiaryNameInput = name }, Cmd.none )

        SubmitUpdateApiary ->
            case model.showEditApiaryModal of
                Just apiary ->
                    if String.trim model.editApiaryNameInput /= "" then
                        case model.authState of
                            LoggedIn user ->
                                Just ( { model | showEditApiaryModal = Nothing, editApiaryNameInput = "" }, jsUpdateApiary { apiaryId = apiary.id, name = String.trim model.editApiaryNameInput, varroaMonitoringMethod = "" } )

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

        SetApiaryFilter filter ->
            Just ( { model | apiaryFilter = filter }, Cmd.none )

        _ ->
            Nothing