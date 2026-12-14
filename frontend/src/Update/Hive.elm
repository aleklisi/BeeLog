module Update.Hive exposing (updateHive)

import Analytics exposing (..)
import Hive.Snapshot exposing (..)
import ModelSync exposing (..)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)


updateHive : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHive msg model =
    case msg of
        OpenNewHiveModal ->
            Just
                ( { model
                    | showNewHiveModal = True
                    , newHiveName = ""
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
                  }
                , Cmd.none
                )

        CloseNewHiveModal ->
            Just
                ( { model | showNewHiveModal = False }, Cmd.none )

        UpdateNewHiveName name ->
            Just
                ( { model | newHiveName = name }, Cmd.none )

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
            Just
                ( { model | showNewHiveModal = False }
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
                    updatedHives =
                        List.map
                            (\h ->
                                if h.id == hiveId then
                                    { h | pollenTrap = trap }

                                else
                                    h
                            )
                            model.hives
                 in
                 ( refreshTodo { model | hives = updatedHives, apiaries = syncApiaryContents { model | hives = updatedHives }, performanceCacheKey = "" }, jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "pollenTrap", value = trap } )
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

        _ ->
            Nothing
