module Types.QueenRearing exposing
    ( BreederQueen
    , BreedingFrame
    , Colony
    , CombineRef
    , QueenRearingData
    , RepeatingBatch
    , batchDecoder
    , batchEncoder
    , breederQueenDecoder
    , breederQueenEncoder
    , breedingFrameDecoder
    , breedingFrameEncoder
    , colonyDecoder
    , colonyEncoder
    , dataDecoder
    , trelloBatchExportEncoder
    , trelloCardPayloadEncoder
    , trelloResourceAssignmentEncoder
    )

import Json.Decode as Decode
import Json.Encode as Encode
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import QueenRearing.Trello as Trello


type alias BreederQueen =
    { id : String
    , breed : String
    , line : String
    , markingColor : String
    , markingCode : String
    , hiveNumber : Int
    , active : Bool
    }


type alias Colony =
    { id : String
    , name : String
    , hiveNumber : Int
    , availability : Occupancy.ColonyAvailability
    , completedSeries : Int
    , activeBatchId : Maybe String
    }


type alias BreedingFrame =
    { id : String
    , number : String
    , larvaeCount : Int
    , nfcTagId : String
    , nfcLink : String
    }


type alias CombineRef =
    { batchId : String
    , batchNumber : String
    }


type alias RepeatingBatch =
    { id : String
    , number : String
    , status : Schedule.BatchStatus
    , breederQueenId : String
    , breedingFrameId : Maybe String
    , starterColonyId : Maybe String
    , finisherColonyId : Maybe String
    , graftCount : Int
    , acceptedCount : Maybe Int
    , emergedCount : Maybe Int
    , incubatorBar : Maybe String
    , graftedAt : String
    , timeZone : String
    , starterDurationDays : Int
    , isolationDay : Int
    , emergenceDay : Int
    , starterTransferAt : Maybe String
    , isolationAt : Maybe String
    , emergenceAt : Maybe String
    , deadlineEpoch : Maybe Int
    , trelloCardId : Maybe String
    , trelloCardUrl : Maybe String
    , trelloListId : Maybe String
    , notes : String
    , combinedFrom : List CombineRef
    , combinedInto : Maybe CombineRef
    }


type alias QueenRearingData =
    { breederQueens : List BreederQueen
    , starterColonies : List Colony
    , finisherColonies : List Colony
    , breedingFrames : List BreedingFrame
    , rearingBatches : List RepeatingBatch
    }


andMap : Decode.Decoder a -> Decode.Decoder (a -> b) -> Decode.Decoder b
andMap value function =
    Decode.map2 (\f a -> f a) function value


breederQueenDecoder : Decode.Decoder BreederQueen
breederQueenDecoder =
    Decode.succeed BreederQueen
        |> andMap (fieldDefault "id" Decode.string "")
        |> andMap (fieldDefault "breed" Decode.string "")
        |> andMap (fieldDefault "line" Decode.string "")
        |> andMap (fieldDefault "markingColor" Decode.string "")
        |> andMap (fieldDefault "markingCode" Decode.string "")
        |> andMap (fieldDefault "hiveNumber" hiveNumberDecoder 0)
        |> andMap (fieldDefault "active" Decode.bool True)


breederQueenEncoder : BreederQueen -> Encode.Value
breederQueenEncoder queen =
    Encode.object
        [ ( "id", Encode.string queen.id )
        , ( "breed", Encode.string queen.breed )
        , ( "line", Encode.string queen.line )
        , ( "markingColor", Encode.string queen.markingColor )
        , ( "markingCode", Encode.string queen.markingCode )
        , ( "hiveNumber", Encode.int queen.hiveNumber )
        , ( "active", Encode.bool queen.active )
        ]


colonyDecoder : Decode.Decoder Colony
colonyDecoder =
    Decode.succeed Colony
        |> andMap (fieldDefault "id" Decode.string "")
        |> andMap (fieldDefault "name" Decode.string "")
        |> andMap (fieldDefault "hiveNumber" hiveNumberDecoder 0)
        |> andMap
            (fieldDefault "availability" Decode.string "PUSTY"
                |> Decode.map
                    (\value ->
                        if value == "ZAJETY" then
                            Occupancy.Reserved

                        else
                            Occupancy.Available
                    )
            )
        |> andMap (fieldDefault "completedSeries" Decode.int 0)
        |> andMap (optionalField "activeBatchId" Decode.string)


colonyEncoder : Colony -> Encode.Value
colonyEncoder colony =
    Encode.object
        [ ( "id", Encode.string colony.id )
        , ( "name", Encode.string colony.name )
        , ( "hiveNumber", Encode.int colony.hiveNumber )
        , ( "availability"
          , Encode.string
                (if colony.availability == Occupancy.Reserved then
                    "ZAJETY"

                 else
                    "PUSTY"
                )
          )
        , ( "completedSeries", Encode.int colony.completedSeries )
        , ( "activeBatchId", maybeString colony.activeBatchId )
        ]


breedingFrameDecoder : Decode.Decoder BreedingFrame
breedingFrameDecoder =
    Decode.succeed BreedingFrame
        |> andMap (fieldDefault "id" Decode.string "")
        |> andMap (fieldDefault "number" Decode.string "")
        |> andMap (fieldDefault "larvaeCount" Decode.int 24)
        |> andMap (fieldDefault "nfcTagId" Decode.string "")
        |> andMap (fieldDefault "nfcLink" Decode.string "")


breedingFrameEncoder : BreedingFrame -> Encode.Value
breedingFrameEncoder frame =
    Encode.object
        [ ( "id", Encode.string frame.id )
        , ( "number", Encode.string frame.number )
        , ( "larvaeCount", Encode.int frame.larvaeCount )
        , ( "nfcTagId", Encode.string frame.nfcTagId )
        , ( "nfcLink", Encode.string frame.nfcLink )
        ]


dataDecoder : Decode.Decoder QueenRearingData
dataDecoder =
    Decode.map5 QueenRearingData
        (fieldDefault "breederQueens" (Decode.list breederQueenDecoder) [])
        (fieldDefault "starterColonies" (Decode.list colonyDecoder) [])
        (fieldDefault "finisherColonies" (Decode.list colonyDecoder) [])
        (fieldDefault "breedingFrames" (Decode.list breedingFrameDecoder) [])
        (fieldDefault "rearingBatches" (Decode.list batchDecoder) [])


hiveNumberDecoder : Decode.Decoder Int
hiveNumberDecoder =
    Decode.oneOf
        [ Decode.int
        , Decode.string |> Decode.map (String.toInt >> Maybe.withDefault 0)
        ]


batchDecoder : Decode.Decoder RepeatingBatch
batchDecoder =
    Decode.succeed RepeatingBatch
        |> andMap (fieldDefault "id" Decode.string "")
        |> andMap (fieldDefault "number" Decode.string "")
        |> andMap (fieldDefault "status" Decode.string "ZAPLANOWANA" |> Decode.map decodeStatus)
        |> andMap (fieldDefault "breederQueenId" Decode.string "")
        |> andMap (optionalField "breedingFrameId" Decode.string)
        |> andMap (optionalField "starterColonyId" Decode.string)
        |> andMap (optionalField "finisherColonyId" Decode.string)
        |> andMap (fieldDefault "graftCount" Decode.int 24)
        |> andMap (optionalField "acceptedCount" Decode.int)
        |> andMap (optionalField "emergedCount" Decode.int)
        |> andMap (optionalField "incubatorBar" Decode.string)
        |> andMap (fieldDefault "graftedAt" Decode.string "")
        |> andMap (fieldDefault "timeZone" Decode.string "UTC")
        |> andMap (fieldDefault "starterDurationDays" Decode.int 1)
        |> andMap (fieldDefault "isolationDay" Decode.int 10)
        |> andMap (fieldDefault "emergenceDay" Decode.int 12)
        |> andMap (optionalField "starterTransferAt" Decode.string)
        |> andMap (optionalField "isolationAt" Decode.string)
        |> andMap (optionalField "emergenceAt" Decode.string)
        |> andMap (optionalField "deadlineEpoch" Decode.int)
        |> andMap (optionalField "trelloCardId" Decode.string)
        |> andMap (optionalField "trelloCardUrl" Decode.string)
        |> andMap (optionalField "trelloListId" Decode.string)
        |> andMap (fieldDefault "notes" Decode.string "")
        |> andMap (fieldDefault "combinedFrom" (Decode.list combineRefDecoder) [])
        |> andMap (optionalField "combinedInto" combineRefDecoder)


combineRefDecoder : Decode.Decoder CombineRef
combineRefDecoder =
    Decode.map2 CombineRef
        (fieldDefault "batchId" Decode.string "")
        (fieldDefault "batchNumber" Decode.string "")


combineRefEncoder : CombineRef -> Encode.Value
combineRefEncoder ref =
    Encode.object
        [ ( "batchId", Encode.string ref.batchId )
        , ( "batchNumber", Encode.string ref.batchNumber )
        ]


batchEncoder : RepeatingBatch -> Encode.Value
batchEncoder batch =
    Encode.object
        [ ( "id", Encode.string batch.id )
        , ( "number", Encode.string batch.number )
        , ( "status", Encode.string (encodeStatus batch.status) )
        , ( "breederQueenId", Encode.string batch.breederQueenId )
        , ( "breedingFrameId", maybeString batch.breedingFrameId )
        , ( "starterColonyId", maybeString batch.starterColonyId )
        , ( "finisherColonyId", maybeString batch.finisherColonyId )
        , ( "graftCount", Encode.int batch.graftCount )
        , ( "acceptedCount", maybeInt batch.acceptedCount )
        , ( "emergedCount", maybeInt batch.emergedCount )
        , ( "incubatorBar", maybeString batch.incubatorBar )
        , ( "graftedAt", Encode.string batch.graftedAt )
        , ( "timeZone", Encode.string batch.timeZone )
        , ( "starterDurationDays", Encode.int batch.starterDurationDays )
        , ( "isolationDay", Encode.int batch.isolationDay )
        , ( "emergenceDay", Encode.int batch.emergenceDay )
        , ( "starterTransferAt", maybeString batch.starterTransferAt )
        , ( "isolationAt", maybeString batch.isolationAt )
        , ( "emergenceAt", maybeString batch.emergenceAt )
        , ( "deadlineEpoch", maybeInt batch.deadlineEpoch )
        , ( "trelloCardId", maybeString batch.trelloCardId )
        , ( "trelloCardUrl", maybeString batch.trelloCardUrl )
        , ( "trelloListId", maybeString batch.trelloListId )
        , ( "notes", Encode.string batch.notes )
        , ( "combinedFrom", Encode.list combineRefEncoder batch.combinedFrom )
        , ( "combinedInto", Maybe.withDefault Encode.null (Maybe.map combineRefEncoder batch.combinedInto) )
        ]


fieldDefault : String -> Decode.Decoder a -> a -> Decode.Decoder a
fieldDefault name decoder fallback =
    Decode.oneOf [ Decode.field name decoder, Decode.succeed fallback ]


optionalField : String -> Decode.Decoder a -> Decode.Decoder (Maybe a)
optionalField name decoder =
    Decode.oneOf [ Decode.field name (Decode.nullable decoder), Decode.succeed Nothing ]


maybeString : Maybe String -> Encode.Value
maybeString value =
    Maybe.withDefault Encode.null (Maybe.map Encode.string value)


maybeInt : Maybe Int -> Encode.Value
maybeInt value =
    Maybe.withDefault Encode.null (Maybe.map Encode.int value)


decodeStatus : String -> Schedule.BatchStatus
decodeStatus value =
    case value of
        "W_STARTERZE" ->
            Schedule.InStarter

        "W_FINISHERZE" ->
            Schedule.InFinisher

        "W_CIEPLARCE" ->
            Schedule.InIncubator

        "ZAKONCZONA" ->
            Schedule.Completed

        _ ->
            Schedule.Planned


encodeStatus : Schedule.BatchStatus -> String
encodeStatus status =
    case status of
        Schedule.Planned ->
            "ZAPLANOWANA"

        Schedule.InStarter ->
            "W_STARTERZE"

        Schedule.InFinisher ->
            "W_FINISHERZE"

        Schedule.InIncubator ->
            "W_CIEPLARCE"

        Schedule.Completed ->
            "ZAKONCZONA"


trelloResourceAssignmentEncoder : Trello.TrelloResourceAssignment -> Encode.Value
trelloResourceAssignmentEncoder assignment =
    Encode.object
        [ ( "colonyId", Encode.string assignment.colonyId )
        , ( "colonyName", Encode.string assignment.colonyName )
        , ( "hiveNumber", Encode.int assignment.hiveNumber )
        , ( "startDate", Encode.string assignment.startDate )
        , ( "endDate", Encode.string assignment.endDate )
        , ( "conflictStatus", Encode.string assignment.conflictStatus )
        , ( "conflictBatchNumbers", Encode.list Encode.string assignment.conflictBatchNumbers )
        , ( "handoverBatchNumbers", Encode.list Encode.string assignment.handoverBatchNumbers )
        ]


trelloBatchExportEncoder : Trello.TrelloBatchExport -> Encode.Value
trelloBatchExportEncoder exportData =
    Encode.object
        [ ( "batchId", Encode.string exportData.batchId )
        , ( "batchNumber", Encode.string exportData.batchNumber )
        , ( "status", Encode.string exportData.status )
        , ( "graftedAt", Encode.string exportData.graftedAt )
        , ( "starterTransferAt", maybeString exportData.starterTransferAt )
        , ( "isolationAt", maybeString exportData.isolationAt )
        , ( "emergenceAt", maybeString exportData.emergenceAt )
        , ( "starter", Maybe.withDefault Encode.null (Maybe.map trelloResourceAssignmentEncoder exportData.starter) )
        , ( "finisher", Maybe.withDefault Encode.null (Maybe.map trelloResourceAssignmentEncoder exportData.finisher) )
        , ( "labels", Encode.list Encode.string exportData.labels )
        , ( "description", Encode.string exportData.description )
        ]


trelloChecklistItemEncoder : Trello.TrelloChecklistItem -> Encode.Value
trelloChecklistItemEncoder item =
    Encode.object
        [ ( "name", Encode.string item.name )
        , ( "checked", Encode.bool item.checked )
        ]


trelloLabelSpecEncoder : Trello.TrelloLabelSpec -> Encode.Value
trelloLabelSpecEncoder labelSpec =
    Encode.object
        [ ( "name", Encode.string labelSpec.name )
        , ( "color", Encode.string labelSpec.color )
        ]


trelloCardPayloadEncoder : Trello.TrelloCardPayload -> Encode.Value
trelloCardPayloadEncoder payload =
    Encode.object
        [ ( "batchId", Encode.string payload.batchId )
        , ( "name", Encode.string payload.name )
        , ( "description", Encode.string payload.description )
        , ( "due", maybeString payload.due )
        , ( "labels", Encode.list trelloLabelSpecEncoder payload.labels )
        , ( "checklistName", Encode.string payload.checklistName )
        , ( "checklistItems", Encode.list trelloChecklistItemEncoder payload.checklistItems )
        , ( "targetListId", Encode.string payload.targetListId )
        ]

