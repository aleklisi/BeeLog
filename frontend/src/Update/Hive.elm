module Update.Hive exposing (updateHive)

import Types.Core exposing (Model, Msg(..), User, ViewState(..), Hive, AuthState(..))
import Ports exposing (..)
import Analytics exposing (..)
import Hive.Korpus exposing (..)
import Hive.Snapshot exposing (..)


updateHive : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHive msg model =
    case msg of
        OpenNewHiveModal ->
            Just ( { model | showNewHiveModal = True, newHiveName = "", newHiveType = "korpusowy", newHiveFrameType = "Wielkopolska", newHiveBroodFrameType = "Wielkopolska", newHiveBroodFrameCount = 10, newHiveMaxBroodFrames = 24, newHiveHasSuper = False, newHiveSuperFrameType = "Wielkopolska 1/2", newHiveSuperCount = 1, newHiveSuperFrameCount = 10, newHiveMaxSuperFrames = 18 }, Cmd.none )

        CloseNewHiveModal ->
            Just ( { model | showNewHiveModal = False, newHiveName = "", newHiveType = "korpusowy", newHiveFrameType = "Wielkopolska", newHiveBroodFrameType = "Wielkopolska", newHiveBroodFrameCount = 10, newHiveMaxBroodFrames = 24, newHiveHasSuper = False, newHiveSuperFrameType = "Wielkopolska 1/2", newHiveSuperCount = 1, newHiveSuperFrameCount = 10, newHiveMaxSuperFrames = 18 }, Cmd.none )

        UpdateNewHiveName name ->
            Just ( { model | newHiveName = name }, Cmd.none )

        UpdateNewHiveType hiveType ->
            Just ( { model | newHiveType = hiveType }, Cmd.none )

        UpdateNewHiveFrameType frameType ->
            Just ( { model | newHiveFrameType = frameType }, Cmd.none )

        UpdateNewHiveBroodFrameType frameType ->
            Just ( { model | newHiveBroodFrameType = frameType }, Cmd.none )

        UpdateNewHiveBroodFrameCount count ->
            Just ( { model | newHiveBroodFrameCount = count }, Cmd.none )

        UpdateNewHiveMaxBroodFrames count ->
            Just ( { model | newHiveMaxBroodFrames = count }, Cmd.none )

        UpdateNewHiveHasSuper hasSuper ->
            Just ( { model | newHiveHasSuper = hasSuper }, Cmd.none )

        UpdateNewHiveSuperFrameType frameType ->
            Just ( { model | newHiveSuperFrameType = frameType }, Cmd.none )

        UpdateNewHiveSuperCount count ->
            Just ( { model | newHiveSuperCount = count }, Cmd.none )

        UpdateNewHiveSuperFrameCount count ->
            Just ( { model | newHiveSuperFrameCount = count }, Cmd.none )

        UpdateNewHiveMaxSuperFrames count ->
            Just ( { model | newHiveMaxSuperFrames = count }, Cmd.none )

        SubmitCreateHive apiaryId ->
            if String.trim model.newHiveName /= "" then
                case model.authState of
                    LoggedIn user ->
                        let
                            hive =
                                { name = String.trim model.newHiveName
                                , hiveType = model.newHiveType
                                , frameType = model.newHiveFrameType
                                , broodFrameType = model.newHiveBroodFrameType
                                , broodFrameCount = model.newHiveBroodFrameCount
                                , maxBroodFrames = model.newHiveMaxBroodFrames
                                , hasSuper = model.newHiveHasSuper
                                , superFrameType = model.newHiveSuperFrameType
                                , superCount = model.newHiveSuperCount
                                , superFrameCount = model.newHiveSuperFrameCount
                                , maxSuperFrames = model.newHiveMaxSuperFrames
                                , korpusy = []
                                }
                        in
                        Just ( { model | showNewHiveModal = False }, jsCreateHive { apiaryId = apiaryId, name = model.newHiveName, hiveType = model.newHiveType, frameType = model.newHiveFrameType, broodFrameType = model.newHiveBroodFrameType, broodFrameCount = model.newHiveBroodFrameCount, maxBroodFrames = model.newHiveMaxBroodFrames, hasSuper = model.newHiveHasSuper, superFrameType = model.newHiveSuperFrameType, superCount = model.newHiveSuperCount, superFrameCount = model.newHiveSuperFrameCount, maxSuperFrames = model.newHiveMaxSuperFrames } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        UpdateHiveField apiaryId hiveId field value ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then updateHiveField h field value else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = field, value = value }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        OpenRenameHiveModal apiaryId hive ->
            Just ( { model | showRenameHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name }, renameHiveInput = hive.name }, Cmd.none )

        CloseRenameHiveModal ->
            Just ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }, Cmd.none )

        UpdateRenameHiveInput name ->
            Just ( { model | renameHiveInput = name }, Cmd.none )

        SubmitRenameHive apiaryId hiveId ->
            if String.trim model.renameHiveInput /= "" then
                case model.authState of
                    LoggedIn user ->
                        Just ( { model | showRenameHiveModal = Nothing, renameHiveInput = "" }, jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "name", value = String.trim model.renameHiveInput } )

                    _ ->
                        Just ( model, Cmd.none )
            else
                Just ( model, Cmd.none )

        OpenDeleteHiveModal apiaryId hive ->
            Just ( { model | showDeleteHiveModal = Just { apiaryId = apiaryId, hiveId = hive.id, hiveName = hive.name } }, Cmd.none )

        CloseDeleteHiveModal ->
            Just ( { model | showDeleteHiveModal = Nothing }, Cmd.none )

        SubmitDeleteHive apiaryId hiveId ->
            case model.authState of
                LoggedIn user ->
                    Just ( { model | showDeleteHiveModal = Nothing }, jsDeleteHive { apiaryId = apiaryId, hiveId = hiveId } )

                _ ->
                    Just ( model, Cmd.none )

        UpdatePollenTrap apiaryId hiveId value ->
            case model.authState of
                LoggedIn user ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | pollenTrap = value } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "pollenTrap", value = value }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        SubmitHiveSnapshot apiaryId hiveId user ->
            let
                hive = List.filter (\h -> h.id == hiveId) model.hives |> List.head
                snapshotText = Maybe.map hiveSnapshotText hive |> Maybe.withDefault ""
            in
            case model.authState of
                LoggedIn u ->
                    Just ( model, jsSaveNote { apiaryId = apiaryId, hiveId = hiveId, text = snapshotText, authorId = u.uid, authorEmail = u.email, tags = [ "snapshot" ] } )

                _ ->
                    Just ( model, Cmd.none )

        _ ->
            Nothing


updateHiveField : Hive -> String -> String -> Hive
updateHiveField hive field value =
    case field of
        "name" ->
            { hive | name = value }

        "hiveType" ->
            { hive | hiveType = value }

        "frameType" ->
            { hive | frameType = value }

        "broodFrameType" ->
            { hive | broodFrameType = value }

        "broodFrameCount" ->
            { hive | broodFrameCount = String.toInt value |> Maybe.withDefault hive.broodFrameCount }

        "maxBroodFrames" ->
            { hive | maxBroodFrames = String.toInt value |> Maybe.withDefault hive.maxBroodFrames }

        "hasSuper" ->
            { hive | hasSuper = value == "true" }

        "superFrameType" ->
            { hive | superFrameType = value }

        "superCount" ->
            { hive | superCount = String.toInt value |> Maybe.withDefault hive.superCount }

        "superFrameCount" ->
            { hive | superFrameCount = String.toInt value |> Maybe.withDefault hive.superFrameCount }

        "maxSuperFrames" ->
            { hive | maxSuperFrames = String.toInt value |> Maybe.withDefault hive.maxSuperFrames }

        "pollenTrap" ->
            { hive | pollenTrap = value }

        _ ->
            hive