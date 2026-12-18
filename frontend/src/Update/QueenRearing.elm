module Update.QueenRearing exposing (updateQueenRearing)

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
                                case model.combinePopup of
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
                                refreshTodo { model | queenRearingData = data, queenRearingLoaded = True, combinePopup = nextCombinePopup }
                        in
                        case model.pendingDeepLink of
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
                                    { updatedModel
                                        | queenRearingSubView = QRSubViewList
                                        , pendingDeepLink = Nothing
                                    }

                            _ ->
                                ( updatedModel, Cmd.none )

                    Err error ->
                        ( { model | queenRearingLoaded = True, errorMessage = Just ("Queen-rearing data could not be read: " ++ error) }, Cmd.none )
                )

        SetQueenRearingResourcesTab tab ->
            Just ( { model | queenRearingResourcesTab = tab }, Cmd.none )

        QueenRearingInput key value ->
            Just
                (let
                    baseForm =
                        Dict.insert key value model.queenRearingForm

                    nextForm =
                        if key == "breedingFrameId" then
                            case List.filter (\f -> f.id == value) model.queenRearingData.breedingFrames |> List.head of
                                Just frame ->
                                    Dict.insert "graftCount" (String.fromInt frame.larvaeCount) baseForm

                                Nothing ->
                                    baseForm

                        else
                            baseForm
                 in
                 ( { model | queenRearingForm = nextForm }, Cmd.none )
                )

        SaveQueenResource kind ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        let
                            editingId =
                                Maybe.map .id model.editingQueenResource

                            isEditing =
                                model.editingQueenResource /= Nothing

                            tr en pl =
                                if model.language == EN then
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

                                    else if not (Batches.isBreedingFrameNumberUnique frameNumber editingId model.queenRearingData.breedingFrames) then
                                        Just (tr "A breeding frame with this number already exists." "Ramka hodowlana o tym numerze już istnieje.")

                                    else if larvaeCount <= 0 then
                                        Just (tr "Enter a positive larvae count." "Podaj dodatnią liczbę larw do przełożenia.")

                                    else if isEditing && nfcTagId == "" then
                                        Just (tr "Enter an NFC tag code." "Podaj kod NFC ramki.")

                                    else if nfcTagId /= "" && not (Batches.isBreedingFrameNfcTagUnique nfcTagId editingId model.queenRearingData.breedingFrames) then
                                        Just (tr "This NFC tag code is already assigned to another breeding frame." "Ten kod NFC jest już przypisany do innej ramki hodowlanej.")

                                    else
                                        Nothing

                                else
                                    Nothing
                        in
                        case validationError of
                            Just errMsg ->
                                ( { model | errorMessage = Just errMsg }, Cmd.none )

                            Nothing ->
                                let
                                    fields =
                                        queenResourceFields kind isEditing model

                                    command =
                                        case model.editingQueenResource of
                                            Just editing ->
                                                jsUpdateQueenResource { uid = user.uid, kind = editing.kind, id = editing.id, fields = fields }

                                            Nothing ->
                                                jsCreateQueenResource { uid = user.uid, kind = kind, fields = fields }
                                in
                                ( { model | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm kind model.queenRearingForm }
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
                            model.queenRearingData.breederQueens
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "breedLine", String.join " " (List.filter (\part -> part /= "") [ item.breed, item.line ]) ), ( "markingColor", item.markingColor ), ( "markingCode", item.markingCode ), ( "hiveNumber", String.fromInt item.hiveNumber ) ])
                                |> Maybe.withDefault []

                        else if kind == "breedingFrames" then
                            model.queenRearingData.breedingFrames
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "number", item.number ), ( "larvaeCount", String.fromInt item.larvaeCount ), ( "nfcTagId", item.nfcTagId ) ])
                                |> Maybe.withDefault []

                        else
                            let
                                colonies =
                                    if kind == "starterColonies" then
                                        model.queenRearingData.starterColonies

                                    else
                                        model.queenRearingData.finisherColonies
                            in
                            colonies
                                |> List.filter (\item -> item.id == id)
                                |> List.head
                                |> Maybe.map (\item -> [ ( "hiveNumber", String.fromInt item.hiveNumber ), ( "name", item.name ) ])
                                |> Maybe.withDefault []
                 in
                 ( { model | editingQueenResource = Just { kind = kind, id = id }, queenRearingForm = List.foldl (\( key, value ) form -> Dict.insert (kind ++ "." ++ key) value form) model.queenRearingForm pairs }, Cmd.none )
                )

        CancelQueenResourceEdit ->
            Just
                ( { model | editingQueenResource = Nothing, queenRearingForm = clearQueenResourceForm (Maybe.withDefault "" (Maybe.map .kind model.editingQueenResource)) model.queenRearingForm }, Cmd.none )

        DeleteQueenResource kind id ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        if kind == "breedingFrames" && Batches.isBreedingFrameInActiveBatch id model.queenRearingData.rearingBatches then
                            ( { model
                                | errorMessage =
                                    Just
                                        (if model.language == EN then
                                            "A breeding frame assigned to an active batch cannot be deleted."

                                         else
                                            "Nie można usunąć ramki hodowlanej przypisanej do aktywnej serii."
                                        )
                              }
                            , Cmd.none
                            )

                        else
                            let
                                ( navigatedModel, navCmd ) =
                                    case model.viewState of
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
                (case ( model.authState, String.toInt (String.left 4 model.currentDate) ) of
                    ( LoggedIn user, Just year ) ->
                        ( { model | queenRearingForm = Dict.insert "graftCount" (String.fromInt model.defaultGraftCount) model.queenRearingForm }
                        , Cmd.batch
                            [ jsCreatePlannedRearingBatch { uid = user.uid, year = String.fromInt year, fields = Encode.object [ ( "createdAt", Encode.string model.currentDate ) ] }
                            , trackFeatureUsedCmd "queen_rearing" "create_batch"
                            ]
                        )

                    _ ->
                        ( { model | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }, Cmd.none )
                )

        StartRearingBatch batchId ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        case ( String.toInt (queenFormValue "graftCount" model), Schedule.calculateSchedule { graftCount = model.defaultGraftCount, starterDurationDays = model.starterDurationDays, isolationDay = model.isolationDay, emergenceDay = model.emergenceDay } (queenFormValue "graftedAt" model) ) of
                            ( Just graftCount, Just schedule ) ->
                                let
                                    maybeBatch =
                                        List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches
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
                                            && List.any (\f -> f.id == breedingFrameId) model.queenRearingData.breedingFrames

                                    graftDate =
                                        String.left 10 (String.trim (queenFormValue "graftedAt" model))

                                    candidatePeriod =
                                        { startDate = graftDate
                                        , endDate = schedule.starterTransferAt
                                        }

                                    isStarterAvailable =
                                        Occupancy.isColonyAvailableForPeriod starterId True (Just batchId) candidatePeriod model.queenRearingData.rearingBatches
                                            && (model.queenRearingData.starterColonies
                                                    |> List.filter (\c -> c.id == starterId)
                                                    |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                               )
                                in
                                if graftCount <= 0 || queenFormValue "breederQueenId" model == "" || starterId == "" then
                                    ( { model | errorMessage = Just "Choose a breeder queen and enter a positive whole graft count." }, Cmd.none )

                                else if not isBreedingFrameValid then
                                    ( { model
                                        | errorMessage =
                                            Just
                                                (if model.language == EN then
                                                    "Choose a breeding frame with an NFC tag."

                                                 else
                                                    "Wybierz ramkę hodowlaną z tagiem NFC."
                                                )
                                      }
                                    , Cmd.none
                                    )

                                else if not isStarterAvailable then
                                    ( { model | errorMessage = Just "The selected starter is already reserved." }, Cmd.none )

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
                                            , starterDurationDays = model.starterDurationDays
                                            , isolationDay = model.isolationDay
                                            , emergenceDay = model.emergenceDay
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
                                ( { model | errorMessage = Just "The queen-rearing schedule defaults are invalid." }, Cmd.none )

                    _ ->
                        ( model, Cmd.none )
                )

        AssignRearingBatchResources batchId ->
            Just
                (case ( model.authState, List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head ) of
                    ( LoggedIn user, Just batch ) ->
                        let
                            starterId =
                                Dict.get ("assignStarterId." ++ batchId) model.queenRearingForm
                                    |> Maybe.withDefault (Maybe.withDefault "" batch.starterColonyId)

                            finisherId =
                                Dict.get ("assignFinisherId." ++ batchId) model.queenRearingForm
                                    |> Maybe.withDefault (Maybe.withDefault "" batch.finisherColonyId)

                            breedingFrameId =
                                Dict.get ("assignBreedingFrameId." ++ batchId) model.queenRearingForm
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
                                    not (Occupancy.isColonyAvailableForPeriod starterId True (Just batchId) starterPeriod model.queenRearingData.rearingBatches)
                                        || (batch.status
                                                == Schedule.InStarter
                                                && not
                                                    (model.queenRearingData.starterColonies
                                                        |> List.filter (\c -> c.id == starterId)
                                                        |> List.all (\c -> c.activeBatchId == Nothing || c.activeBatchId == Just batchId)
                                                    )
                                           )

                                else
                                    False

                            finisherConflict =
                                if finisherId /= "" && hasValidGraftDate then
                                    not (Occupancy.isColonyAvailableForPeriod finisherId False (Just batchId) finisherPeriod model.queenRearingData.rearingBatches)
                                        || (batch.status
                                                == Schedule.InFinisher
                                                && not
                                                    (model.queenRearingData.finisherColonies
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
                            ( { model | errorMessage = Just "The selected starter is already reserved." }, Cmd.none )

                        else if finisherConflict then
                            ( { model | errorMessage = Just "The selected finisher is already reserved." }, Cmd.none )

                        else if breedingFrameId == "" || not (List.any (\f -> f.id == breedingFrameId) model.queenRearingData.breedingFrames) then
                            ( { model
                                | errorMessage =
                                    Just
                                        (if model.language == EN then
                                            "Choose a breeding frame with an NFC tag."

                                         else
                                            "Wybierz ramkę hodowlaną z tagiem NFC."
                                        )
                              }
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
                (case ( model.authState, String.toInt (queenFormValue "count" model) ) of
                    ( LoggedIn user, Just count ) ->
                        let
                            maybeBatch =
                                List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches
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
                                        Occupancy.isColonyAvailableForPeriod finisherId False (Just batchId) candidatePeriod model.queenRearingData.rearingBatches
                                            && (model.queenRearingData.finisherColonies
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
                            ( { model | errorMessage = Just "Accepted cell count must be between 1 and the graft count." }, Cmd.none )

                        else if (action == "completeDirect" || action == "completeIncubator") && not isEmergedCountValid then
                            ( { model | errorMessage = Just "Emergence count is outside the accepted count." }, Cmd.none )

                        else if action == "toFinisher" && (finisherId == "" || not isFinisherAvailable) then
                            ( { model | errorMessage = Just "The selected finisher is already reserved." }, Cmd.none )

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
                        ( { model | errorMessage = Just "Enter a whole-number count for this transition." }, Cmd.none )
                )

        DeleteRearingBatch batchId ->
            Just
                (case model.authState of
                    LoggedIn user ->
                        let
                            ( navigatedModel, navCmd ) =
                                if model.viewState == QueenRearingBatchView batchId then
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
                (case ( model.authState, List.filter (\b -> b.id == batchId) model.queenRearingData.rearingBatches |> List.head ) of
                    ( LoggedIn user, Just batch ) ->
                        let
                            notesValue =
                                Dict.get ("notes." ++ batchId) model.queenRearingForm
                                    |> Maybe.withDefault batch.notes
                        in
                        if String.length notesValue > 5000 then
                            ( { model | errorMessage = Just "Notes exceed the maximum length of 5000 characters." }, Cmd.none )

                        else
                            ( { model | queenRearingForm = Dict.remove ("notes." ++ batchId) model.queenRearingForm }
                            , jsUpdateBatchNotes { uid = user.uid, batchId = batchId, notes = notesValue }
                            )

                    _ ->
                        ( model, Cmd.none )
                )

        _ ->
            Nothing
