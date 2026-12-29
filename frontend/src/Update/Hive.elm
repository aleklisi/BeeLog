module Update.Hive exposing (refreshSpecialNotesForHive, updateHive)

import ModelUpdate
import Analytics exposing (..)
import Hive.DetailTabs as DetailTabs
import Hive.Snapshot exposing (..)
import Json.Encode as Encode
import ModelSync exposing (..)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Note exposing (Note)
import Hive.NewHiveValidation as NewHiveValidation


updateHive : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHive msg model =
    case msg of
        OpenNewHiveModal ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate509 -> { sliceHiveListUpdate509 | showNewHiveModal = True, newHiveName = "", newHiveError = Nothing, newHiveType = "korpusowy", newHiveFrameType = "Wielkopolska", newHiveBroodFrameType = "Wielkopolska", newHiveBroodFrameCount = 10, newHiveMaxBroodFrames = 24, newHiveHasSuper = False, newHiveSuperFrameType = "Wielkopolska 1/2", newHiveSuperCount = 1, newHiveSuperFrameCount = 10, newHiveMaxSuperFrames = 18, newHiveBreedLine = List.head model.config.breedLines |> Maybe.withDefault "", newHiveCustomBreedLine = "" }) (model))
                , Cmd.none
                )

        CloseNewHiveModal ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate508 -> { sliceHiveListUpdate508 | showNewHiveModal = False, newHiveError = Nothing, newHiveBreedLine = "", newHiveCustomBreedLine = "" }) (model))
                , Cmd.none
                )

        UpdateNewHiveName name ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate506 -> { sliceHiveListUpdate506 | newHiveName = name, newHiveError = Nothing }) (model)), Cmd.none )

        UpdateNewHiveBreedLine value ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate503 -> { sliceHiveListUpdate503 | newHiveBreedLine = value }) (model)), Cmd.none )

        UpdateNewHiveCustomBreedLine value ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate499 -> { sliceHiveListUpdate499 | newHiveCustomBreedLine = value }) (model)), Cmd.none )

        UpdateNewHiveType ht ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate494 -> { sliceHiveListUpdate494 | newHiveType = ht }) (model)), Cmd.none )

        UpdateNewHiveFrameType ft ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate488 -> { sliceHiveListUpdate488 | newHiveFrameType = ft }) (model)), Cmd.none )

        UpdateNewHiveBroodFrameType bft ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate481 -> { sliceHiveListUpdate481 | newHiveBroodFrameType = bft }) (model)), Cmd.none )

        UpdateNewHiveBroodFrameCount bfc ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate473 -> { sliceHiveListUpdate473 | newHiveBroodFrameCount = bfc }) (model)), Cmd.none )

        UpdateNewHiveMaxBroodFrames mbf ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate464 -> { sliceHiveListUpdate464 | newHiveMaxBroodFrames = mbf }) (model)), Cmd.none )

        UpdateNewHiveHasSuper hs ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate454 -> { sliceHiveListUpdate454 | newHiveHasSuper = hs }) (model)), Cmd.none )

        UpdateNewHiveSuperFrameType sft ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate443 -> { sliceHiveListUpdate443 | newHiveSuperFrameType = sft }) (model)), Cmd.none )

        UpdateNewHiveSuperCount sc ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate431 -> { sliceHiveListUpdate431 | newHiveSuperCount = Basics.max 0 sc }) (model)), Cmd.none )

        UpdateNewHiveSuperFrameCount sfc ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate418 -> { sliceHiveListUpdate418 | newHiveSuperFrameCount = sfc }) (model)), Cmd.none )

        UpdateNewHiveMaxSuperFrames msf ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate404 -> { sliceHiveListUpdate404 | newHiveMaxSuperFrames = msf }) (model)), Cmd.none )

        SubmitCreateHive apiaryId ->
            let
                newHive =
                    NewHiveValidation.validateNewHive
                        { name = model.hiveList.newHiveName
                        , breedLine = model.hiveList.newHiveBreedLine
                        , customBreedLine = model.hiveList.newHiveCustomBreedLine
                        }
            in
            case newHive of
                Err error ->
                    Just ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate389 -> { sliceHiveListUpdate389 | newHiveError = Just error }) (model)), Cmd.none )

                Ok breedLine ->
                    Just
                        ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate373 -> { sliceHiveListUpdate373 | showNewHiveModal = False, newHiveError = Nothing, newHiveBreedLine = "", newHiveCustomBreedLine = "" }) (model))
                        , Cmd.batch
                            [ jsCreateHive
                                { apiaryId = apiaryId
                                , name = model.hiveList.newHiveName
                                , hiveType = model.hiveList.newHiveType
                                , frameType = model.hiveList.newHiveFrameType
                                , broodFrameType = model.hiveList.newHiveBroodFrameType
                                , broodFrameCount = model.hiveList.newHiveBroodFrameCount
                                , maxBroodFrames = model.hiveList.newHiveMaxBroodFrames
                                , hasSuper = model.hiveList.newHiveHasSuper
                                , superFrameType = model.hiveList.newHiveSuperFrameType
                                , superCount = Basics.max 0 model.hiveList.newHiveSuperCount
                                , superFrameCount = model.hiveList.newHiveSuperFrameCount
                                , maxSuperFrames = model.hiveList.newHiveMaxSuperFrames
                                , breedLine = breedLine
                                }
                            , trackFeatureUsedCmd "commercial_hives" "create_commercial_hive"
                            ]
                        )

        UpdateHiveField apiaryId hiveId field value ->
            Just
                (let
                    updateHiveRecord h =
                        if h.id == hiveId then
                            case field of
                                "name" ->
                                    { h | name = value }

                                "hiveType" ->
                                    { h | hiveType = value }

                                "frameType" ->
                                    { h | frameType = value }

                                "broodFrameType" ->
                                    { h | broodFrameType = value }

                                "broodFrameCount" ->
                                    { h | broodFrameCount = Maybe.withDefault h.broodFrameCount (String.toInt value) }

                                "maxBroodFrames" ->
                                    { h | maxBroodFrames = Maybe.withDefault h.maxBroodFrames (String.toInt value) }

                                "hasSuper" ->
                                    { h | hasSuper = value == "true" }

                                "breedingEvaluationEnabled" ->
                                    { h | breedingEvaluationEnabled = value == "true" }

                                "varroaMonitoringEnabled" ->
                                    { h | varroaMonitoringEnabled = value == "true" }

                                "isActive" ->
                                    { h | isActive = value == "true" }

                                "superFrameType" ->
                                    { h | superFrameType = value }

                                "superCount" ->
                                    { h | superCount = Maybe.withDefault h.superCount (String.toInt value) }

                                "superFrameCount" ->
                                    { h | superFrameCount = Maybe.withDefault h.superFrameCount (String.toInt value) }

                                "maxSuperFrames" ->
                                    { h | maxSuperFrames = Maybe.withDefault h.maxSuperFrames (String.toInt value) }

                                "pollenTrap" ->
                                    { h | pollenTrap = value }

                                "queen.hasOpalit" ->
                                    let
                                        q =
                                            h.queen
                                    in
                                    { h | queen = { q | hasOpalit = value == "true" } }

                                "queen.color" ->
                                    let
                                        q =
                                            h.queen
                                    in
                                    { h | queen = { q | color = value } }

                                "queen.number" ->
                                    let
                                        q =
                                            h.queen
                                    in
                                    { h | queen = { q | number = value } }

                                "queen.breedLine" ->
                                    let
                                        q =
                                            h.queen
                                    in
                                    { h | queen = { q | breedLine = value } }

                                _ ->
                                    h

                        else
                            h

                    updatedHives =
                        List.map updateHiveRecord model.data.hives

                    previousFrameType =
                        model.data.hives
                            |> List.filter (\h -> h.id == hiveId)
                            |> List.head
                            |> Maybe.map .frameType
                            |> Maybe.withDefault ""

                    updatedFrameType =
                        updatedHives
                            |> List.filter (\h -> h.id == hiveId)
                            |> List.head
                            |> Maybe.map .frameType
                            |> Maybe.withDefault previousFrameType
                 in
                 ( refreshTodo
                    (ModelUpdate.updateData (\sliceDataUpdate100 -> { sliceDataUpdate100 | hives = updatedHives, apiaries = applyHiveFrameTypeDelta apiaryId previousFrameType updatedFrameType (syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate99 -> { sliceDataUpdate99 | hives = updatedHives }) (model))) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate44 -> { slicePerformanceUpdate44 | performanceCacheKey = "" }) (model))))
                 , jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = field, value = value }
                 )
                )

        OpenRenameHiveModal apiaryId hive ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate339 -> { sliceHiveListUpdate339 | showRenameHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }, renameHiveInput = hive.name }) (model)), Cmd.none )

        CloseRenameHiveModal ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate321 -> { sliceHiveListUpdate321 | showRenameHiveModal = Nothing, renameHiveInput = "" }) (model)), Cmd.none )

        UpdateRenameHiveInput val ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate302 -> { sliceHiveListUpdate302 | renameHiveInput = val }) (model)), Cmd.none )

        SubmitRenameHive apiaryId hiveId ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate282 -> { sliceHiveListUpdate282 | showRenameHiveModal = Nothing, renameHiveInput = "" }) (model))
                , jsUpdateHiveName { apiaryId = apiaryId, hiveId = hiveId, newName = model.hiveList.renameHiveInput }
                )

        OpenDeleteHiveModal apiaryId hive ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate261 -> { sliceHiveListUpdate261 | showDeleteHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name } }) (model)), Cmd.none )

        CloseDeleteHiveModal ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate239 -> { sliceHiveListUpdate239 | showDeleteHiveModal = Nothing }) (model)), Cmd.none )

        SubmitDeleteHive apiaryId hiveId ->
            Just
                ( (ModelUpdate.updateHiveList (\sliceHiveListUpdate216 -> { sliceHiveListUpdate216 | showDeleteHiveModal = Nothing }) (model))
                , jsDeleteHive { apiaryId = apiaryId, hiveId = hiveId }
                )

        UpdatePollenTrap apiaryId hiveId trap ->
            Just
                (let
                    normalizedTrap =
                        if trap == "dennicowy" || trap == "powałkowy" then
                            trap

                        else
                            "brak"

                    nextSince =
                        if normalizedTrap == "brak" then
                            ""

                        else
                            model.shell.currentDate

                    updatedHives =
                        List.map
                            (\h ->
                                if h.id == hiveId then
                                    { h
                                        | pollenTrap = normalizedTrap
                                        , pollenTrapSince = nextSince
                                        , lastPollenCollectionDate = ""
                                    }

                                else
                                    h
                            )
                            model.data.hives
                 in
                 ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate98 -> { sliceDataUpdate98 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate96 -> { sliceDataUpdate96 | hives = updatedHives }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate36 -> { slicePerformanceUpdate36 | performanceCacheKey = "" }) (model))))
                 , jsUpdateHiveFull
                    { apiaryId = apiaryId
                    , hiveId = hiveId
                    , fields =
                        Encode.object
                            [ ( "pollenTrap", Encode.string normalizedTrap )
                            , ( "pollenTrapSince", Encode.string nextSince )
                            , ( "lastPollenCollectionDate", Encode.string "" )
                            ]
                    }
                 )
                )

        MarkHiveInactive apiaryId hiveId ->
            updateHive (UpdateHiveField apiaryId hiveId "isActive" "false") model

        SubmitHiveSnapshot apiaryId hiveId user ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    snapshotText =
                        case maybeHive of
                            Just hive ->
                                hiveSnapshotText hive

                            Nothing ->
                                "Brak danych ula"
                 in
                 ( (ModelUpdate.updateShell (\sliceShellUpdate395 -> { sliceShellUpdate395 | successMessage = Just "📸 Zapisano zrzut ula jako notatkę!" }) (model))
                 , jsSaveNote
                    { apiaryId = apiaryId
                    , hiveId = hiveId
                    , text = snapshotText
                    , authorId = user.uid
                    , authorEmail = user.email
                    , tags = []
                    }
                 )
                )

        SetHiveDetailTab tab ->
            Just (enterHiveDetailTab tab model False)

        RetryHiveSpecialNotes ->
            Just (enterHiveDetailTab model.hiveDetail.hiveDetailTab model True)

        HiveSpecialNotesReceived result ->
            Just (handleHiveSpecialNotesReceived result model)

        _ ->
            Nothing


hiveDetailInfo : Model -> Maybe { apiaryId : String, hiveId : String }
hiveDetailInfo model =
    case model.shell.viewState of
        HiveDetailView info ->
            Just { apiaryId = info.apiaryId, hiveId = info.hiveId }

        _ ->
            Nothing


enterHiveDetailTab : HiveDetailTab -> Model -> Bool -> ( Model, Cmd Msg )
enterHiveDetailTab tab model force =
    let
        baseModel =
            if tab == VarroaTreatmentTab && String.trim model.hiveDetail.varroaTreatmentDateFrom == "" && model.shell.currentDate /= "" then
                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate443 -> { sliceHiveDetailUpdate443 | hiveDetailTab = tab, varroaTreatmentDateFrom = model.shell.currentDate }) (model))

            else
                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate442 -> { sliceHiveDetailUpdate442 | hiveDetailTab = tab }) (model))
    in
    if tab == FeedingWinteringTab then
        case hiveDetailInfo model of
            Just info ->
                ( baseModel, jsLoadNotes { apiaryId = info.apiaryId, hiveId = info.hiveId } )

            Nothing ->
                ( baseModel, Cmd.none )

    else if not (DetailTabs.isSpecialHiveDetailTab tab) then
        ( baseModel, Cmd.none )

    else
        case hiveDetailInfo model of
            Nothing ->
                ( baseModel, Cmd.none )

            Just info ->
                let
                    apiaryId =
                        model.data.hives
                            |> List.filter (\h -> h.id == info.hiveId)
                            |> List.head
                            |> Maybe.map .apiaryId
                            |> Maybe.andThen (\value -> if value /= "" then Just value else Nothing)
                            |> Maybe.withDefault info.apiaryId

                    slotMatches =
                        model.hiveDetail.hiveSpecialNotesHiveId == info.hiveId
                            && model.hiveDetail.hiveSpecialNotesKind == Just tab

                    alreadySettled =
                        case model.hiveDetail.hiveSpecialNotesStatus of
                            SpecialNotesLoaded _ ->
                                True

                            SpecialNotesLoading ->
                                True

                            _ ->
                                False

                    shouldLoad =
                        force || not (slotMatches && alreadySettled)
                in
                if shouldLoad then
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate440 -> { sliceHiveDetailUpdate440 | hiveSpecialNotesHiveId = info.hiveId, hiveSpecialNotesKind = Just tab, hiveSpecialNotesStatus = SpecialNotesLoading }) (baseModel))
                    , jsLoadHiveSpecialNotes
                        { apiaryId = apiaryId
                        , hiveId = info.hiveId
                        , kind = DetailTabs.hiveDetailTabKind tab
                        }
                    )

                else
                    ( baseModel, Cmd.none )


handleHiveSpecialNotesReceived : Result String { hiveId : String, kind : String, notes : List Note, error : Maybe String } -> Model -> ( Model, Cmd Msg )
handleHiveSpecialNotesReceived result model =
    case result of
        Ok payload ->
            case DetailTabs.hiveDetailTabForKind payload.kind of
                Just tab ->
                    if model.hiveDetail.hiveSpecialNotesHiveId == payload.hiveId && model.hiveDetail.hiveSpecialNotesKind == Just tab then
                        case payload.error of
                            Just message ->
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate437 -> { sliceHiveDetailUpdate437 | hiveSpecialNotesStatus = SpecialNotesFailed message }) (model)), Cmd.none )

                            Nothing ->
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate433 -> { sliceHiveDetailUpdate433 | hiveSpecialNotesStatus = SpecialNotesLoaded (DetailTabs.sortNotesDescending payload.notes) }) (model))
                                , Cmd.none
                                )

                    else
                        ( model, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        Err message ->
            case model.hiveDetail.hiveSpecialNotesStatus of
                SpecialNotesLoading ->
                    ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate428 -> { sliceHiveDetailUpdate428 | hiveSpecialNotesStatus = SpecialNotesFailed message }) (model)), Cmd.none )

                _ ->
                    ( model, Cmd.none )


{-| Reload special notes when viewing the matching special tab, otherwise invalidate the cached slot.
-}
refreshSpecialNotesForHive : String -> String -> Maybe HiveDetailTab -> Model -> ( Model, Cmd Msg )
refreshSpecialNotesForHive apiaryId hiveId maybeTab model =
    let
        isCurrentHive =
            case hiveDetailInfo model of
                Just info ->
                    info.hiveId == hiveId

                Nothing ->
                    False

        matchesActiveTab =
            case maybeTab of
                Just targetTab ->
                    model.hiveDetail.hiveDetailTab == targetTab

                Nothing ->
                    DetailTabs.isSpecialHiveDetailTab model.hiveDetail.hiveDetailTab
    in
    if isCurrentHive && matchesActiveTab then
        enterHiveDetailTab model.hiveDetail.hiveDetailTab model True

    else if model.hiveDetail.hiveSpecialNotesHiveId == hiveId && (maybeTab == Nothing || model.hiveDetail.hiveSpecialNotesKind == maybeTab) then
        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate422 -> { sliceHiveDetailUpdate422 | hiveSpecialNotesStatus = SpecialNotesNotLoaded }) (model)), Cmd.none )

    else
        ( model, Cmd.none )
