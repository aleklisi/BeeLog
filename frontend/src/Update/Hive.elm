module Update.Hive exposing (refreshSpecialNotesForHive, updateHive)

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
                ( { model
                    | showNewHiveModal = True
                    , newHiveName = ""
                    , newHiveError = Nothing
                    , newHiveType = "korpusowy"
                    , newHiveFrameType = "Wielkopolska"
                    , newHiveBroodFrameType = "Wielkopolska"
                    , newHiveBroodFrameCount = 10
                    , newHiveMaxBroodFrames = 24
                    , newHiveHasSuper = False
                    , newHiveSuperFrameType = "Wielkopolska 1/2"
                    , newHiveSuperCount = 1
                    , newHiveSuperFrameCount = 10
                    , newHiveMaxSuperFrames = 18
                    , newHiveBreedLine = List.head model.breedLines |> Maybe.withDefault ""
                    , newHiveCustomBreedLine = ""
                  }
                , Cmd.none
                )

        CloseNewHiveModal ->
            Just
                ( { model
                    | showNewHiveModal = False
                    , newHiveError = Nothing
                    , newHiveBreedLine = ""
                    , newHiveCustomBreedLine = ""
                  }
                , Cmd.none
                )

        UpdateNewHiveName name ->
            Just
                ( { model | newHiveName = name, newHiveError = Nothing }, Cmd.none )

        UpdateNewHiveBreedLine value ->
            Just
                ( { model | newHiveBreedLine = value }, Cmd.none )

        UpdateNewHiveCustomBreedLine value ->
            Just
                ( { model | newHiveCustomBreedLine = value }, Cmd.none )

        UpdateNewHiveType ht ->
            Just
                ( { model | newHiveType = ht }, Cmd.none )

        UpdateNewHiveFrameType ft ->
            Just
                ( { model | newHiveFrameType = ft }, Cmd.none )

        UpdateNewHiveBroodFrameType bft ->
            Just
                ( { model | newHiveBroodFrameType = bft }, Cmd.none )

        UpdateNewHiveBroodFrameCount bfc ->
            Just
                ( { model | newHiveBroodFrameCount = bfc }, Cmd.none )

        UpdateNewHiveMaxBroodFrames mbf ->
            Just
                ( { model | newHiveMaxBroodFrames = mbf }, Cmd.none )

        UpdateNewHiveHasSuper hs ->
            Just
                ( { model | newHiveHasSuper = hs }, Cmd.none )

        UpdateNewHiveSuperFrameType sft ->
            Just
                ( { model | newHiveSuperFrameType = sft }, Cmd.none )

        UpdateNewHiveSuperCount sc ->
            Just
                ( { model | newHiveSuperCount = Basics.max 0 sc }, Cmd.none )

        UpdateNewHiveSuperFrameCount sfc ->
            Just
                ( { model | newHiveSuperFrameCount = sfc }, Cmd.none )

        UpdateNewHiveMaxSuperFrames msf ->
            Just
                ( { model | newHiveMaxSuperFrames = msf }, Cmd.none )

        SubmitCreateHive apiaryId ->
            let
                newHive =
                    NewHiveValidation.validateNewHive
                        { name = model.newHiveName
                        , breedLine = model.newHiveBreedLine
                        , customBreedLine = model.newHiveCustomBreedLine
                        }
            in
            case newHive of
                Err error ->
                    Just ( { model | newHiveError = Just error }, Cmd.none )

                Ok breedLine ->
                    Just
                        ( { model
                            | showNewHiveModal = False
                            , newHiveError = Nothing
                            , newHiveBreedLine = ""
                            , newHiveCustomBreedLine = ""
                          }
                        , Cmd.batch
                            [ jsCreateHive
                                { apiaryId = apiaryId
                                , name = model.newHiveName
                                , hiveType = model.newHiveType
                                , frameType = model.newHiveFrameType
                                , broodFrameType = model.newHiveBroodFrameType
                                , broodFrameCount = model.newHiveBroodFrameCount
                                , maxBroodFrames = model.newHiveMaxBroodFrames
                                , hasSuper = model.newHiveHasSuper
                                , superFrameType = model.newHiveSuperFrameType
                                , superCount = Basics.max 0 model.newHiveSuperCount
                                , superFrameCount = model.newHiveSuperFrameCount
                                , maxSuperFrames = model.newHiveMaxSuperFrames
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
                        List.map updateHiveRecord model.hives

                    previousFrameType =
                        model.hives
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
                    { model
                        | hives = updatedHives
                        , apiaries = applyHiveFrameTypeDelta apiaryId previousFrameType updatedFrameType (syncApiaryContents { model | hives = updatedHives })
                        , performanceCacheKey = ""
                    }
                 , jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = field, value = value }
                 )
                )

        OpenRenameHiveModal apiaryId hive ->
            Just
                ( { model | showRenameHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }, renameHiveInput = hive.name }, Cmd.none )

        CloseRenameHiveModal ->
            Just
                ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }, Cmd.none )

        UpdateRenameHiveInput val ->
            Just
                ( { model | renameHiveInput = val }, Cmd.none )

        SubmitRenameHive apiaryId hiveId ->
            Just
                ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }
                , jsUpdateHiveName { apiaryId = apiaryId, hiveId = hiveId, newName = model.renameHiveInput }
                )

        OpenDeleteHiveModal apiaryId hive ->
            Just
                ( { model | showDeleteHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name } }, Cmd.none )

        CloseDeleteHiveModal ->
            Just
                ( { model | showDeleteHiveModal = Nothing }, Cmd.none )

        SubmitDeleteHive apiaryId hiveId ->
            Just
                ( { model | showDeleteHiveModal = Nothing }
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
                            model.currentDate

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
                            model.hives
                 in
                 ( refreshTodo { model | hives = updatedHives, apiaries = syncApiaryContents { model | hives = updatedHives }, performanceCacheKey = "" }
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

        SubmitHiveSnapshot apiaryId hiveId user ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.hives)

                    snapshotText =
                        case maybeHive of
                            Just hive ->
                                hiveSnapshotText hive

                            Nothing ->
                                "Brak danych ula"
                 in
                 ( { model | successMessage = Just "📸 Zapisano zrzut ula jako notatkę!" }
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
            Just (enterHiveDetailTab model.hiveDetailTab model True)

        HiveSpecialNotesReceived result ->
            Just (handleHiveSpecialNotesReceived result model)

        _ ->
            Nothing


hiveDetailInfo : Model -> Maybe { apiaryId : String, hiveId : String }
hiveDetailInfo model =
    case model.viewState of
        HiveDetailView info ->
            Just { apiaryId = info.apiaryId, hiveId = info.hiveId }

        _ ->
            Nothing


enterHiveDetailTab : HiveDetailTab -> Model -> Bool -> ( Model, Cmd Msg )
enterHiveDetailTab tab model force =
    let
        baseModel =
            if tab == VarroaTreatmentTab && String.trim model.varroaTreatmentDateFrom == "" && model.currentDate /= "" then
                { model | hiveDetailTab = tab, varroaTreatmentDateFrom = model.currentDate }

            else
                { model | hiveDetailTab = tab }
    in
    if not (DetailTabs.isSpecialHiveDetailTab tab) then
        ( baseModel, Cmd.none )

    else
        case hiveDetailInfo model of
            Nothing ->
                ( baseModel, Cmd.none )

            Just info ->
                let
                    apiaryId =
                        model.hives
                            |> List.filter (\h -> h.id == info.hiveId)
                            |> List.head
                            |> Maybe.map .apiaryId
                            |> Maybe.andThen (\value -> if value /= "" then Just value else Nothing)
                            |> Maybe.withDefault info.apiaryId

                    slotMatches =
                        model.hiveSpecialNotesHiveId == info.hiveId
                            && model.hiveSpecialNotesKind == Just tab

                    alreadySettled =
                        case model.hiveSpecialNotesStatus of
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
                    ( { baseModel
                        | hiveSpecialNotesHiveId = info.hiveId
                        , hiveSpecialNotesKind = Just tab
                        , hiveSpecialNotesStatus = SpecialNotesLoading
                      }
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
                    if model.hiveSpecialNotesHiveId == payload.hiveId && model.hiveSpecialNotesKind == Just tab then
                        case payload.error of
                            Just message ->
                                ( { model | hiveSpecialNotesStatus = SpecialNotesFailed message }, Cmd.none )

                            Nothing ->
                                ( { model
                                    | hiveSpecialNotesStatus =
                                        SpecialNotesLoaded (DetailTabs.sortNotesDescending payload.notes)
                                  }
                                , Cmd.none
                                )

                    else
                        ( model, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        Err message ->
            case model.hiveSpecialNotesStatus of
                SpecialNotesLoading ->
                    ( { model | hiveSpecialNotesStatus = SpecialNotesFailed message }, Cmd.none )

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
                    model.hiveDetailTab == targetTab

                Nothing ->
                    DetailTabs.isSpecialHiveDetailTab model.hiveDetailTab
    in
    if isCurrentHive && matchesActiveTab then
        enterHiveDetailTab model.hiveDetailTab model True

    else if model.hiveSpecialNotesHiveId == hiveId && (maybeTab == Nothing || model.hiveSpecialNotesKind == maybeTab) then
        ( { model | hiveSpecialNotesStatus = SpecialNotesNotLoaded }, Cmd.none )

    else
        ( model, Cmd.none )
