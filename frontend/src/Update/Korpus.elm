module Update.Korpus exposing (updateKorpus)

import Types.Core exposing (Model, Msg(..), User, ViewState(..), OrderCollection(..), AuthState(..))
import Types.Decoders exposing (OrderDrop, decodeOrderDrop)
import Ports exposing (..)
import Analytics exposing (..)
import Hive.Korpus exposing (..)
import Ordering exposing (..)
import Json.Decode as Decode
import List


updateKorpus : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateKorpus msg model =
    case msg of
        AddKorpusAbove apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = addKorpusAbove korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        AddKorpusBelow apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = addKorpusBelow korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        AddKorpusBetween apiaryId hiveId index ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = addKorpusBetween index h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        DeleteKorpus apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = deleteKorpus korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        ToggleKorpusQueen apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = toggleKorpusQueen korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        ToggleKorpusExcluder apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = toggleKorpusExcluder korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        ToggleKorpusFoil apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = toggleKorpusFoil korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        ToggleKorpusEntrance apiaryId hiveId korpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then { h | korpusy = toggleKorpusEntrance korpusId h.korpusy } else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        StartKorpusDrag korpusId ->
            Just ( { model | draggedKorpusId = Just korpusId }, Cmd.none )

        MoveKorpusByKeyboard apiaryId hiveId korpusId direction ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then moveKorpusByKeyboard hiveId korpusId direction h else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        DropKorpusOn apiaryId hiveId targetKorpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then dropKorpusOn hiveId targetKorpusId h else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives, draggedKorpusId = Nothing }, saveCmd )

                _ ->
                    Just ( { model | draggedKorpusId = Nothing }, Cmd.none )

        DropKorpusAfter apiaryId hiveId targetKorpusId ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then dropKorpusAfter hiveId targetKorpusId h else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives, draggedKorpusId = Nothing }, saveCmd )

                _ ->
                    Just ( { model | draggedKorpusId = Nothing }, Cmd.none )

        EndKorpusDrag ->
            Just ( { model | draggedKorpusId = Nothing }, Cmd.none )

        KorpusDropReceived value ->
            case Decode.decodeValue decodeOrderDrop value of
                Ok drop ->
                    let
                        updatedHives = applyKorpusDrop drop model.hives
                    in
                    Just ( { model | hives = updatedHives, draggedKorpusId = Nothing }, Cmd.none )

                Err _ ->
                    Just ( { model | draggedKorpusId = Nothing }, Cmd.none )

        StartOrderDrag collection apiaryId hiveId ->
            Just ( { model | draggedOrderItem = Just { collection = collection, apiaryId = apiaryId, id = hiveId } }, Cmd.none )

        MoveCommercialHiveByKeyboard apiaryId hiveId direction ->
            case model.authState of
                LoggedIn _ ->
                    let
                        updatedHives = List.map (\h -> if h.id == hiveId then moveCommercialHiveByKeyboard hiveId direction h else h) model.hives
                        saveCmd = jsUpdateHive { apiaryId = apiaryId, hiveId = hiveId, field = "korpusy", value = encodeKorpusyForHive updatedHives hiveId }
                    in
                    Just ( { model | hives = updatedHives }, saveCmd )

                _ ->
                    Just ( model, Cmd.none )

        OrderDragOver collection apiaryId hiveId ->
            Just ( { model | draggedOrderItem = Just { collection = collection, apiaryId = apiaryId, id = hiveId } }, Cmd.none )

        EndOrderDrag ->
            Just ( { model | draggedOrderItem = Nothing }, Cmd.none )

        OrderDropReceived value ->
            case Decode.decodeValue decodeOrderDrop value of
                Ok drop ->
                    let
                        updatedHives = applyOrderDrop drop model.hives
                    in
                    Just ( { model | hives = updatedHives, draggedOrderItem = Nothing }, Cmd.none )

                Err _ ->
                    Just ( { model | draggedOrderItem = Nothing }, Cmd.none )

        _ ->
            Nothing


encodeKorpusyForHive : List Types.Core.Hive -> String -> String
encodeKorpusyForHive hives hiveId =
    case List.filter (\h -> h.id == hiveId) hives |> List.head of
        Just hive ->
            hive.korpusy
                |> List.map (\k -> k.id ++ ":" ++ boolToString k.hasQueen ++ ":" ++ boolToString k.hasExcluderAbove ++ ":" ++ boolToString k.hasFoilAbove ++ ":" ++ boolToString k.hasOpenEntrance)
                |> String.join ","

        Nothing ->
            ""


moveKorpusByKeyboard : String -> String -> Int -> Types.Core.Hive -> Types.Core.Hive
moveKorpusByKeyboard hiveId korpusId direction hive =
    let
        korpusy =
            hive.korpusy

        target =
            List.indexedMap (\i k -> ( i, k )) korpusy
                |> List.filter (\( _, k ) -> k.id == korpusId)
                |> List.head
                |> Maybe.andThen (\( currentIndex, _ ) ->
                    List.drop (currentIndex + direction) korpusy
                        |> List.head
                        |> Maybe.map (\adjacent -> ( direction, adjacent ))
                )

        reordered =
            case target of
                Just ( dir, adjacent ) ->
                    if dir < 0 then
                        moveKorpusBefore korpusId adjacent.id korpusy
                    else
                        moveKorpusAfter korpusId adjacent.id korpusy

                Nothing ->
                    korpusy
    in
    { hive | korpusy = reordered }


dropKorpusOn : String -> String -> Types.Core.Hive -> Types.Core.Hive
dropKorpusOn hiveId targetKorpusId hive =
    let
        reordered =
            moveKorpusBefore hiveId targetKorpusId hive.korpusy
    in
    { hive | korpusy = reordered }


dropKorpusAfter : String -> String -> Types.Core.Hive -> Types.Core.Hive
dropKorpusAfter hiveId targetKorpusId hive =
    let
        reordered =
            moveKorpusAfter hiveId targetKorpusId hive.korpusy
    in
    { hive | korpusy = reordered }


boolToString : Bool -> String
boolToString b =
    if b then "true" else "false"


moveCommercialHiveByKeyboard : String -> Int -> Types.Core.Hive -> Types.Core.Hive
moveCommercialHiveByKeyboard hiveId direction hive =
    -- For now, just return the hive unchanged
    -- This would need to be implemented to move commercial hives within an apiary
    hive


applyKorpusDrop : OrderDrop -> List Types.Core.Hive -> List Types.Core.Hive
applyKorpusDrop drop hives =
    case drop.collection of
        CommercialHives ->
            let
                updatedHives = List.map (\h -> if h.id == drop.targetId then reorderKorpusy drop h else h) hives
            in
            updatedHives

        Apiaries ->
            let
                updatedHives = List.map (\h -> reorderCommercialHive drop h) hives
            in
            updatedHives

        MatingHives ->
            hives -- Ulik ordering handled elsewhere


reorderKorpusy : OrderDrop -> Types.Core.Hive -> Types.Core.Hive
reorderKorpusy drop hive =
    let
        korpusy = hive.korpusy

        reordered =
            if drop.after then
                moveKorpusAfter drop.draggedId drop.targetId korpusy
            else
                moveKorpusBefore drop.draggedId drop.targetId korpusy
    in
    { hive | korpusy = reordered }


reorderCommercialHive : OrderDrop -> Types.Core.Hive -> Types.Core.Hive
reorderCommercialHive drop hive =
    hive -- Simplified


applyOrderDrop : OrderDrop -> List Types.Core.Hive -> List Types.Core.Hive
applyOrderDrop drop hives =
    case drop.collection of
        CommercialHives ->
            List.map (\h -> if h.id == drop.targetId then reorderKorpusy drop h else h) hives

        Apiaries ->
            hives

        MatingHives ->
            hives