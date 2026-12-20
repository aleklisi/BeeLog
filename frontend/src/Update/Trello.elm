module Update.Trello exposing (updateTrello)

import ModelUpdate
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
                        (field == "boardId" && value /= model.config.trelloBoardId)
                            || (field == "boardUrl" && extractedBoardId /= "" && extractedBoardId /= model.config.trelloBoardId)

                    nextBoardId =
                        if field == "boardId" then
                            value

                        else if field == "boardUrl" && extractedBoardId /= "" then
                            extractedBoardId

                        else
                            model.config.trelloBoardId

                    updatedModel =
                        case field of
                            "apiKey" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate391 -> { sliceConfigUpdate391 | trelloApiKey = value }) (model))

                            "token" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate390 -> { sliceConfigUpdate390 | trelloToken = value }) (model))

                            "boardUrl" ->
                                if boardChanged then
                                    (ModelUpdate.updateConfig (\sliceConfigUpdate388 -> { sliceConfigUpdate388 | trelloBoardUrl = value, trelloBoardId = nextBoardId, trelloListId = "", trelloListStarterId = "", trelloListFinisherId = "", trelloListIncubatorId = "", trelloListCompletedId = "" }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate239 -> { sliceSettingsUpdate239 | trelloLists = [] }) (model))))

                                else
                                    (ModelUpdate.updateConfig (\sliceConfigUpdate385 -> { sliceConfigUpdate385 | trelloBoardUrl = value }) (model))

                            "boardId" ->
                                if boardChanged then
                                    (ModelUpdate.updateConfig (\sliceConfigUpdate381 -> { sliceConfigUpdate381 | trelloBoardId = value, trelloListId = "", trelloListStarterId = "", trelloListFinisherId = "", trelloListIncubatorId = "", trelloListCompletedId = "" }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate238 -> { sliceSettingsUpdate238 | trelloLists = [] }) (model))))

                                else
                                    (ModelUpdate.updateConfig (\sliceConfigUpdate376 -> { sliceConfigUpdate376 | trelloBoardId = value }) (model))

                            "listId" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate370 -> { sliceConfigUpdate370 | trelloListId = value }) (model))

                            "listStarterId" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate363 -> { sliceConfigUpdate363 | trelloListStarterId = value }) (model))

                            "listFinisherId" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate355 -> { sliceConfigUpdate355 | trelloListFinisherId = value }) (model))

                            "listIncubatorId" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate346 -> { sliceConfigUpdate346 | trelloListIncubatorId = value }) (model))

                            "listCompletedId" ->
                                (ModelUpdate.updateConfig (\sliceConfigUpdate336 -> { sliceConfigUpdate336 | trelloListCompletedId = value }) (model))

                            _ ->
                                model

                    saveCmd =
                        case model.shell.authState of
                            LoggedIn user ->
                                saveSettings user updatedModel

                            _ ->
                                Cmd.none

                    fetchListsCmd =
                        if boardChanged && nextBoardId /= "" && updatedModel.config.trelloApiKey /= "" && updatedModel.config.trelloToken /= "" then
                            jsFetchTrelloLists { apiKey = updatedModel.config.trelloApiKey, token = updatedModel.config.trelloToken, boardId = nextBoardId }

                        else
                            Cmd.none
                 in
                 ( (ModelUpdate.updateSettings (\sliceSettingsUpdate236 -> { sliceSettingsUpdate236 | trelloBusy = boardChanged && nextBoardId /= "" }) (updatedModel))
                 , Cmd.batch [ saveCmd, fetchListsCmd ]
                 )
                )

        FetchTrelloBoards ->
            Just
                (if String.trim model.config.trelloApiKey == "" || String.trim model.config.trelloToken == "" then
                    ( (ModelUpdate.updateShell (\sliceShellUpdate434 -> { sliceShellUpdate434 | errorMessage = Just
                                (if model.shell.language == EN then
                                    "Enter Trello API key and token first."

                                 else
                                    "Najpierw podaj klucz API i token Trello."
                                ) }) (model))
                    , Cmd.none
                    )

                 else
                    ( (ModelUpdate.updateShell (\sliceShellUpdate433 -> { sliceShellUpdate433 | errorMessage = Nothing }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate233 -> { sliceSettingsUpdate233 | trelloBusy = True }) (model))))
                    , jsFetchTrelloBoards { apiKey = String.trim model.config.trelloApiKey, token = String.trim model.config.trelloToken }
                    )
                )

        TrelloBoardsReceived result ->
            Just
                (case result of
                    Ok boards ->
                        let
                            fetchListsCmd =
                                if model.config.trelloBoardId /= "" && model.config.trelloApiKey /= "" && model.config.trelloToken /= "" then
                                    jsFetchTrelloLists { apiKey = model.config.trelloApiKey, token = model.config.trelloToken, boardId = model.config.trelloBoardId }

                                else
                                    Cmd.none
                        in
                        ( (ModelUpdate.updateSettings (\sliceSettingsUpdate229 -> { sliceSettingsUpdate229 | trelloBusy = False, trelloBoards = boards }) (model)), fetchListsCmd )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate431 -> { sliceShellUpdate431 | errorMessage = Just err }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate224 -> { sliceSettingsUpdate224 | trelloBusy = False }) (model)))), Cmd.none )
                )

        TrelloListsReceived result ->
            Just
                (case result of
                    Ok lists ->
                        let
                            autoListId =
                                if model.config.trelloListId == "" then
                                    List.head lists |> Maybe.map .id |> Maybe.withDefault ""

                                else
                                    model.config.trelloListId

                            updatedModel =
                                (ModelUpdate.updateConfig (\sliceConfigUpdate292 -> { sliceConfigUpdate292 | trelloListId = autoListId }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate218 -> { sliceSettingsUpdate218 | trelloBusy = False, trelloLists = lists }) (model))))

                            saveCmd =
                                if autoListId /= model.config.trelloListId then
                                    case model.shell.authState of
                                        LoggedIn user ->
                                            saveSettings user updatedModel

                                        _ ->
                                            Cmd.none

                                else
                                    Cmd.none
                        in
                        ( updatedModel, saveCmd )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate425 -> { sliceShellUpdate425 | errorMessage = Just err }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate211 -> { sliceSettingsUpdate211 | trelloBusy = False }) (model)))), Cmd.none )
                )

        ExportBatchToTrello batchId ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        if String.trim model.config.trelloApiKey == "" || String.trim model.config.trelloToken == "" || String.trim model.config.trelloBoardId == "" || String.trim model.config.trelloListId == "" then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate421 -> { sliceShellUpdate421 | errorMessage = Just
                                        (if model.shell.language == EN then
                                            "Configure Trello API key, token, board, and default list in Settings first."

                                         else
                                            "Najpierw skonfiguruj klucz API, token, tablicę i domyślną listę Trello w Ustawieniach."
                                        ) }) (model))
                            , Cmd.none
                            )

                        else
                            case List.filter (\b -> b.id == batchId) model.data.queenRearingData.rearingBatches |> List.head of
                                Just batch ->
                                    let
                                        trelloSettings =
                                            { apiKey = String.trim model.config.trelloApiKey
                                            , token = String.trim model.config.trelloToken
                                            , boardId = String.trim model.config.trelloBoardId
                                            , listId = String.trim model.config.trelloListId
                                            , listStarterId = String.trim model.config.trelloListStarterId
                                            , listFinisherId = String.trim model.config.trelloListFinisherId
                                            , listIncubatorId = String.trim model.config.trelloListIncubatorId
                                            , listCompletedId = String.trim model.config.trelloListCompletedId
                                            }

                                        payload =
                                            Trello.buildTrelloCardPayload
                                                (model.shell.language == EN)
                                                trelloSettings
                                                batch
                                                model.data.queenRearingData.breederQueens
                                                model.data.queenRearingData.starterColonies
                                                model.data.queenRearingData.finisherColonies
                                                model.data.queenRearingData.breedingFrames
                                                model.data.queenRearingData.rearingBatches
                                    in
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate416 -> { sliceShellUpdate416 | errorMessage = Nothing }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate51 -> { sliceQueenRearingUpdate51 | trelloExportingBatchId = Just batchId }) (model))))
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
                                model.data.queenRearingData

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
                        ( (ModelUpdate.updateData (\sliceDataUpdate102 -> { sliceDataUpdate102 | queenRearingData = { qrData | rearingBatches = updatedBatches } }) (ModelUpdate.updateShell (\sliceShellUpdate410 -> { sliceShellUpdate410 | successMessage = Just
                                    (if model.shell.language == EN then
                                        "Batch exported to Trello."

                                     else
                                        "Seria została wyeksportowana do Trello."
                                    ) }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate50 -> { sliceQueenRearingUpdate50 | trelloExportingBatchId = Nothing }) (model)))))
                        , trackFeatureUsedCmd "queen_rearing" "export_trello"
                        )

                    Err err ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate403 -> { sliceShellUpdate403 | errorMessage = Just err }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate48 -> { sliceQueenRearingUpdate48 | trelloExportingBatchId = Nothing }) (model)))), Cmd.none )
                 -- SUBSCRIPTIONS
                )

        _ ->
            Nothing
