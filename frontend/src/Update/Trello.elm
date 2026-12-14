module Update.Trello exposing (updateTrello)

import Analytics exposing (..)
import ModelSync exposing (..)
import Ports exposing (..)
import QueenRearing.Trello as Trello
import Types.Core exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Types.QueenRearing as QR


updateTrello : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateTrello msg model =
    case msg of
        UpdateTrelloSetting field value ->
            Just
                (let
                    extractedBoardId =
                        if field == "boardUrl" then
                            Trello.extractTrelloBoardIdFromUrl value

                        else
                            ""

                    boardChanged =
                        (field == "boardId" && value /= model.trelloBoardId)
                            || (field == "boardUrl" && extractedBoardId /= "" && extractedBoardId /= model.trelloBoardId)

                    nextBoardId =
                        if field == "boardId" then
                            value

                        else if field == "boardUrl" && extractedBoardId /= "" then
                            extractedBoardId

                        else
                            model.trelloBoardId

                    updatedModel =
                        case field of
                            "apiKey" ->
                                { model | trelloApiKey = value }

                            "token" ->
                                { model | trelloToken = value }

                            "boardUrl" ->
                                if boardChanged then
                                    { model
                                        | trelloBoardUrl = value
                                        , trelloBoardId = nextBoardId
                                        , trelloListId = ""
                                        , trelloListStarterId = ""
                                        , trelloListFinisherId = ""
                                        , trelloListIncubatorId = ""
                                        , trelloListCompletedId = ""
                                        , trelloLists = []
                                    }

                                else
                                    { model | trelloBoardUrl = value }

                            "boardId" ->
                                if boardChanged then
                                    { model
                                        | trelloBoardId = value
                                        , trelloListId = ""
                                        , trelloListStarterId = ""
                                        , trelloListFinisherId = ""
                                        , trelloListIncubatorId = ""
                                        , trelloListCompletedId = ""
                                        , trelloLists = []
                                    }

                                else
                                    { model | trelloBoardId = value }

                            "listId" ->
                                { model | trelloListId = value }

                            "listStarterId" ->
                                { model | trelloListStarterId = value }

                            "listFinisherId" ->
                                { model | trelloListFinisherId = value }

                            "listIncubatorId" ->
                                { model | trelloListIncubatorId = value }

                            "listCompletedId" ->
                                { model | trelloListCompletedId = value }

                            _ ->
                                model

                    saveCmd =
                        case model.authState of
                            LoggedIn user ->
                                saveSettings user updatedModel

                            _ ->
                                Cmd.none

                    fetchListsCmd =
                        if boardChanged && nextBoardId /= "" && updatedModel.trelloApiKey /= "" && updatedModel.trelloToken /= "" then
                            jsFetchTrelloLists { apiKey = updatedModel.trelloApiKey, token = updatedModel.trelloToken, boardId = nextBoardId }

                        else
                            Cmd.none
                 in
                 ( { updatedModel | trelloBusy = boardChanged && nextBoardId /= "" }
                 , Cmd.batch [ saveCmd, fetchListsCmd ]
                 )
                )

        FetchTrelloBoards ->
            Just
                (if String.trim model.trelloApiKey == "" || String.trim model.trelloToken == "" then
                    ( { model
                        | errorMessage =
                            Just
                                (if model.language == EN then
                                    "Enter Trello API key and token first."

                                 else
                                    "Najpierw podaj klucz API i token Trello."
                                )
                      }
                    , Cmd.none
                    )

                 else
                    ( { model | trelloBusy = True, errorMessage = Nothing }
                    , jsFetchTrelloBoards { apiKey = String.trim model.trelloApiKey, token = String.trim model.trelloToken }
                    )
                )

        TrelloBoardsReceived result ->
            Just
                (case result of
                    Ok boards ->
                        let
                            fetchListsCmd =
                                if model.trelloBoardId /= "" && model.trelloApiKey /= "" && model.trelloToken /= "" then
                                    jsFetchTrelloLists { apiKey = model.trelloApiKey, token = model.trelloToken, boardId = model.trelloBoardId }

                                else
                                    Cmd.none
                        in
                        ( { model | trelloBusy = False, trelloBoards = boards }, fetchListsCmd )

                    Err err ->
                        ( { model | trelloBusy = False, errorMessage = Just err }, Cmd.none )
                )

        TrelloListsReceived result ->
            Just
                (case result of
                    Ok lists ->
                        let
                            autoListId =
                                if model.trelloListId == "" then
                                    List.head lists |> Maybe.map .id |> Maybe.withDefault ""

                                else
                                    model.trelloListId

                            updatedModel =
                                { model | trelloBusy = False, trelloLists = lists, trelloListId = autoListId }

                            saveCmd =
                                if autoListId /= model.trelloListId then
                                    case model.authState of
                                        LoggedIn user ->
                                            saveSettings user updatedModel

                                        _ ->
                                            Cmd.none

                                else
                                    Cmd.none
                        in
                        ( updatedModel, saveCmd )

                    Err err ->
                        ( { model | trelloBusy = False, errorMessage = Just err }, Cmd.none )
                )

        ExportBatchToTrello batchId ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        if String.trim model.trelloApiKey == "" || String.trim model.trelloToken == "" || String.trim model.trelloBoardId == "" || String.trim model.trelloListId == "" then
                            ( { model
                                | errorMessage =
                                    Just
                                        (if model.language == EN then
                                            "Configure Trello API key, token, board, and default list in Settings first."

                                         else
                                            "Najpierw skonfiguruj klucz API, token, tablicę i domyślną listę Trello w Ustawieniach."
                                        )
                              }
                            , Cmd.none
                            )

                        else
                            case List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head of
                                Just batch ->
                                    let
                                        trelloSettings =
                                            { apiKey = String.trim model.trelloApiKey
                                            , token = String.trim model.trelloToken
                                            , boardId = String.trim model.trelloBoardId
                                            , listId = String.trim model.trelloListId
                                            , listStarterId = String.trim model.trelloListStarterId
                                            , listFinisherId = String.trim model.trelloListFinisherId
                                            , listIncubatorId = String.trim model.trelloListIncubatorId
                                            , listCompletedId = String.trim model.trelloListCompletedId
                                            }

                                        payload =
                                            Trello.buildTrelloCardPayload
                                                (model.language == EN)
                                                trelloSettings
                                                batch
                                                model.queenRearingData.breederQueens
                                                model.queenRearingData.starterColonies
                                                model.queenRearingData.finisherColonies
                                                model.queenRearingData.breedingFrames
                                                model.queenRearingData.rearingBatches
                                    in
                                    ( { model | trelloExportingBatchId = Just batchId, errorMessage = Nothing }
                                    , jsExportBatchToTrello
                                        { uid = user.uid
                                        , apiKey = trelloSettings.apiKey
                                        , token = trelloSettings.token
                                        , boardId = trelloSettings.boardId
                                        , existingCardId = batch.trelloCardId
                                        , payload = QR.trelloCardPayloadEncoder payload
                                        }
                                    )

                                Nothing ->
                                    ( model, Cmd.none )

                    _ ->
                        ( model, Cmd.none )
                )

        TrelloExportResult result ->
            Just
                (case result of
                    Ok res ->
                        let
                            qrData =
                                model.queenRearingData

                            updatedBatches =
                                List.map
                                    (\b ->
                                        if b.id == res.batchId then
                                            { b
                                                | trelloCardId = Just res.cardId
                                                , trelloCardUrl = Just res.cardUrl
                                                , trelloListId = Just res.listId
                                            }

                                        else
                                            b
                                    )
                                    qrData.rearingBatches
                        in
                        ( { model
                            | trelloExportingBatchId = Nothing
                            , queenRearingData = { qrData | rearingBatches = updatedBatches }
                            , successMessage =
                                Just
                                    (if model.language == EN then
                                        "Batch exported to Trello."

                                     else
                                        "Seria została wyeksportowana do Trello."
                                    )
                          }
                        , trackFeatureUsedCmd "queen_rearing" "export_trello"
                        )

                    Err err ->
                        ( { model | trelloExportingBatchId = Nothing, errorMessage = Just err }, Cmd.none )
                 -- SUBSCRIPTIONS
                )

        _ ->
            Nothing
