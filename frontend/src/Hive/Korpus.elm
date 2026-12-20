module Hive.Korpus exposing (addKorpusAbove, addKorpusBelow, addKorpusBetween, createKorpus, insertKorpusBefore, insertKorpusAfter, moveKorpusBefore, moveKorpusAfter, deleteKorpus, toggleKorpusQueen, toggleKorpusExcluder, toggleKorpusFoil, toggleKorpusEntrance, updateKorpusyForHive)

import ModelUpdate
import Json.Encode as Encode
import List exposing (..)
import Maybe exposing (..)
import Ports exposing (..)
import ModelSync exposing (refreshTodo, syncApiaryContents)
import Types.Core exposing (Model, Msg)
import Types.Hive exposing (Korpus)
import Types.Decoders exposing (encodeKorpusy)

updateKorpusyForHive : String -> String -> List Korpus -> Model -> ( Model, Cmd Msg )
updateKorpusyForHive apiaryId hiveId newKorpusy model =
    let
        updatedHives =
            List.map
                (\h ->
                    if h.id == hiveId then
                        { h | korpusy = newKorpusy }

                    else
                        h
                )
                model.data.hives

        updatedHive =
            List.head (List.filter (\h -> h.id == hiveId) updatedHives)
    in
    case updatedHive of
        Just h ->
            ( refreshTodo (ModelUpdate.updateData (\sliceDataUpdate355 -> { sliceDataUpdate355 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate354 -> { sliceDataUpdate354 | hives = updatedHives }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate167 -> { slicePerformanceUpdate167 | performanceCacheKey = "" }) (model))))
            , jsUpdateHiveFull { apiaryId = apiaryId, hiveId = hiveId, fields = Encode.object [ ( "korpusy", encodeKorpusy h.korpusy ) ] }
            )

        Nothing ->
            ( (ModelUpdate.updateData (\sliceDataUpdate353 -> { sliceDataUpdate353 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate351 -> { sliceDataUpdate351 | hives = updatedHives }) (model)) }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate166 -> { slicePerformanceUpdate166 | performanceCacheKey = "" }) (model)))), Cmd.none )


toggleKorpusEntrance : String -> List Korpus -> List Korpus
toggleKorpusEntrance targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasOpenEntrance = not k.hasOpenEntrance }

            else
                k
        )
        korpusy


toggleKorpusFoil : String -> List Korpus -> List Korpus
toggleKorpusFoil targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasFoilAbove = not k.hasFoilAbove }

            else
                k
        )
        korpusy


toggleKorpusExcluder : String -> List Korpus -> List Korpus
toggleKorpusExcluder targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasExcluderAbove = not k.hasExcluderAbove }

            else
                k
        )
        korpusy


toggleKorpusQueen : String -> List Korpus -> List Korpus
toggleKorpusQueen targetId korpusy =
    List.map
        (\k ->
            if k.id == targetId then
                { k | hasQueen = not k.hasQueen }

            else
                k
        )
        korpusy


deleteKorpus : String -> List Korpus -> List Korpus
deleteKorpus targetId korpusy =
    if List.length korpusy <= 1 then
        korpusy

    else
        List.filter (\k -> k.id /= targetId) korpusy


moveKorpusAfter : String -> String -> List Korpus -> List Korpus
moveKorpusAfter draggedId targetId korpusy =
    if draggedId == targetId then
        korpusy

    else
        let
            maybeDragged =
                List.head (List.filter (\k -> k.id == draggedId) korpusy)

            targetExists =
                List.any (\k -> k.id == targetId) korpusy
        in
        case maybeDragged of
            Just dragged ->
                if targetExists then
                    insertKorpusAfter targetId dragged (List.filter (\k -> k.id /= draggedId) korpusy)

                else
                    korpusy

            Nothing ->
                korpusy


moveKorpusBefore : String -> String -> List Korpus -> List Korpus
moveKorpusBefore draggedId targetId korpusy =
    if draggedId == targetId then
        korpusy

    else
        let
            maybeDragged =
                List.head (List.filter (\k -> k.id == draggedId) korpusy)

            targetExists =
                List.any (\k -> k.id == targetId) korpusy
        in
        case maybeDragged of
            Just dragged ->
                if targetExists then
                    insertKorpusBefore targetId dragged (List.filter (\k -> k.id /= draggedId) korpusy)

                else
                    korpusy

            Nothing ->
                korpusy


insertKorpusAfter : String -> Korpus -> List Korpus -> List Korpus
insertKorpusAfter targetId korpus korpusy =
    case korpusy of
        [] ->
            [ korpus ]

        current :: rest ->
            if current.id == targetId then
                current :: korpus :: rest

            else
                current :: insertKorpusAfter targetId korpus rest


insertKorpusBefore : String -> Korpus -> List Korpus -> List Korpus
insertKorpusBefore targetId korpus korpusy =
    case korpusy of
        [] ->
            [ korpus ]

        current :: rest ->
            if current.id == targetId then
                korpus :: current :: rest

            else
                current :: insertKorpusBefore targetId korpus rest


createKorpus : List Korpus -> Korpus
createKorpus korpusy =
    let
        maxId =
            Maybe.withDefault 0 (List.maximum (List.filterMap (\k -> String.toInt k.id) korpusy))
    in
    { id = String.fromInt (maxId + 1), hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False }


addKorpusBetween : Int -> List Korpus -> List Korpus
addKorpusBetween idx korpusy =
    let
        maxId =
            Maybe.withDefault 0 (List.maximum (List.filterMap (\k -> String.toInt k.id) korpusy))

        newId =
            String.fromInt (maxId + 1)

        newKorpus =
            { id = newId, hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False }
    in
    List.take (idx + 1) korpusy ++ [ newKorpus ] ++ List.drop (idx + 1) korpusy


addKorpusBelow : String -> List Korpus -> List Korpus
addKorpusBelow targetId korpusy =
    insertKorpusAfter targetId (createKorpus korpusy) korpusy


addKorpusAbove : String -> List Korpus -> List Korpus
addKorpusAbove targetId korpusy =
    let
        newKorpus =
            createKorpus korpusy
    in
    insertKorpusBefore targetId newKorpus korpusy
