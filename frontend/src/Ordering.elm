module Ordering exposing (reorderDraggedItem, moveById, splitBeforeId, replaceVisibleItems, normalizeOrder, findIndex, isUlikVisible, isApiaryVisible)

import Json.Decode as Decode
import Json.Encode as Encode
import List exposing (..)
import Maybe exposing (..)
import Tuple exposing (..)
import Ports exposing (..)
import Analytics exposing (trackFeatureUsedCmd)
import Types.Core exposing (Model, Msg, Apiary, OrderCollection(..))
import Types.Ulik exposing (UlikWeselny)
import Types.Decoders exposing (OrderDrop)
import Views.Trutowisko exposing (ulikAttentionReasons)

normalizeOrder : (a -> Int -> a) -> List a -> List a
normalizeOrder setOrder items =
    List.indexedMap (\index item -> setOrder item index) items


replaceVisibleItems : (a -> String) -> List a -> List a -> List a -> List a
replaceVisibleItems getId visible reordered allItems =
    let
        isVisible item =
            List.any (\shown -> getId shown == getId item) visible

        step item ( remaining, result ) =
            if isVisible item then
                case remaining of
                    next :: rest ->
                        ( rest, result ++ [ next ] )

                    [] ->
                        ( remaining, result ++ [ item ] )

            else
                ( remaining, result ++ [ item ] )
    in
    List.foldl step ( reordered, [] ) allItems |> Tuple.second


splitBeforeId : (a -> String) -> String -> List a -> ( List a, List a )
splitBeforeId getId targetId items =
    case items of
        [] ->
            ( [], [] )

        item :: rest ->
            if getId item == targetId then
                ( [], items )

            else
                let
                    ( before, after ) =
                        splitBeforeId getId targetId rest
                in
                ( item :: before, after )


moveById : (a -> String) -> String -> String -> Bool -> List a -> List a
moveById getId draggedId targetId after items =
    if draggedId == targetId || not (List.any (\item -> getId item == draggedId) items) || not (List.any (\item -> getId item == targetId) items) then
        items

    else
        let
            dragged =
                List.filter (\item -> getId item == draggedId) items |> List.head

            remaining =
                List.filter (\item -> getId item /= draggedId) items

            insert item =
                let
                    ( before, targetAndRest ) =
                        splitBeforeId getId targetId remaining
                in
                if after then
                    case targetAndRest of
                        target :: rest ->
                            before ++ [ target, item ] ++ rest

                        [] ->
                            items

                else
                    before ++ item :: targetAndRest
        in
        Maybe.withDefault items (Maybe.map insert dragged)


decodeOrderCollection : Decode.Decoder OrderCollection
decodeOrderCollection =
    Decode.string
        |> Decode.andThen
            (\value ->
                case value of
                    "apiaries" ->
                        Decode.succeed Apiaries

                    "commercial-hives" ->
                        Decode.succeed CommercialHives

                    "mating-hives" ->
                        Decode.succeed MatingHives

                    _ ->
                        Decode.fail "Unknown order collection"
            )


decodeOrderDrop : Decode.Decoder OrderDrop
decodeOrderDrop =
    Decode.map5 OrderDrop
        (Decode.field "collection" decodeOrderCollection)
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "draggedId" Decode.string)
        (Decode.field "targetId" Decode.string)
        (Decode.field "after" Decode.bool)


reorderDraggedItem : OrderCollection -> String -> String -> Bool -> Model -> ( Model, Cmd Msg )
reorderDraggedItem collection apiaryId targetId after model =
    case model.draggedOrderItem of
        Just dragged ->
            if dragged.collection /= collection || dragged.apiaryId /= apiaryId || dragged.id == targetId then
                ( { model | draggedOrderItem = Nothing }, Cmd.none )

            else
                case collection of
                    Apiaries ->
                        let
                            visible =
                                List.filter (isApiaryVisible model) model.apiaries

                            reordered =
                                moveById .id dragged.id targetId after visible

                            merged =
                                replaceVisibleItems .id visible reordered model.apiaries |> normalizeOrder (\item index -> { item | order = index })
                        in
                        if reordered == visible then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            ( { model | apiaries = merged, draggedOrderItem = Nothing, suppressCardClick = True }, jsSaveApiaryOrders (Encode.list encodeApiaryForOrder merged) )

                    CommercialHives ->
                        let
                            visible =
                                List.filter (\hive -> hive.apiaryId == apiaryId) model.hives

                            reordered =
                                moveById .id dragged.id targetId after visible

                            normalizedVisible =
                                normalizeOrder (\item index -> { item | order = index }) reordered

                            merged =
                                replaceVisibleItems .id visible normalizedVisible model.hives
                        in
                        if reordered == visible then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            ( { model | hives = merged, draggedOrderItem = Nothing, suppressCardClick = True }
                            , Cmd.batch
                                [ jsSaveHiveOrders { apiaryId = apiaryId, hives = normalizedVisible }
                                , trackFeatureUsedCmd "commercial_hives" "reorder_hives"
                                ]
                            )

                    MatingHives ->
                        if not (List.all (\ulik -> ulik.apiaryId == apiaryId) model.uliki) then
                            ( { model | draggedOrderItem = Nothing }, Cmd.none )

                        else
                            let
                                visible =
                                    List.filter (isUlikVisible model) model.uliki

                                reordered =
                                    moveById .id dragged.id targetId after visible

                                merged =
                                    replaceVisibleItems .id visible reordered model.uliki |> normalizeOrder (\item index -> { item | order = index })
                            in
                            if reordered == visible then
                                ( { model | draggedOrderItem = Nothing }, Cmd.none )

                            else
                                ( { model | uliki = merged, draggedOrderItem = Nothing, suppressCardClick = True }, jsSaveUlikOrders { apiaryId = apiaryId, uliki = merged } )

        Nothing ->
            ( model, Cmd.none )


isUlikVisible : Model -> UlikWeselny -> Bool
isUlikVisible model ulik =
    (model.ulikFilter == "all" || ulik.state == model.ulikFilter)
        && (not model.ulikActionRequiredOnly || not (List.isEmpty (ulikAttentionReasons model.currentDate ulik)))


isApiaryVisible : Model -> Apiary -> Bool
isApiaryVisible model apiary =
    (model.enablePasieczyskaTowarowe || apiary.apiaryType /= "towarowe")
        && (model.enableTrutowiska || apiary.apiaryType /= "trutowisko")
        && (model.apiaryFilter == "all" || apiary.apiaryType == model.apiaryFilter)


findIndex : (a -> Bool) -> List a -> Maybe Int
findIndex predicate items =
    items
        |> List.indexedMap Tuple.pair
        |> List.filter (\( _, item ) -> predicate item)
        |> List.head
        |> Maybe.map Tuple.first


encodeApiaryForOrder : Apiary -> Encode.Value
encodeApiaryForOrder apiary =
    Encode.object
        [ ( "id", Encode.string apiary.id )
        , ( "order", Encode.int apiary.order )
        ]
