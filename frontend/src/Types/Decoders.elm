module Types.Decoders exposing (..)

import Json.Decode as Decode
import Json.Encode as Encode
import ApiaryMap
import Dict
import PublicProfile
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Ulik exposing (..)
import Types.User exposing (..)
import Varroa.Thresholds as VarroaThresholds

andMap : Decode.Decoder a -> Decode.Decoder (a -> b) -> Decode.Decoder b
andMap decoder functionDecoder =
    Decode.map2 (\f a -> f a) functionDecoder decoder

decodeKorpus : Decode.Decoder Korpus
decodeKorpus =
    Decode.succeed Korpus
        |> andMap (Decode.field "id" (Decode.oneOf [ Decode.string, Decode.succeed "1" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "1")))
        |> andMap (Decode.field "hasQueen" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ] |> Decode.nullable |> Decode.map (Maybe.withDefault False)))
        |> andMap (Decode.field "hasExcluderAbove" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ] |> Decode.nullable |> Decode.map (Maybe.withDefault False)))
        |> andMap (Decode.field "hasFoilAbove" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ] |> Decode.nullable |> Decode.map (Maybe.withDefault False)))
        |> andMap (Decode.field "hasOpenEntrance" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ] |> Decode.nullable |> Decode.map (Maybe.withDefault False)))

encodeKorpus : Korpus -> Encode.Value
encodeKorpus k =
    Encode.object
        [ ("id", Encode.string k.id)
        , ("hasQueen", Encode.bool k.hasQueen)
        , ("hasExcluderAbove", Encode.bool k.hasExcluderAbove)
        , ("hasFoilAbove", Encode.bool k.hasFoilAbove)
        , ("hasOpenEntrance", Encode.bool k.hasOpenEntrance)
        ]

encodeKorpusy : List Korpus -> Encode.Value
encodeKorpusy ks =
    Encode.list encodeKorpus ks

decodeQueen : Decode.Decoder Queen
decodeQueen =
    Decode.map4 Queen
        (Decode.field "hasOpalit"
            (Decode.oneOf
                [ Decode.bool
                , Decode.string |> Decode.map (\s -> String.toLower s == "true")
                , Decode.int |> Decode.map (\i -> i /= 0)
                ]
                |> Decode.nullable
                |> Decode.map (Maybe.withDefault False)
            )
        )
        (Decode.field "color" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        (Decode.field "number" (Decode.oneOf [ Decode.string, Decode.int |> Decode.map String.fromInt, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        (Decode.oneOf [ Decode.field "breedLine" Decode.string, Decode.succeed "" ])

decodeUlikQueen : Decode.Decoder UlikQueen
decodeUlikQueen =
    Decode.map4 UlikQueen
        (Decode.field "breedLine" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        (Decode.field "hasOpalit"
            (Decode.oneOf
                [ Decode.bool
                , Decode.string |> Decode.map (\s -> String.toLower s == "true")
                , Decode.int |> Decode.map (\i -> i /= 0)
                ]
                |> Decode.nullable
                |> Decode.map (Maybe.withDefault False)
            )
        )
        (Decode.field "color" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        (Decode.field "number" (Decode.oneOf [ Decode.string, Decode.int |> Decode.map String.fromInt, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))

decodeIntField : String -> Int -> Decode.Decoder Int
decodeIntField fieldName defaultVal =
    Decode.field fieldName
        (Decode.oneOf
            [ Decode.int
            , Decode.string
                |> Decode.andThen
                    (\s ->
                        case String.toInt s of
                            Just i ->
                                Decode.succeed i

                            Nothing ->
                                Decode.fail "not an int"
                    )
            ]
        )
        |> Decode.maybe
        |> Decode.map (Maybe.withDefault defaultVal)

decodeBoolField : String -> Bool -> Decode.Decoder Bool
decodeBoolField fieldName defaultVal =
    Decode.field fieldName
        (Decode.oneOf
            [ Decode.bool
            , Decode.string |> Decode.map (\s -> String.toLower s == "true")
            , Decode.int |> Decode.map (\i -> i /= 0)
            ]
        )
        |> Decode.maybe
        |> Decode.map (Maybe.withDefault defaultVal)

decodeHives : Decode.Decoder (List Hive)
decodeHives =
    Decode.list
        (Decode.succeed Hive
            |> andMap (Decode.field "id" Decode.string)
            |> andMap (Decode.maybe (Decode.field "apiaryId" Decode.string) |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "name" Decode.string)
            |> andMap (Decode.field "hiveType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "korpusowy"))
            |> andMap (Decode.field "frameType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "Wielkopolska"))
            |> andMap (Decode.field "broodFrameType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "Wielkopolska"))
            |> andMap (decodeIntField "broodFrameCount" 10)
            |> andMap (decodeIntField "maxBroodFrames" 24)
            |> andMap (decodeBoolField "hasSuper" False)
            |> andMap (Decode.field "superFrameType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "Wielkopolska 1/2"))
            |> andMap (decodeIntField "superCount" 1)
            |> andMap (decodeIntField "superFrameCount" 10)
            |> andMap (decodeIntField "maxSuperFrames" 18)
            |> andMap (Decode.oneOf [ Decode.field "nfcLink" Decode.string, Decode.field "nfcTagId" Decode.string ] |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "queen" decodeQueen |> Decode.maybe |> Decode.map (Maybe.withDefault { hasOpalit = False, color = "", number = "", breedLine = "" }))
            |> andMap (Decode.field "pollenTrap" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "brak"))
            |> andMap (Decode.field "pollenTrapSince" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "lastPollenCollectionDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (decodeIntField "order" 0)
            |> andMap (Decode.field "korpusy" (Decode.list decodeKorpus) |> Decode.maybe |> Decode.map (Maybe.withDefault [ { id = "1", hasQueen = False, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]))
            |> andMap (decodeBoolField "usesWorkFrame" False)
            |> andMap (Decode.field "workFrameEnabledAt" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (decodeIntField "lastWorkFrameSection" 0)
            |> andMap (Decode.field "lastWorkFrameCutDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (decodeBoolField "breedingEvaluationEnabled" False)
            |> andMap (decodeBoolField "varroaMonitoringEnabled" False)
            |> andMap (decodeBoolField "isActive" True)
        )

decodeUlikHistoryEntry : Decode.Decoder UlikHistoryEntry
decodeUlikHistoryEntry =
    Decode.succeed UlikHistoryEntry
        |> andMap (Decode.field "timestamp" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "prevState" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "state" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "description" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "breedLine" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "expectedHatchDate" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "expectedMatingDate" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "hasOpalit" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ] |> Decode.nullable |> Decode.map (Maybe.withDefault False)))
        |> andMap (Decode.field "color" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
        |> andMap (Decode.field "number" (Decode.oneOf [ Decode.string, Decode.succeed "" ] |> Decode.nullable |> Decode.map (Maybe.withDefault "")))


decodeChamber : Decode.Decoder Chamber
decodeChamber =
    Decode.succeed Chamber
        |> andMap (Decode.field "id" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        |> andMap (Decode.field "label" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        |> andMap (Decode.field "state" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "bezmatek"))
        |> andMap (Decode.field "queen" decodeUlikQueen |> Decode.maybe |> Decode.map (Maybe.withDefault { breedLine = "", hasOpalit = False, color = "", number = "" }))
        |> andMap (Decode.field "expectedHatchDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        |> andMap (Decode.field "expectedMatingDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        |> andMap (Decode.field "history" (Decode.list decodeUlikHistoryEntry) |> Decode.maybe |> Decode.map (Maybe.withDefault []))

decodeUlikType : Decode.Decoder Types.Core.UlikType
decodeUlikType =
    Decode.succeed Types.Core.UlikType
        |> andMap (Decode.field "name" Decode.string)
        |> andMap (Decode.field "chambers" Decode.int)

decodeOptionalDate : String -> Decode.Decoder (Maybe String)
decodeOptionalDate fieldName =
    Decode.field fieldName (Decode.nullable Decode.string)
        |> Decode.maybe
        |> Decode.map (Maybe.andThen identity)
        |> Decode.map
            (\maybeStr ->
                case maybeStr of
                    Just "" ->
                        Nothing

                    other ->
                        other
            )


decodeUliki : Decode.Decoder (List UlikWeselny)
decodeUliki =
    Decode.list
        (Decode.succeed UlikWeselny
            |> andMap (Decode.field "id" Decode.string)
            |> andMap (Decode.maybe (Decode.field "apiaryId" Decode.string) |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "name" Decode.string)
            |> andMap (Decode.field "hiveType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "Mini plus"))
            |> andMap (Decode.field "hasQueen" Decode.bool |> Decode.maybe |> Decode.map (Maybe.withDefault False))
            |> andMap (Decode.field "queen" decodeUlikQueen |> Decode.maybe |> Decode.map (Maybe.withDefault { breedLine = "", hasOpalit = False, color = "", number = "" }))
            |> andMap (Decode.field "state" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "bezmatek"))
            |> andMap (Decode.field "expectedHatchDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "expectedMatingDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (decodeOptionalDate "queenIntroducedAt")
            |> andMap (Decode.oneOf [ Decode.field "nfcLink" Decode.string, Decode.field "nfcTagId" Decode.string ] |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "order" Decode.int |> Decode.maybe |> Decode.map (Maybe.withDefault 0))
            |> andMap (Decode.field "history" (Decode.list decodeUlikHistoryEntry) |> Decode.maybe |> Decode.map (Maybe.withDefault []))
            |> andMap (Decode.field "chambers" (Decode.list decodeChamber))
            |> andMap (Decode.field "chambersCount" Decode.int)
        )

decodeApiaries : Decode.Decoder (List Apiary)
decodeApiaries =
    Decode.list
        (Decode.succeed Apiary
            |> andMap (Decode.field "id" Decode.string)
            |> andMap (Decode.field "name" Decode.string)
            |> andMap (Decode.field "apiaryType" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "towarowe"))
            |> andMap (Decode.field "adminId" Decode.string)
            |> andMap (Decode.field "nfcLink" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            |> andMap (Decode.field "order" Decode.int |> Decode.maybe |> Decode.map (Maybe.withDefault 0))
            |> andMap (decodeIntField "hiveCount" 0)
            |> andMap (decodeIntField "ulikCount" 0)
            |> andMap (decodeIntMap "ulikStateCounts")
            |> andMap (decodeIntMap "frameTypeCounts")
            |> andMap (Decode.field "uliki" decodeUliki |> Decode.maybe |> Decode.map (Maybe.withDefault []))
            |> andMap (Decode.field "hives" decodeHives |> Decode.maybe |> Decode.map (Maybe.withDefault []))
            |> andMap (Decode.field "varroaMonitoringMethod" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault "osyp") |> Decode.map (\method -> if method == "na100pszczol" then "na100pszczol" else "osyp"))
            |> andMap (decodeIntField "pollenBottomTrapIntervalDays" 2 |> Decode.map (\days -> if days >= 1 then days else 2))
            |> andMap (decodeIntField "pollenTopTrapIntervalDays" 7 |> Decode.map (\days -> if days >= 1 then days else 7))
            |> andMap (Decode.field "pollenTrappingEnabled" Decode.bool |> Decode.maybe |> Decode.map (Maybe.withDefault False))
        )


decodeIntMap : String -> Decode.Decoder (Dict.Dict String Int)
decodeIntMap fieldName =
    Decode.field fieldName (Decode.dict Decode.int)
        |> Decode.maybe
        |> Decode.map (Maybe.withDefault Dict.empty)

decodeNotes : Decode.Decoder (List Note)
decodeNotes =
    Decode.list
        (Decode.map8
            (\id text authorId authorEmail timestamp timestampEpoch timestampDate tags ->
                \stripsRemoved stripsRemovedDate ->
                    { id = id
                    , text = text
                    , authorId = authorId
                    , authorEmail = authorEmail
                    , timestamp = timestamp
                    , timestampEpoch = timestampEpoch
                    , timestampDate = timestampDate
                    , tags = tags
                    , stripsRemoved = stripsRemoved
                    , stripsRemovedDate = stripsRemovedDate
                    }
            )
            (Decode.field "id" Decode.string)
            (Decode.field "text" Decode.string)
            (Decode.field "authorId" Decode.string)
            (Decode.field "authorEmail" Decode.string)
            (Decode.field "timestamp" Decode.string)
            (Decode.oneOf [ Decode.field "timestampEpoch" Decode.int, Decode.field "rawTimestamp" Decode.int, Decode.succeed 0 ])
            (Decode.field "timestampDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
            (Decode.field "tags" (Decode.list Decode.string) |> Decode.maybe |> Decode.map (Maybe.withDefault []))
            |> Decode.andThen
                (\makeNote ->
                    Decode.map2 makeNote
                        (Decode.field "stripsRemoved" Decode.bool |> Decode.maybe |> Decode.map (Maybe.withDefault False))
                        (Decode.field "stripsRemovedDate" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
                )
        )


decodeNotesEnvelope : Decode.Decoder { apiaryId : String, hiveId : String, notes : List Note }
decodeNotesEnvelope =
    Decode.map3 (\apiaryId hiveId notes -> { apiaryId = apiaryId, hiveId = hiveId, notes = notes })
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "hiveId" Decode.string)
        (Decode.field "notes" decodeNotes)


decodeHiveSpecialNotesPayload : Decode.Value -> Result String { hiveId : String, kind : String, notes : List Note, error : Maybe String }
decodeHiveSpecialNotesPayload value =
    let
        decoder =
            Decode.map4 (\hiveId kind notes error -> { hiveId = hiveId, kind = kind, notes = notes, error = error })
                (Decode.field "hiveId" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
                (Decode.field "kind" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
                (Decode.field "notes" decodeNotes |> Decode.maybe |> Decode.map (Maybe.withDefault []))
                (Decode.field "error" (Decode.nullable Decode.string) |> Decode.maybe |> Decode.map (Maybe.andThen identity))
    in
    Decode.decodeValue decoder value |> Result.mapError Decode.errorToString


decodeVarroaMeasurementsPayload : Decode.Decoder { apiaryId : String, hives : List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float, method : String } }, ignoredCount : Int }
decodeVarroaMeasurementsPayload =
    let
        measurementDecoder =
            Decode.map3 (\date result method -> { date = date, result = result, method = method })
                (Decode.field "date" Decode.string)
                (Decode.field "result" Decode.float)
                (Decode.oneOf [ Decode.field "method" (Decode.string |> Decode.nullable |> Decode.map (Maybe.withDefault "")), Decode.succeed "" ])

        hiveDecoder =
            Decode.map3 (\hiveId hiveName measurements -> { hiveId = hiveId, hiveName = hiveName, measurements = measurements })
                (Decode.field "hiveId" Decode.string)
                (Decode.field "hiveName" (Decode.string |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
                (Decode.field "measurements" (Decode.list measurementDecoder))
    in
    Decode.map3 (\apiaryId hives ignoredCount -> { apiaryId = apiaryId, hives = hives, ignoredCount = ignoredCount })
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "hives" (Decode.list hiveDecoder))
        (Decode.field "ignoredCount" (Decode.int |> Decode.nullable |> Decode.map (Maybe.withDefault 0)))

decodeVarroaTreatmentsPayload : Decode.Decoder { apiaryId : String, hives : List { hiveId : String, notes : List Note } }
decodeVarroaTreatmentsPayload =
    let
        hiveDecoder =
            Decode.map2 (\hiveId notes -> { hiveId = hiveId, notes = notes })
                (Decode.field "hiveId" Decode.string)
                (Decode.field "notes" decodeNotes)
    in
    Decode.map2 (\apiaryId hives -> { apiaryId = apiaryId, hives = hives })
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "hives" (Decode.list hiveDecoder))


decodePollenCollectionsPayload : Decode.Decoder { apiaryId : String, hives : List { hiveId : String, hiveName : String, entries : List { date : String, grams : Float } }, ignoredCount : Int }
decodePollenCollectionsPayload =
    let
        entryDecoder =
            Decode.map2 (\date grams -> { date = date, grams = grams })
                (Decode.field "date" Decode.string)
                (Decode.field "grams" Decode.float)

        hiveDecoder =
            Decode.map3 (\hiveId hiveName entries -> { hiveId = hiveId, hiveName = hiveName, entries = entries })
                (Decode.field "hiveId" Decode.string)
                (Decode.field "hiveName" (Decode.string |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
                (Decode.field "entries" (Decode.list entryDecoder))
    in
    Decode.map3 (\apiaryId hives ignoredCount -> { apiaryId = apiaryId, hives = hives, ignoredCount = ignoredCount })
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "hives" (Decode.list hiveDecoder))
        (Decode.field "ignoredCount" (Decode.int |> Decode.nullable |> Decode.map (Maybe.withDefault 0)))


decodeHarvestCollectionsPayload : Decode.Decoder { apiaryId : String, hives : List { hiveId : String, hiveName : String, entries : List { date : String, frames : Int } }, ignoredCount : Int }
decodeHarvestCollectionsPayload =
    let
        entryDecoder =
            Decode.map2 (\date frames -> { date = date, frames = frames })
                (Decode.field "date" Decode.string)
                (Decode.field "frames" Decode.int)

        hiveDecoder =
            Decode.map3 (\hiveId hiveName entries -> { hiveId = hiveId, hiveName = hiveName, entries = entries })
                (Decode.field "hiveId" Decode.string)
                (Decode.field "hiveName" (Decode.string |> Decode.nullable |> Decode.map (Maybe.withDefault "")))
                (Decode.field "entries" (Decode.list entryDecoder))
    in
    Decode.map3 (\apiaryId hives ignoredCount -> { apiaryId = apiaryId, hives = hives, ignoredCount = ignoredCount })
        (Decode.field "apiaryId" Decode.string)
        (Decode.field "hives" (Decode.list hiveDecoder))
        (Decode.field "ignoredCount" (Decode.int |> Decode.nullable |> Decode.map (Maybe.withDefault 0)))


decodeUserSettings : Decode.Decoder UserSettings
decodeUserSettings =
    Decode.succeed UserSettings
        |> andMap (Decode.field "frameTypes" (Decode.list Decode.string))
        |> andMap (optionalSetting "ulikTypes" (Decode.list decodeUlikType) [ { name = "Mini plus", chambers = 1 }, { name = "Odkład wielkopolski", chambers = 1 }, { name = "Apidea", chambers = 1 } ])
        |> andMap (optionalSetting "breedLines" (Decode.list Decode.string) [ "car. Galicja", "cau. M", "cau. KP", "cau. Woźnica", "car. Słowenka" ])
        |> andMap (optionalSetting "darkMode" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "hatchingToMatingDays" Decode.int 12)
        |> andMap (optionalSetting "maxUlikHistoryLimit" Decode.int 40)
        |> andMap (optionalSetting "enableTrutowiska" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) True)
        |> andMap (optionalSetting "enablePasieczyskaTowarowe" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) True)
        |> andMap (optionalSetting "enableQueenRearing" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "enableBreedingEvaluation" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "enableFeedingWintering" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "defaultGraftCount" Decode.int 24)
        |> andMap (optionalSetting "starterDurationDays" Decode.int 1)
        |> andMap (optionalSetting "isolationDay" Decode.int 10)
        |> andMap (optionalSetting "emergenceDay" Decode.int 12)
        |> andMap (optionalSetting "language" (Decode.string |> Decode.map languageFromString) PL)
        |> andMap (optionalSetting "trelloApiKey" Decode.string "")
        |> andMap (optionalSetting "trelloToken" Decode.string "")
        |> andMap (optionalSetting "trelloBoardUrl" Decode.string "")
        |> andMap (optionalSetting "trelloBoardId" Decode.string "")
        |> andMap (optionalSetting "trelloListId" Decode.string "")
        |> andMap (optionalSetting "trelloListStarterId" Decode.string "")
        |> andMap (optionalSetting "trelloListFinisherId" Decode.string "")
        |> andMap (optionalSetting "trelloListIncubatorId" Decode.string "")
        |> andMap (optionalSetting "trelloListCompletedId" Decode.string "")
        |> andMap (optionalSetting "enableVarroaMonitoring" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "enablePollenTrapping" (Decode.oneOf [ Decode.bool, Decode.string |> Decode.map (\s -> String.toLower s == "true") ]) False)
        |> andMap (optionalSetting "varroaThresholds" (Decode.map VarroaThresholds.decode Decode.value) VarroaThresholds.defaults)

optionalSetting : String -> Decode.Decoder a -> a -> Decode.Decoder a
optionalSetting name decoder fallback =
    Decode.oneOf [ Decode.field name decoder, Decode.succeed fallback ]


type alias OrderDrop =
    { collection : OrderCollection
    , apiaryId : String
    , draggedId : String
    , targetId : String
    , after : Bool
    }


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


decodeAccountDeletionResult : Decode.Value -> Result String String
decodeAccountDeletionResult value =
    case Decode.decodeValue (Decode.field "success" Decode.bool) value of
        Ok True ->
            Ok "success"

        _ ->
            Decode.decodeValue (Decode.field "error" Decode.string) value |> Result.mapError Decode.errorToString |> Result.andThen Err


decodePublicProfilePayload : Decode.Value -> Result String (Maybe PublicProfile)
decodePublicProfilePayload value =
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok error ->
            Err error

        Err _ ->
            Decode.decodeValue (Decode.field "profile" (Decode.nullable PublicProfile.decodeProfile)) value |> Result.mapError Decode.errorToString


decodePublicDirectoryPayload : Decode.Value -> Result String (List PublicProfile)
decodePublicDirectoryPayload value =
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok error ->
            Err error

        Err _ ->
            Decode.decodeValue (Decode.field "profiles" (Decode.list PublicProfile.decodeProfile)) value |> Result.mapError Decode.errorToString


decodeApiaryMapLocationsPayload : Decode.Value -> Result String ApiaryMapSnapshot
decodeApiaryMapLocationsPayload value =
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok error ->
            Err error

        Err _ ->
            Decode.decodeValue ApiaryMap.decodeSnapshot value |> Result.mapError Decode.errorToString


decodePublicProfilePhotoPayload : Decode.Value -> Result String String
decodePublicProfilePhotoPayload value =
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok error ->
            Err error

        Err _ ->
            Decode.decodeValue (Decode.field "dataUrl" Decode.string) value |> Result.mapError Decode.errorToString


decodeTrelloNamedItemsPayload : String -> Decode.Value -> Result String (List { id : String, name : String })
decodeTrelloNamedItemsPayload fieldName value =
    let
        itemDecoder =
            Decode.map2 (\id name -> { id = id, name = name })
                (Decode.field "id" Decode.string)
                (Decode.field "name" Decode.string)
    in
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok err ->
            Err err

        Err _ ->
            Decode.decodeValue (Decode.field fieldName (Decode.list itemDecoder)) value
                |> Result.mapError Decode.errorToString


decodeTrelloExportResultPayload : Decode.Value -> Result String { batchId : String, cardId : String, cardUrl : String, listId : String }
decodeTrelloExportResultPayload value =
    let
        resDecoder =
            Decode.map4 (\batchId cardId cardUrl listId -> { batchId = batchId, cardId = cardId, cardUrl = cardUrl, listId = listId })
                (Decode.field "batchId" Decode.string)
                (Decode.field "cardId" Decode.string)
                (Decode.field "cardUrl" Decode.string)
                (Decode.field "listId" Decode.string)
    in
    case Decode.decodeValue (Decode.field "error" Decode.string) value of
        Ok err ->
            Err err

        Err _ ->
            Decode.decodeValue resDecoder value
                |> Result.mapError Decode.errorToString
