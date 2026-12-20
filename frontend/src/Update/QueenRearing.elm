module Update.QueenRearing exposing (updateQueenRearing)

import ModelUpdate
import Analytics exposing (..)
import Dict
import Json.Encode as Encode
import ModelSync exposing (..)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation)
import Ports exposing (..)
import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import QueenRearing.Forms exposing (clearQueenResourceForm, queenFormValue, queenResourceFields)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)


updateQueenRearing : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateQueenRearing msg model =
    case msg of
        QueenRearingDataReceived result ->
            Just
                (case result of
                    Ok data ->
                        let
                            nextCombinePopup =
                                case model.queenRearing.combinePopup of
                                    Just popup ->
                                        let
                                            sourceCompleted =
                                                List.any (\b -> b.id == popup.sourceBatchId && b.status == Schedule.Completed) data.rearingBatches
                                        in
                                        if sourceCompleted then
                                            Nothing

                                        else
                                            Just popup

                                    Nothing ->
                                        Nothing

                            updatedModel =
                                refreshTodo (ModelUpdate.updateData (\sliceDataUpdate92 -> { sliceDataUpdate92 | queenRearingData = data, queenRearingLoaded = True }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate45 -> { sliceQueenRearingUpdate45 | combinePopup = nextCombinePopup }) (model))))
                        in
                        case model.shell.pendingDeepLink of
                            Just (PendingBreedingFrame frameKey) ->
                                let
                                    target =
                                        case Batches.resolveBreedingFrameNfcTarget frameKey data.breedingFrames data.rearingBatches of
                                            Batches.TargetBatch batchId ->
                                                QueenRearingBatchView batchId

                                            Batches.TargetSeriesList ->
                                                QueenRearingView
                                in
                                applyNavigation RecordView
                                    target
                                    (ModelUpdate.updateShell (\sliceShellUpdate391 -> { sliceShellUpdate391 | pendingDeepLink = Nothing }) ((ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate44 -> { sliceQueenRearingUpdate44 | queenRearingSubView = QRSubViewList }) (updatedModel))))

                            _ ->
                                ( updatedModel, Cmd.none )

                    Err error ->
                        ( (ModelUpdate.updateData (\sliceDataUpdate90 -> { sliceDataUpdate90 | queenRearingLoaded = True }) (ModelUpdate.updateShell (\sliceShellUpdate390 -> { sliceShellUpdate390 | errorMessage = Just ("Queen-rearing data could not be read: " ++ error) }) (model))), Cmd.none )
                )

        SetQueenRearingResourcesTab tab ->
            Just ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate42 -> { sliceQueenRearingUpdate42 | queenRearingResourcesTab = tab }) (model)), Cmd.none )

        QueenRearingInput key value ->
            Just
                (let
                    baseForm =
                        Dict.insert key value model.queenRearing.queenRearingForm

                    nextForm =
                        if key == "breedingFrameId" then
                            case List.filter (\f -> f.id == value) model.data.queenRearingData.breedingFrames |> List.head of
                                Just frame ->
                                    Dict.insert "graftCount" (String.fromInt frame.larvaeCount) baseForm

                                Nothing ->
                                    baseForm

                        else
                            baseForm
                 in
                 ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate39 -> { sliceQueenRearingUpdate39 | queenRearingForm = nextForm }) (model)), Cmd.none )
                )

        SaveQueenResource kind ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        let
                            editingId =
                                Maybe.map .id model.queenRearing.editingQueenResource

                            isEditing =
                                model.queenRearing.editingQueenResource /= Nothing

                            tr en pl =
                                if model.shell.language == EN then
                                    en

                                else
                                    pl

                            validationError =
                                if kind == "breedingFrames" then
                                    let
                                        frameNumber =
                                            String.trim (queenFormValue "breedingFrames.number" model)

                                        larvaeCount =
                                            String.toInt (queenFormValue "breedingFrames.larvaeCount" model) |> Maybe.withDefault 0

                                        nfcTagId =
                                            String.trim (queenFormValue "breedingFrames.nfcTagId" model)
                                    in
                                    if frameNumber == "" then
                                        Just (tr "Enter a breeding frame number." "Podaj numer ramki hodowlanej.")

                                    else if not (Batches.isBreedingFrameNumberUnique frameNumber editingId model.data.queenRearingData.breedingFrames) then
                                        Just (tr "A breeding frame with this number already exists." "Ramka hodowlana o tym numerze już istnieje.")

                                    else if larvaeCount <= 0 then
                                        Just (tr "Enter a positive larvae count." "Podaj dodatnią liczbę larw do przełożenia.")

                                    else if isEditing && nfcTagId == "" then
                                        Just (tr "Enter an NFC tag code." "Podaj kod NFC ramki.")

                                    else if nfcTagId /= "" && not (Batches.isBreedingFrameNfcTagUnique nfcTagId editingId model.data.queenRearingData.breedingFrames) then
                                        Just (tr "This NFC tag code is already assigned to another breeding frame." "Ten kod NFC jest już przypisany do innej ramki hodowlanej.")

                                    else
                                        Nothing

                                else
                                    Nothing
                        in
                        case validationError of
                            Just errMsg ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate388 -> { sliceShellUpdate388 | errorMessage = Just errMsg }) (model)), Cmd.none )

                            Nothing ->
                                let
                                    fields =
                                        queenResourceFields kind isEditing model

                                    command =
                                        case model.queenRearing.editingQueenResource of
                                            Just editing ->
                                                jsUpdateQueenResource { uid = user.uid, kind = editing.kind, id = editing.id, fields = fields }

                                            Nothing ->
                                                jsCreateQueenResource { uid = user.uid, kind = kind, fields = fields }
                                in
                                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate35 -> { sliceQueenRearingUpdate35 | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm kind model.queenRearing.queenRearingForm }) (model))
                                , Cmd.batch [ command, trackFeatureUsedCmd "queen_rearing" "manage_resources" ]
                                )

                    _ ->
                        ( model, Cmd.none )
                )

        EditQueenResource kind id ->
            Just
                (let
                    pairs =
                        if kind == "breederQueens" then
                            model.data.queenRearingData.breederQueens
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "breedLine", String.join " " (List.filter (\part -> part /= "") [ item.breed, item.line ]) ), ( "markingColor", item.markingColor ), ( "markingCode", item.markingCode ), ( "hiveNumber", String.fromInt item.hiveNumber ) ])
                                |> Maybe.withDefault []

                        else if kind == "breedingFrames" then
                            model.data.queenRearingData.breedingFrames
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "number", item.number ), ( "larvaeCount", String.fromInt item.larvaeCount ), ( "nfcTagId", item.nfcTagId ) ])
                                |> Maybe.withDefault []

                        else
                            let
                                colonies =
                                    if kind == "starterColonies" then
                                        model.data.queenRearingData.starterColonies

                                    else
                                        model.data.queenRearingData.finisherColonies
                            in
                            colonies
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "hiveNumber", String.fromInt item.hiveNumber ), ( "name", item.name ) ])
                                |> Maybe.withDefault []
                 in
                 ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate30 -> { sliceQueenRearingUpdate30 | editingQueenResource = Just { kind = kind, id = id }, queenRearingForm = List.foldl (\( key, value ) form -> Dict.insert (kind ++ "." ++ key) value form) model.queenRearing.queenRearingForm pairs }) (model)), Cmd.none )
                )

        CancelQueenResourceEdit ->
            Just
                ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate24 -> { sliceQueenRearingUpdate24 | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm (Maybe.withDefault "" (Maybe.map .kind model.queenRearing.editingQueenResource)) model.queenRearing.queenRearingForm }) (model)), Cmd.none )

        DeleteQueenResource kind id ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        if kind == "breedingFrames" && Batches.isBreedingFrameInActiveBatch id model.data.queenRearingData.rearingBatches then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate385 -> { sliceShellUpdate385 | errorMessage = Just
                                        (if model.shell.language == EN then
                                            "A breeding frame assigned to an active batch cannot be deleted."

                                         else
                                            "Nie można usunąć ramki hodowlanej przypisanej do aktywnej serii."
                                        ) }) (model))
                            , Cmd.none
                            )

                        else
                            let
                                ( navigatedModel, navCmd ) =
                                    case model.shell.viewState of
                                        QueenResourceDetailView info ->
                                            if info.kind == kind && info.id == id then
                                                applyNavigation ReplaceCurrent QueenRearingResourcesView model

                                            else
                                                ( model, Cmd.none )

                                        _ ->
                                            ( model, Cmd.none )
                            in
                            ( navigatedModel
                            , Cmd.batch
                                [ navCmd
                                , jsDeleteQueenResource { uid = user.uid, kind = kind, id = id }
                                , trackFeatureUsedCmd "queen_rearing" "manage_resources"
                                ]
                            )

                    _ ->
                        ( model, Cmd.none )
                )

        CreatePlannedRearingBatch ->
            Just
                (case ( model.shell.authState, String.toInt (String.left 4 model.shell.currentDate) ) of
                    ( LoggedIn user, Just year ) ->
                        ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate17 -> { sliceQueenRearingUpdate17 | queenRearingForm = Dict.insert "graftCount" (String.fromInt model.config.defaultGraftCount) model.queenRearing.queenRearingForm }) (model))
                        , Cmd.batch
                            [ jsCreatePlannedRearingBatch { uid = user.uid, year = String.fromInt year, fields = Encode.object [ ( "createdAt", Encode.string model.shell.currentDate ) ] }
                            , trackFeatureUsedCmd "queen_rearing" "create_batch"
                            ]
                        )

                    _ ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate381 -> { sliceShellUpdate381 | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }) (model)), Cmd.none )
                )

        StartRearingBatch batchId ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        case ( String.toInt (queenFormValue "graftCount" model), Schedule.calculateSchedule { graftCount = model.config.defaultGraftCount, starterDurationDays = model.config.starterDurationDays, isolationDay = model.config.isolationDay, emergenceDay = model.config.emergenceDay } (queenFormValue "graftedAt" model) ) of
                            ( Just graftCount, Just schedule ) ->
                                let
                                    maybeBatch =
                                        List.filter (\b -> b.id == batchId) model.data.queenRearingData.rearingBatches
                                            |> List.head

                                    formStarterId =
                                        queenFormValue "starterId" model

                                    starterId =
                                        if formStarterId /= "" then
                                            formStarterId

                                        else
                                            maybeBatch |> Maybe.andThen .starterColonyId |> Maybe.withDefault ""

                                    formBreedingFrameId =
                                        queenFormValue "breedingFrameId" model

                                    breedingFrameId =
                                        if formBreedingFrameId /= "" then
                                            formBreedingFrameId

                                        else
                                            maybeBatch |> Maybe.andThen .breedingFrameId |> Maybe.withDefault ""

                                    isBreedingFrameValid =
                                        breedingFrameId
                                            /= ""
                                            && List.any (\f -> f.id == breedingFrameId) model.data.queenRearingData.breedingFrames

                                    graftDate =
                                        String.left 10 (String.trim (queenFormValue "graftedAt" model))

                                    candidatePeriod =
                                        { startDate = graftDate
                                        , endDate = schedule.starterTransferAt
                                        }

                                    isStarterAvailable =
                                        Occupancy.isColonyAvailableForPeriod starterId True (Just batchId) candidatePeriod model.data.queenRearingData.rearingBatches
                                            && (model.data.queenRearingData.starterColonies
                                                    |> List.filter (\c -> c.id == starterId)
                                                    |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                               )
                                in
                                if graftCount <= 0 || queenFormValue "breederQueenId" model == "" || starterId == "" then
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate376 -> { sliceShellUpdate376 | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }) (model)), Cmd.none )

                                else if not isBreedingFrameValid then
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate370 -> { sliceShellUpdate370 | errorMessage = Just
                                                (if model.shell.language == EN then
                                                    "Choose a breeding frame with an NFC tag."

                                                 else
                                                    "Wybierz ramkę hodowlaną z tagiem NFC."
                                                ) }) (model))
                                    , Cmd.none
                                    )

                                else if not isStarterAvailable then
                                    ( (ModelUpdate.updateShell (\sliceShellUpdate363 -> { sliceShellUpdate363 | errorMessage = Just "The selected starter is already reserved." }) (model)), Cmd.none )

                                else
                                    ( model
                                    , Cmd.batch
                                        [ jsStartRearingBatch
                                            { uid = user.uid
                                            , batchId = batchId
                                            , starterId = starterId
                                            , breederQueenId = queenFormValue "breederQueenId" model
                                            , breedingFrameId = breedingFrameId
                                            , graftCount = graftCount
                                            , graftedAt = queenFormValue "graftedAt" model
                                            , timeZone = queenFormValue "timeZone" model
                                            , starterDurationDays = model.config.starterDurationDays
                                            , isolationDay = model.config.isolationDay
                                            , emergenceDay = model.config.emergenceDay
                                            , schedule =
                                                Encode.object
                                                    [ ( "starterTransferAt", Encode.string schedule.starterTransferAt )
                                                    , ( "isolationAt", Encode.string schedule.isolationAt )
                                                    , ( "emergenceAt", Encode.string schedule.emergenceAt )
                                                    ]
                                            }
                                        , trackFeatureUsedCmd "queen_rearing" "start_batch"
                                        ]
                                    )

                            _ ->
                                ( (ModelUpdate.updateShell (\sliceShellUpdate355 -> { sliceShellUpdate355 | errorMessage = Just "The queen-rearing schedule defaults are invalid." }) (model)), Cmd.none )

                    _ ->
                        ( model, Cmd.none )
                )

        AssignRearingBatchResources batchId ->
            Just
                (case ( model.shell.authState, List.filter (\b -> b.id == batchId) model.data.queenRearingData.rearingBatches |> List.head ) of
                    ( LoggedIn user, Just batch ) ->
                        let
                            starterId =
                                Dict.get ("assignStarterId." ++ batchId) model.queenRearing.queenRearingForm
                                    |> Maybe.withDefault (Maybe.withDefault "" batch.starterColonyId)

                            finisherId =
                                Dict.get ("assignFinisherId." ++ batchId) model.queenRearing.queenRearingForm
                                    |> Maybe.withDefault (Maybe.withDefault "" batch.finisherColonyId)

                            breedingFrameId =
                                Dict.get ("assignBreedingFrameId." ++ batchId) model.queenRearing.queenRearingForm
                                    |> Maybe.withDefault (Maybe.withDefault "" batch.breedingFrameId)

                            rawGraftedAt =
                                if batch.status == Schedule.Planned then
                                    let
                                        assignGraft =
                                            queenFormValue ("assignGraftedAt." ++ batchId) model

                                        formGraft =
                                            queenFormValue "graftedAt" model
                                    in
                                    if Dates.isValidDateStr (String.left 10 (String.trim assignGraft)) then
                                        String.left 10 (String.trim assignGraft)

                                    else if Dates.isValidDateStr (String.left 10 (String.trim formGraft)) then
                                        String.left 10 (String.trim formGraft)

                                    else
                                        batch.graftedAt

                                else
                                    batch.graftedAt

                            graftDate =
                                String.left 10 (String.trim rawGraftedAt)

                            hasValidGraftDate =
                                Dates.isValidDateStr graftDate

                            transferDate =
                                if hasValidGraftDate then
                                    Schedule.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                                else
                                    ""

                            isolationDate =
                                if hasValidGraftDate then
                                    Schedule.resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

                                else
                                    ""

                            starterPeriod =
                                { startDate = graftDate, endDate = transferDate }

                            finisherPeriod =
                                { startDate = transferDate, endDate = isolationDate }

                            starterConflict =
                                if starterId /= "" && hasValidGraftDate then
                                    not (Occupancy.isColonyAvailableForPeriod starterId True (Just batchId) starterPeriod model.data.queenRearingData.rearingBatches)
                                        || (batch.status
                                                == Schedule.InStarter
                                                && not
                                                    (model.data.queenRearingData.starterColonies
                                                        |> List.filter (\c -> c.id == starterId)
                                                        |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                                    )
                                           )

                                else
                                    False

                            finisherConflict =
                                if finisherId /= "" && hasValidGraftDate then
                                    not (Occupancy.isColonyAvailableForPeriod finisherId False (Just batchId) finisherPeriod model.data.queenRearingData.rearingBatches)
                                        || (batch.status
                                                == Schedule.InFinisher
                                                && not
                                                    (model.data.queenRearingData.finisherColonies
                                                        |> List.filter (\c -> c.id == finisherId)
                                                        |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                                    )
                                           )

                                else
                                    False

                            scheduleValue =
                                if batch.status == Schedule.Planned && hasValidGraftDate then
                                    case Schedule.calculateSchedule { graftCount = batch.graftCount, starterDurationDays = batch.starterDurationDays, isolationDay = batch.isolationDay, emergenceDay = batch.emergenceDay } graftDate of
                                        Just s ->
                                            Encode.object
                                                [ ( "starterTransferAt", Encode.string s.starterTransferAt )
                                                , ( "isolationAt", Encode.string s.isolationAt )
                                                , ( "emergenceAt", Encode.string s.emergenceAt )
                                                ]

                                        Nothing ->
                                            Encode.null

                                else
                                    Encode.null
                        in
                        if starterConflict then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate346 -> { sliceShellUpdate346 | errorMessage = Just "The selected starter is already reserved." }) (model)), Cmd.none )

                        else if finisherConflict then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate336 -> { sliceShellUpdate336 | errorMessage = Just "The selected finisher is already reserved." }) (model)), Cmd.none )

                        else if breedingFrameId == "" || not (List.any (\f -> f.id == breedingFrameId) model.data.queenRearingData.breedingFrames) then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate325 -> { sliceShellUpdate325 | errorMessage = Just
                                        (if model.shell.language == EN then
                                            "Choose a breeding frame with an NFC tag."

                                         else
                                            "Wybierz ramkę hodowlaną z tagiem NFC."
                                        ) }) (model))
                            , Cmd.none
                            )

                        else
                            ( model
                            , Cmd.batch
                                [ jsAssignRearingBatchResources
                                    { uid = user.uid
                                    , batchId = batchId
                                    , starterId = starterId
                                    , finisherId = finisherId
                                    , breedingFrameId = breedingFrameId
                                    , graftedAt = rawGraftedAt
                                    , schedule = scheduleValue
                                    }
                                , trackFeatureUsedCmd "queen_rearing" "assign_batch_resources"
                                ]
                            )

                    _ ->
                        ( model, Cmd.none )
                )

        TransitionRearingBatch batchId action ->
            Just
                (case ( model.shell.authState, String.toInt (queenFormValue "count" model) ) of
                    ( LoggedIn user, Just count ) ->
                        let
                            maybeBatch =
                                List.filter (\b -> b.id == batchId) model.data.queenRearingData.rearingBatches
                                    |> List.head

                            finisherId =
                                if action == "toFinisher" then
                                    let
                                        formFinisherId =
                                            queenFormValue "finisherId" model
                                    in
                                    if formFinisherId /= "" then
                                        formFinisherId

                                    else
                                        maybeBatch |> Maybe.andThen .finisherColonyId |> Maybe.withDefault ""

                                else
                                    ""

                            isFinisherAvailable =
                                case ( action, maybeBatch ) of
                                    ( "toFinisher", Just batch ) ->
                                        let
                                            graftDate =
                                                String.left 10 (String.trim batch.graftedAt)

                                            transferDate =
                                                Schedule.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays graftDate

                                            isolationDate =
                                                Schedule.resolveMilestoneDate batch.isolationAt batch.isolationDay graftDate

                                            candidatePeriod =
                                                { startDate = transferDate
                                                , endDate = isolationDate
                                                }
                                        in
                                        Occupancy.isColonyAvailableForPeriod finisherId False (Just batchId) candidatePeriod model.data.queenRearingData.rearingBatches
                                            && (model.data.queenRearingData.finisherColonies
                                                    |> List.filter (\c -> c.id == finisherId)
                                                    |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                               )

                                    _ ->
                                        True

                            isCountValid =
                                case maybeBatch of
                                    Just b ->
                                        count >= 1 && count <= b.graftCount

                                    Nothing ->
                                        True

                            isEmergedCountValid =
                                case maybeBatch of
                                    Just b ->
                                        let
                                            acceptedCount =
                                                Maybe.withDefault 0 b.acceptedCount
                                        in
                                        count >= 0 && count <= acceptedCount

                                    Nothing ->
                                        True
                        in
                        if action == "toFinisher" && not isCountValid then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate313 -> { sliceShellUpdate313 | errorMessage = Just "Accepted cell count must be between 1 and the graft count." }) (model)), Cmd.none )

                        else if (action == "completeDirect" || action == "completeIncubator") && not isEmergedCountValid then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate300 -> { sliceShellUpdate300 | errorMessage = Just "Emergence count is outside the accepted count." }) (model)), Cmd.none )

                        else if action == "toFinisher" && (finisherId == "" || not isFinisherAvailable) then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate286 -> { sliceShellUpdate286 | errorMessage = Just "The selected finisher is already reserved." }) (model)), Cmd.none )

                        else
                            ( model
                            , Cmd.batch
                                [ jsTransitionRearingBatch
                                    { uid = user.uid
                                    , batchId = batchId
                                    , action = action
                                    , colonyId = finisherId
                                    , count = count
                                    , incubatorBar = queenFormValue "incubatorBar" model
                                    }
                                , trackFeatureUsedCmd "queen_rearing" "update_batch_stage"
                                ]
                            )

                    _ ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate271 -> { sliceShellUpdate271 | errorMessage = Just "Enter a whole-number count for this transition." }) (model)), Cmd.none )
                )

        DeleteRearingBatch batchId ->
            Just
                (case model.shell.authState of
                    LoggedIn user ->
                        let
                            ( navigatedModel, navCmd ) =
                                if model.shell.viewState == QueenRearingBatchView batchId then
                                    applyNavigation ReplaceCurrent QueenRearingView model

                                else
                                    ( model, Cmd.none )
                        in
                        ( navigatedModel
                        , Cmd.batch
                            [ navCmd
                            , jsDeleteRearingBatch { uid = user.uid, batchId = batchId }
                            ]
                        )

                    _ ->
                        ( model, Cmd.none )
                )

        SaveBatchNotes batchId ->
            Just
                (case ( model.shell.authState, List.filter (\b -> b.id == batchId) model.data.queenRearingData.rearingBatches |> List.head ) of
                    ( LoggedIn user, Just batch ) ->
                        let
                            notesValue =
                                Dict.get ("notes." ++ batchId) model.queenRearing.queenRearingForm
                                    |> Maybe.withDefault batch.notes
                        in
                        if String.length notesValue > 5000 then
                            ( (ModelUpdate.updateShell (\sliceShellUpdate255 -> { sliceShellUpdate255 | errorMessage = Just "Notes exceed the maximum length of 5000 characters." }) (model)), Cmd.none )

                        else
                            ( (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate9 -> { sliceQueenRearingUpdate9 | queenRearingForm = Dict.remove ("notes." ++ batchId) model.queenRearing.queenRearingForm }) (model))
                            , jsUpdateBatchNotes { uid = user.uid, batchId = batchId, notes = notesValue }
                            )

                    _ ->
                        ( model, Cmd.none )
                )

        _ ->
            Nothing
