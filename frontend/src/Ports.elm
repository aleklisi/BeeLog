port module Ports exposing (..)

import Json.Decode as Decode exposing (Value)
import Maybe exposing (Maybe)
import Types.Core
import Types.Hive exposing (Hive)
import Types.Ulik exposing (UlikWeselny)
import Types.QueenRearing as QR exposing (CombineRef)


-- PORTS (OUT)


port jsLogout : () -> Cmd msg


port jsDeleteAccount : String -> Cmd msg


port jsSaveConsent : { necessary : Bool, analytics : Bool } -> Cmd msg


port jsApplySwUpdate : () -> Cmd msg


port accountDeletionResult : (Value -> msg) -> Sub msg


port jsLoadApiaries : String -> Cmd msg


port jsLoadApiariesDetails : () -> Cmd msg


port jsSetActiveView : List String -> Cmd msg


port jsLoadMoreHives : { apiaryId : String } -> Cmd msg


port jsLoadMoreUliki : { apiaryId : String } -> Cmd msg


port jsLoadMoreNotes : { apiaryId : String, hiveId : String } -> Cmd msg


port jsCreateApiary : { name : String, apiaryType : String, uid : String } -> Cmd msg


port jsUpdateApiary : { apiaryId : String, name : String, varroaMonitoringMethod : String, pollenBottomTrapIntervalDays : Int, pollenTopTrapIntervalDays : Int, pollenTrappingEnabled : Bool } -> Cmd msg


port jsApplyApiaryPollenTrap : { apiaryId : String, trap : String, date : String } -> Cmd msg


port jsWriteNfc : String -> Cmd msg


port jsDeleteApiary : { apiaryId : String } -> Cmd msg


port jsLoadHives : { apiaryId : String, deepLinkId : String } -> Cmd msg


port jsCreateHive : { apiaryId : String, name : String, hiveType : String, frameType : String, broodFrameType : String, broodFrameCount : Int, maxBroodFrames : Int, hasSuper : Bool, superFrameType : String, superCount : Int, superFrameCount : Int, maxSuperFrames : Int, breedLine : String } -> Cmd msg


port jsUpdateHive : { apiaryId : String, hiveId : String, field : String, value : String } -> Cmd msg


port jsUpdateHiveFull : { apiaryId : String, hiveId : String, fields : Value } -> Cmd msg


port jsLoadUliki : { apiaryId : String, deepLinkId : String } -> Cmd msg


port jsCreateUlik : { apiaryId : String, name : String, hiveType : String, chambers : List (Value), chambersCount : Int } -> Cmd msg


port jsUpdateUlik : { apiaryId : String, ulikId : String, field : String, value : String } -> Cmd msg


port jsUpdateUlikFull : { apiaryId : String, ulikId : String, fields : Value } -> Cmd msg


port jsUpdateUlikName : { apiaryId : String, ulikId : String, newName : String } -> Cmd msg


port jsDeleteUlik : { apiaryId : String, ulikId : String } -> Cmd msg


port jsMoveUlik : { sourceApiaryId : String, targetApiaryId : String, ulikId : String } -> Cmd msg


port jsStartSpeechRecognition : () -> Cmd msg


port jsStopSpeechRecognition : () -> Cmd msg


port jsLoadNotes : { apiaryId : String, hiveId : String } -> Cmd msg


port jsSaveNote : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port jsSaveGroupNote : { attemptId : Int, apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String, pollenCollection : Bool, varroaTreatment : Bool } -> Cmd msg


port groupActionResult : (Value -> msg) -> Sub msg


port jsSaveBreedingEvaluation : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port breedingEvaluationSaved : ({ apiaryId : String, hiveId : String } -> msg) -> Sub msg


port jsLoadBreedingEvaluationNotes : { scope : String, apiaryId : String, hiveId : String, apiaryName : String, hiveName : String } -> Cmd msg


port breedingEvaluationNotesReceived : (Value -> msg) -> Sub msg


port jsFocusElement : String -> Cmd msg


port jsSaveVarroaMeasurement : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port jsLoadVarroaMeasurements : { apiaryId : String } -> Cmd msg


port varroaMeasurementSaved : ({ apiaryId : String, hiveId : String } -> msg) -> Sub msg


port jsSaveVarroaTreatment : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port varroaTreatmentSaved : ({ apiaryId : String, hiveId : String } -> msg) -> Sub msg


port jsMarkStripsRemoved : { apiaryId : String, hiveId : String, noteId : String, text : String, stripsRemovedDate : String } -> Cmd msg


port stripsRemovedSaved : ({ apiaryId : String, hiveId : String, noteId : String, text : String, stripsRemovedDate : String } -> msg) -> Sub msg


port jsSavePollenCollection : { apiaryId : String, hiveId : String, date : String, grams : Float, text : String, authorId : String, authorEmail : String, tags : List String } -> Cmd msg


port pollenCollectionSaved : ({ apiaryId : String, hiveId : String, date : String } -> msg) -> Sub msg


port jsLoadPollenCollections : { apiaryId : String } -> Cmd msg


port jsLoadHarvestCollections : { apiaryId : String } -> Cmd msg


port jsLoadVarroaTreatments : { apiaryId : String } -> Cmd msg


port jsUpdateNote : { apiaryId : String, hiveId : String, noteId : String, text : String, tags : List String } -> Cmd msg


port jsDeleteNote : { apiaryId : String, hiveId : String, noteId : String } -> Cmd msg


port jsCutWorkFrameSection : { apiaryId : String, hiveId : String, text : String, authorId : String, authorEmail : String, tags : List String, section : Int, cutDate : String } -> Cmd msg


port jsLoadHiveSpecialNotes : { apiaryId : String, hiveId : String, kind : String } -> Cmd msg


port hiveSpecialNotesReceived : (Value -> msg) -> Sub msg


port workFrameCutSaved : ({ apiaryId : String, hiveId : String, section : Int, cutDate : String } -> msg) -> Sub msg


port jsUpdateHiveName : { apiaryId : String, hiveId : String, newName : String } -> Cmd msg


port jsDeleteHive : { apiaryId : String, hiveId : String } -> Cmd msg


port jsCopyText : String -> Cmd msg


port jsCopyPublicProfileLink : String -> Cmd msg


port jsSaveApiaryOrders : Value -> Cmd msg


port jsSaveHiveOrders : { apiaryId : String, hives : List Hive } -> Cmd msg


port jsSaveUlikOrders : { apiaryId : String, uliki : List UlikWeselny } -> Cmd msg


port jsLoadUserSettings : { uid : String, email : String } -> Cmd msg


port jsLoadOwnerPublicProfile : String -> Cmd msg


port jsFetchWeather : { target : String, address : String, dateIso : String } -> Cmd msg


port jsLoadPublicProfile : String -> Cmd msg


port jsLoadPublicDirectory : () -> Cmd msg


port jsInitApiaryMap : () -> Cmd msg


port jsUpdateApiaryMap : List { slug : String, displayName : String, addressText : String, lat : Float, lng : Float } -> Cmd msg


port jsClearApiaryMap : () -> Cmd msg


port jsGeocodeApiaryAddresses : List { slug : String, displayName : String, addressText : String } -> Cmd msg


port jsSavePublicProfile : { uid : String, oldSlug : String, slug : String, displayName : String, descriptionMarkdown : String, photoDataUrl : String, addressText : String, phone : String, published : Bool } -> Cmd msg


port jsDeletePublicProfile : { uid : String, slug : String } -> Cmd msg


port jsRenderPublicMarkdown : String -> Cmd msg


port jsSaveUserSettings : { uid : String, email : String, frameTypes : List String, ulikTypes : Value, breedLines : List String, darkMode : Bool, language : String, hatchingToMatingDays : Int, maxUlikHistoryLimit : Int, enableTrutowiska : Bool, enablePasieczyskaTowarowe : Bool, enableQueenRearing : Bool, enableBreedingEvaluation : Bool, enableFeedingWintering : Bool, enableVarroaMonitoring : Bool, enablePollenTrapping : Bool, varroaThresholds : Value, defaultGraftCount : Int, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, trelloApiKey : String, trelloToken : String, trelloBoardUrl : String, trelloBoardId : String, trelloListId : String, trelloListStarterId : String, trelloListFinisherId : String, trelloListIncubatorId : String, trelloListCompletedId : String } -> Cmd msg


port jsFetchTrelloBoards : { apiKey : String, token : String } -> Cmd msg


port jsFetchTrelloLists : { apiKey : String, token : String, boardId : String } -> Cmd msg


port jsExportBatchToTrello : { uid : String, apiKey : String, token : String, boardId : String, existingCardId : Maybe String, payload : Value } -> Cmd msg


port jsLoadQueenRearing : String -> Cmd msg


port jsDownloadCsv : { fileName : String, content : String } -> Cmd msg


port jsCreateQueenResource : { uid : String, kind : String, fields : Value } -> Cmd msg


port jsUpdateQueenResource : { uid : String, kind : String, id : String, fields : Value } -> Cmd msg


port jsDeleteQueenResource : { uid : String, kind : String, id : String } -> Cmd msg


port jsCreatePlannedRearingBatch : { uid : String, year : String, fields : Value } -> Cmd msg


port jsStartRearingBatch : { uid : String, batchId : String, starterId : String, breederQueenId : String, breedingFrameId : String, graftCount : Int, graftedAt : String, timeZone : String, starterDurationDays : Int, isolationDay : Int, emergenceDay : Int, schedule : Value } -> Cmd msg


port jsAssignRearingBatchResources : { uid : String, batchId : String, starterId : String, finisherId : String, breedingFrameId : String, graftedAt : String, schedule : Value } -> Cmd msg


port hashChanged : (String -> msg) -> Sub msg


port publicProfileReceived : (Value -> msg) -> Sub msg


port ownerPublicProfileReceived : (Value -> msg) -> Sub msg


port publicDirectoryReceived : (Value -> msg) -> Sub msg


port weatherReceived : (Value -> msg) -> Sub msg


port apiaryMapLocationsReceived : (Value -> msg) -> Sub msg


port publicProfilePhotoReceived : (Value -> msg) -> Sub msg


port webNfcSupportReceived : (Bool -> msg) -> Sub msg


port nfcOperationReceived : (String -> msg) -> Sub msg


port jsTransitionRearingBatch : { uid : String, batchId : String, action : String, colonyId : String, count : Int, incubatorBar : String } -> Cmd msg


port jsDeleteRearingBatch : { uid : String, batchId : String } -> Cmd msg


port jsCombineBatches : { uid : String, sourceBatchId : String, targetBatchId : String, newGraftCount : Int, newAcceptedCount : Int, newCombinedFrom : List QR.CombineRef, newCombinedInto : QR.CombineRef } -> Cmd msg


port jsUpdateBatchNotes : { uid : String, batchId : String, notes : String } -> Cmd msg


port jsTrackAnalyticsEvent : { eventName : String, params : Value } -> Cmd msg


port jsSetAnalyticsUserProperties : { appLanguage : String, usesQueenRearing : String, usesMatingHives : String, usesCommercialHives : String } -> Cmd msg



-- PORTS (IN)


port authStateChanged : ({ uid : String, email : String } -> msg) -> Sub msg


port accessDenied : ({ email : String, adminEmail : String } -> msg) -> Sub msg


port accessConfigError : ({ email : String, adminEmail : String } -> msg) -> Sub msg


port apiariesReceived : (Value -> msg) -> Sub msg


port hivesReceived : (Value -> msg) -> Sub msg


port ulikiReceived : (Value -> msg) -> Sub msg


port notesReceived : (Value -> msg) -> Sub msg


port varroaMeasurementsReceived : (Value -> msg) -> Sub msg


port pollenCollectionsReceived : (Value -> msg) -> Sub msg


port harvestCollectionsReceived : (Value -> msg) -> Sub msg


port varroaTreatmentsReceived : (Value -> msg) -> Sub msg


port hivesHasMore : (Bool -> msg) -> Sub msg


port ulikiHasMore : (Bool -> msg) -> Sub msg


port notesHasMore : (Bool -> msg) -> Sub msg


port speechRecognized : (String -> msg) -> Sub msg


port speechRecognitionEnded : (() -> msg) -> Sub msg


port operationError : (String -> msg) -> Sub msg


port successMessageReceived : (String -> msg) -> Sub msg


port todayReceived : (String -> msg) -> Sub msg


port currentEpochReceived : (Int -> msg) -> Sub msg


port onlineStatusChanged : (Bool -> msg) -> Sub msg


port pendingWritesChanged : (Bool -> msg) -> Sub msg


port swUpdateAvailable : (() -> msg) -> Sub msg


port userSettingsReceived : (Value -> msg) -> Sub msg


port queenRearingReceived : (Value -> msg) -> Sub msg


port korpusDropReceived : (Value -> msg) -> Sub msg


port orderDropReceived : (Value -> msg) -> Sub msg


port trelloBoardsReceived : (Value -> msg) -> Sub msg


port trelloListsReceived : (Value -> msg) -> Sub msg


port trelloExportCompleted : (Value -> msg) -> Sub msg
