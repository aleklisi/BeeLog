module Update.Korpus exposing (updateKorpus)

import ModelUpdate
import Hive.Korpus exposing (..)
import Json.Decode as Decode
import Ordering exposing (..)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Decoders exposing (..)


updateKorpus : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateKorpus msg model =
    case msg of
        AddKorpusAbove apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        addKorpusAbove korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        AddKorpusBelow apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        addKorpusBelow korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        AddKorpusBetween apiaryId hiveId idx ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        addKorpusBetween idx korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        DeleteKorpus apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        deleteKorpus korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        MoveKorpusByKeyboard apiaryId hiveId korpusId direction ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId && h.apiaryId == apiaryId) model.data.hives)
                 in
                 case maybeHive of
                    Just hive ->
                        let
                            korpusy =
                                hive.korpusy

                            target =
                                findIndex (\k -> k.id == korpusId) korpusy
                                    |> Maybe.andThen (\currentIndex -> List.drop (currentIndex + direction) korpusy |> List.head)

                            reordered =
                                case target of
                                    Just adjacent ->
                                        if direction < 0 then
                                            moveKorpusBefore korpusId adjacent.id korpusy

                                        else
                                            moveKorpusAfter korpusId adjacent.id korpusy

                                    Nothing ->
                                        korpusy
                        in
                        if reordered == korpusy then
                            ( model, Cmd.none )

                        else
                            updateKorpusyForHive apiaryId hiveId reordered model

                    Nothing ->
                        ( model, Cmd.none )
                )

        ToggleKorpusQueen apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        toggleKorpusQueen korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        ToggleKorpusExcluder apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        toggleKorpusExcluder korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        ToggleKorpusFoil apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        toggleKorpusFoil korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        ToggleKorpusEntrance apiaryId hiveId korpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)

                    korpusy =
                        case maybeHive of
                            Just h ->
                                h.korpusy

                            Nothing ->
                                [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]

                    newKorpusy =
                        toggleKorpusEntrance korpusId korpusy
                 in
                 updateKorpusyForHive apiaryId hiveId newKorpusy model
                )

        StartKorpusDrag korpusId ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate479 -> { sliceHiveDetailUpdate479 | draggedKorpusId = Just korpusId }) (model)), Cmd.none )

        StartOrderDrag collection apiaryId id ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate449 -> { sliceShellUpdate449 | draggedOrderItem = Just { collection = collection, apiaryId = apiaryId, id = id }, suppressCardClick = False }) (model)), Cmd.none )

        MoveCommercialHiveByKeyboard apiaryId hiveId direction ->
            Just
                (let
                    hivesInApiary =
                        List.filter (\hive -> hive.apiaryId == apiaryId) model.data.hives

                    target =
                        findIndex (\hive -> hive.id == hiveId) hivesInApiary
                            |> Maybe.andThen (\currentIndex -> List.drop (currentIndex + direction) hivesInApiary |> List.head)
                 in
                 case target of
                    Just adjacent ->
                        let
                            after =
                                direction > 0

                            modelWithDrag =
                                (ModelUpdate.updateShell (\sliceShellUpdate448 -> { sliceShellUpdate448 | draggedOrderItem = Just { collection = CommercialHives, apiaryId = apiaryId, id = hiveId } }) (model))
                        in
                        reorderDraggedItem CommercialHives apiaryId adjacent.id after modelWithDrag

                    Nothing ->
                        ( model, Cmd.none )
                )

        OrderDragOver _ _ _ ->
            Just
                ( model, Cmd.none )

        EndOrderDrag ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate446 -> { sliceShellUpdate446 | draggedOrderItem = Nothing }) (model)), Cmd.none )

        OrderDropReceived payload ->
            Just
                (case Decode.decodeValue decodeOrderDrop payload of
                    Ok drop ->
                        let
                            dragModel =
                                (ModelUpdate.updateShell (\sliceShellUpdate443 -> { sliceShellUpdate443 | draggedOrderItem = Just { collection = drop.collection, apiaryId = drop.apiaryId, id = drop.draggedId } }) (model))
                        in
                        reorderDraggedItem drop.collection drop.apiaryId drop.targetId drop.after dragModel

                    Err _ ->
                        ( (ModelUpdate.updateShell (\sliceShellUpdate439 -> { sliceShellUpdate439 | draggedOrderItem = Nothing }) (model)), Cmd.none )
                )

        DropKorpusOn apiaryId hiveId targetKorpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)
                 in
                 case ( model.hiveDetail.draggedKorpusId, maybeHive ) of
                    ( Just draggedKorpusId, Just hive ) ->
                        let
                            reordered =
                                moveKorpusBefore draggedKorpusId targetKorpusId hive.korpusy

                            clearedModel =
                                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate478 -> { sliceHiveDetailUpdate478 | draggedKorpusId = Nothing }) (model))
                        in
                        if reordered == hive.korpusy then
                            ( clearedModel, Cmd.none )

                        else
                            updateKorpusyForHive apiaryId hiveId reordered clearedModel

                    _ ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate476 -> { sliceHiveDetailUpdate476 | draggedKorpusId = Nothing }) (model)), Cmd.none )
                )

        DropKorpusAfter apiaryId hiveId targetKorpusId ->
            Just
                (let
                    maybeHive =
                        List.head (List.filter (\h -> h.id == hiveId) model.data.hives)
                 in
                 case ( model.hiveDetail.draggedKorpusId, maybeHive ) of
                    ( Just draggedKorpusId, Just hive ) ->
                        let
                            reordered =
                                moveKorpusAfter draggedKorpusId targetKorpusId hive.korpusy

                            clearedModel =
                                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate473 -> { sliceHiveDetailUpdate473 | draggedKorpusId = Nothing }) (model))
                        in
                        if reordered == hive.korpusy then
                            ( clearedModel, Cmd.none )

                        else
                            updateKorpusyForHive apiaryId hiveId reordered clearedModel

                    _ ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate469 -> { sliceHiveDetailUpdate469 | draggedKorpusId = Nothing }) (model)), Cmd.none )
                )

        EndKorpusDrag ->
            Just
                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate464 -> { sliceHiveDetailUpdate464 | draggedKorpusId = Nothing }) (model)), Cmd.none )

        KorpusDropReceived payload ->
            Just
                (case
                    Decode.decodeValue
                        (Decode.map4 (\apiaryId hiveId korpusId after -> { apiaryId = apiaryId, hiveId = hiveId, korpusId = korpusId, after = after })
                            (Decode.field "apiaryId" Decode.string)
                            (Decode.field "hiveId" Decode.string)
                            (Decode.field "korpusId" Decode.string)
                            (Decode.field "after" Decode.bool)
                        )
                        payload
                 of
                    Ok drop ->
                        case
                            updateKorpus
                                (if drop.after then
                                    DropKorpusAfter drop.apiaryId drop.hiveId drop.korpusId

                                 else
                                    DropKorpusOn drop.apiaryId drop.hiveId drop.korpusId
                                )
                                model
                        of
                            Just result ->
                                result

                            Nothing ->
                                ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate458 -> { sliceHiveDetailUpdate458 | draggedKorpusId = Nothing }) (model)), Cmd.none )

                    Err _ ->
                        ( (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate451 -> { sliceHiveDetailUpdate451 | draggedKorpusId = Nothing }) (model)), Cmd.none )
                )

        _ ->
            Nothing
