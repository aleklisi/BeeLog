module Update.Data exposing (updateData)

import Types.Core exposing (Model, Msg(..), User, UserSettings, AuthState(..), ViewState(..))
import Ports exposing (..)
import Types.Decoders exposing (..)
import Analytics exposing (..)
import Dict exposing (Dict)


updateData : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateData msg model =
    case msg of
        AuthStateUpdated auth ->
            let
                ( newAuthState, initialCmd ) =
                    case auth.uid of
                        "" ->
                            ( LoggedOut, Cmd.none )

                        _ ->
                            ( LoggedIn { uid = auth.uid, email = auth.email }
                            , Cmd.batch
                                [ jsLoadUserSettings { uid = auth.uid, email = auth.email }
                                , jsLoadApiaries auth.uid
                                ]
                            )
            in
            Just ( { model | authState = newAuthState }, initialCmd )

        LoadApiariesData uid ->
            Just ( model, jsLoadApiaries uid )

        LoadApiariesDetails ->
            Just ( model, Cmd.none ) -- Already loaded with LoadApiariesData

        HivesHasMoreChanged hasMore ->
            Just ( { model | hivesHasMore = hasMore }, Cmd.none )

        UlikiHasMoreChanged hasMore ->
            Just ( { model | ulikiHasMore = hasMore }, Cmd.none )

        NotesHasMoreChanged hasMore ->
            Just ( { model | notesHasMore = hasMore }, Cmd.none )

        LoadMoreHives ->
            case model.viewState of
                HiveListView { apiaryId } ->
                    Just ( model, jsLoadMoreHives { apiaryId = apiaryId } )
                _ ->
                    Just ( model, Cmd.none )

        LoadMoreUliki ->
            case model.viewState of
                UlikListView { apiaryId } ->
                    Just ( model, jsLoadMoreUliki { apiaryId = apiaryId } )
                _ ->
                    Just ( model, Cmd.none )

        LoadMoreNotes ->
            case model.viewState of
                HiveDetailView { apiaryId, hiveId } ->
                    Just ( model, jsLoadMoreNotes { apiaryId = apiaryId, hiveId = hiveId } )
                _ ->
                    Just ( model, Cmd.none )

        UserSettingsReceived result ->
            case result of
                Ok settings ->
                    let
                        updatedModel = applyUserSettings settings model
                    in
                    Just ( updatedModel, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error }, Cmd.none )

        HashChanged hash ->
            Just ( { model | url = model.url }, Cmd.none )

        ApiariesDecoded result ->
            case result of
                Ok apiaries ->
                    Just ( { model | apiaries = apiaries, apiariesLoaded = True }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error, apiariesLoaded = True }, Cmd.none )

        HivesDecoded result ->
            case result of
                Ok hives ->
                    Just ( { model | hives = hives }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error }, Cmd.none )

        UlikiDecoded result ->
            case result of
                Ok uliki ->
                    Just ( { model | uliki = uliki }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error }, Cmd.none )

        NotesDecoded result ->
            case result of
                Ok envelope ->
                    let
                        notesByHive = Dict.insert envelope.hiveId envelope.notes model.notesByHive
                    in
                    Just ( { model | notes = envelope.notes, notesByHive = notesByHive }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error }, Cmd.none )

        CurrentDateReceived date ->
            Just ( { model | currentDate = date }, Cmd.none )

        CurrentEpochReceived epoch ->
            Just ( { model | currentEpoch = epoch }, Cmd.none )

        SuccessMessageReceived message ->
            Just ( { model | successMessage = Just message }, Cmd.none )

        HandleError error ->
            Just ( { model | errorMessage = Just error }, Cmd.none )

        ClearMessages ->
            Just ( { model | errorMessage = Nothing, successMessage = Nothing }, Cmd.none )

        NoOp ->
            Just ( model, Cmd.none )

        WebNfcSupportChanged supported ->
            Just ( { model | webNfcSupported = supported }, Cmd.none )

        NfcOperationChanged operation ->
            Just ( { model | nfcOperation = operation }, Cmd.none )

        QueenRearingDataReceived result ->
            case result of
                Ok qrData ->
                    Just ( { model | queenRearingData = qrData, queenRearingLoaded = True }, Cmd.none )

                Err error ->
                    Just ( { model | errorMessage = Just error, queenRearingLoaded = True }, Cmd.none )

        _ ->
            Nothing


applyUserSettings : UserSettings -> Model -> Model
applyUserSettings settings model =
    { model
        | frameTypes = settings.frameTypes
        , ulikTypes = settings.ulikTypes
        , breedLines = settings.breedLines
        , hatchingToMatingDays = settings.hatchingToMatingDays
        , maxUlikHistoryLimit = settings.maxUlikHistoryLimit
        , enableTrutowiska = settings.enableTrutowiska
        , enablePasieczyskaTowarowe = settings.enablePasieczyskaTowarowe
        , enableQueenRearing = settings.enableQueenRearing
        , defaultGraftCount = settings.defaultGraftCount
        , starterDurationDays = settings.starterDurationDays
        , isolationDay = settings.isolationDay
        , emergenceDay = settings.emergenceDay
        , trelloApiKey = settings.trelloApiKey
        , trelloToken = settings.trelloToken
        , trelloBoardUrl = settings.trelloBoardUrl
        , trelloBoardId = settings.trelloBoardId
        , trelloListId = settings.trelloListId
        , trelloListStarterId = settings.trelloListStarterId
        , trelloListFinisherId = settings.trelloListFinisherId
        , trelloListIncubatorId = settings.trelloListIncubatorId
        , trelloListCompletedId = settings.trelloListCompletedId
        , enableVarroaMonitoring = settings.enableVarroaMonitoring
        , enableBreedingEvaluation = settings.enableBreedingEvaluation
    }