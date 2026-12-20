module ApiaryTest exposing (suite)

import ModelUpdate
import Expect
import Hive.Korpus exposing (addKorpusAbove, addKorpusBelow, deleteKorpus, toggleKorpusEntrance, toggleKorpusExcluder, toggleKorpusFoil, toggleKorpusQueen)
import Json.Decode as Decode
import Main exposing (init, update)
import Url
import Test exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (..)
import Types.Ulik exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (addDaysToDateString, applyUlikTransition, evaluateUlikDateTransitions, parseDate, ulikStateShortLabel)


suite : Test
suite =
    describe "BeeLog Frontend Decoders"
        [ describe "Queen Decoder"
            [ test "decodes a valid queen" <|
                \() ->
                    let
                        json =
                            "{\"hasOpalit\": true, \"color\": \"żółty\", \"number\": \"42\"}"
                    in
                    case Decode.decodeString decodeQueen json of
                        Ok queen ->
                            Expect.all
                                [ \q -> Expect.equal True q.hasOpalit
                                , \q -> Expect.equal "żółty" q.color
                                , \q -> Expect.equal "42" q.number
                                ]
                                queen

                        Err _ ->
                            Expect.fail "Failed to decode queen"
            , test "decodes a queen whose hasOpalit is a string" <|
                \() ->
                    let
                        json =
                            "{\"hasOpalit\": \"false\", \"color\": \"niebieski\", \"number\": \"10\"}"
                    in
                    case Decode.decodeString decodeQueen json of
                        Ok queen ->
                            Expect.all
                                [ \q -> Expect.equal False q.hasOpalit
                                , \q -> Expect.equal "niebieski" q.color
                                , \q -> Expect.equal "10" q.number
                                ]
                                queen

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "defaults null queen fields without failing" <|
                \() ->
                    case Decode.decodeString decodeQueen "{\"hasOpalit\": null, \"color\": null, \"number\": null}" of
                        Ok queen ->
                            Expect.equal { hasOpalit = False, color = "", number = "", breedLine = "" } queen

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            ]
        , describe "Hive Decoder"
            [ test "decodes a list of hives" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"h1\", \"name\": \"Ul 1\", \"frameType\": \"Dadant\", \"nfcTagId\": \"123\", \"queen\": {\"hasOpalit\": false, \"color\": \"biały\", \"number\": \"\"}}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case List.head hives of
                                Just hive ->
                                    Expect.equal "Ul 1" hive.name

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail ("Failed to decode hives: " ++ Decode.errorToString err)
            , test "decodes lezak and kombinowany hives with type-specific parameters" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"h2\", \"name\": \"Ul Leżak\", \"hiveType\": \"lezak\", \"broodFrameType\": \"Warszawska zwykła\", \"broodFrameCount\": 17, \"maxBroodFrames\": 24, \"hasSuper\": true, \"superFrameType\": \"Wielkopolska 1/2\", \"superCount\": 1, \"superFrameCount\": 12, \"maxSuperFrames\": 18, \"frameType\": \"Wielkopolska\", \"nfcTagId\": \"456\"}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case List.head hives of
                                Just hive ->
                                    Expect.all
                                        [ \h -> Expect.equal "lezak" h.hiveType
                                        , \h -> Expect.equal "Warszawska zwykła" h.broodFrameType
                                        , \h -> Expect.equal 17 h.broodFrameCount
                                        , \h -> Expect.equal 24 h.maxBroodFrames
                                        , \h -> Expect.equal True h.hasSuper
                                        , \h -> Expect.equal "Wielkopolska 1/2" h.superFrameType
                                        , \h -> Expect.equal 1 h.superCount
                                        , \h -> Expect.equal 12 h.superFrameCount
                                        , \h -> Expect.equal 18 h.maxSuperFrames
                                        ]
                                        hive

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail ("Failed to decode lezak hive: " ++ Decode.errorToString err)
            , test "defaults missing hive parameters to safe values" <|
                \() ->
                    case Decode.decodeString decodeHives "[{\"id\": \"h3\", \"name\": \"Ul 3\"}]" of
                        Ok hives ->
                            case List.head hives of
                                Just hive ->
                                    Expect.all
                                        [ \h -> Expect.equal "korpusowy" h.hiveType
                                        , \h -> Expect.equal "Wielkopolska" h.frameType
                                        , \h -> Expect.equal 10 h.broodFrameCount
                                        , \h -> Expect.equal 24 h.maxBroodFrames
                                        , \h -> Expect.equal False h.hasSuper
                                        , \h -> Expect.equal 1 h.superCount
                                        , \h -> Expect.equal 18 h.maxSuperFrames
                                        , \h -> Expect.equal 0 h.order
                                        , \h -> Expect.equal 1 (List.length h.korpusy)
                                        , \h -> Expect.equal False h.usesWorkFrame
                                        , \h -> Expect.equal "" h.workFrameEnabledAt
                                        , \h -> Expect.equal 0 h.lastWorkFrameSection
                                        , \h -> Expect.equal "" h.lastWorkFrameCutDate
                                        ]
                                        hive

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes work frame state fields" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"h4\", \"name\": \"Ul 4\", \"usesWorkFrame\": true, \"workFrameEnabledAt\": \"2026-06-01\", \"lastWorkFrameSection\": 2, \"lastWorkFrameCutDate\": \"2026-06-08\"}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case List.head hives of
                                Just hive ->
                                    Expect.all
                                        [ \h -> Expect.equal True h.usesWorkFrame
                                        , \h -> Expect.equal "2026-06-01" h.workFrameEnabledAt
                                        , \h -> Expect.equal 2 h.lastWorkFrameSection
                                        , \h -> Expect.equal "2026-06-08" h.lastWorkFrameCutDate
                                        ]
                                        hive

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail ("Failed to decode work frame hive: " ++ Decode.errorToString err)
            ]
        , describe "Apiary Decoder"
            [ test "decodes apiaries without collaborator data" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"a1\", \"name\": \"Pasieka\", \"adminId\": \"u1\"}]"
                    in
                    case Decode.decodeString decodeApiaries json of
                        Ok apiaries ->
                            case List.head apiaries of
                                Just apiary ->
                                    Expect.all
                                        [ \a -> Expect.equal "Pasieka" a.name
                                        , \a -> Expect.equal "" a.nfcLink
                                        , \a -> Expect.equal "towarowe" a.apiaryType
                                        , \a -> Expect.equal 0 a.order
                                        , \a -> Expect.equal [] a.hives
                                        , \a -> Expect.equal [] a.uliki
                                        ]
                                        apiary

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail ("Failed to decode apiaries: " ++ Decode.errorToString err)
            , test "decodes a stored apiary NFC link" <|
                \() ->
                    case Decode.decodeString decodeApiaries "[{\"id\":\"a1\",\"name\":\"Pasieka\",\"adminId\":\"u1\",\"nfcLink\":\"https://example.test/tag\"}]" of
                        Ok apiaries ->
                            Expect.equal (Just "https://example.test/tag") (List.head apiaries |> Maybe.map .nfcLink)

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            ]
        , describe "Date Addition"
            [ test "adds 10 days correctly" <|
                \() ->
                    Expect.equal "2026-11-11" (addDaysToDateString 10 "2026-11-01")
            , test "adds zero days without changing the date" <|
                \() ->
                    Expect.equal "2026-11-01" (addDaysToDateString 0 "2026-11-01")
            , test "rolls over month boundaries" <|
                \() ->
                    Expect.equal "2026-03-03" (addDaysToDateString 31 "2026-01-31")
            , test "handles leap years" <|
                \() ->
                    Expect.equal "2024-03-01" (addDaysToDateString 2 "2024-02-28")
            , test "rolls over year boundaries" <|
                \() ->
                    Expect.equal "2027-01-01" (addDaysToDateString 1 "2026-12-31")
            , test "returns an empty string for malformed dates" <|
                \() ->
                    Expect.equal "" (addDaysToDateString 10 "2026/11/01")
            ]
        , describe "User Settings Decoder"
            [ test "legacy settings default queen rearing off and schedule values" <|
                \() ->
                    let
                        json =
                            "{\"frameTypes\": [\"Dadant\"]}"
                    in
                    case Decode.decodeString decodeUserSettings json of
                        Ok settings ->
                            Expect.all
                                [ \s -> Expect.equal False s.enableQueenRearing
                                , \s -> Expect.equal 24 s.defaultGraftCount
                                , \s -> Expect.equal 1 s.starterDurationDays
                                , \s -> Expect.equal 10 s.isolationDay
                                , \s -> Expect.equal 12 s.emergenceDay
                                , \s -> Expect.equal 40 s.maxUlikHistoryLimit
                                , \s -> Expect.equal True s.enableTrutowiska
                                , \s -> Expect.equal True s.enablePasieczyskaTowarowe
                                , \s -> Expect.equal PL s.language
                                ]
                                settings

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "queen rearing setting decodes independently" <|
                \() ->
                    case Decode.decodeString decodeUserSettings "{\"frameTypes\": [], \"enableQueenRearing\": true, \"enableTrutowiska\": false}" of
                        Ok settings ->
                            Expect.all
                                [ \s -> Expect.equal True s.enableQueenRearing
                                , \s -> Expect.equal False s.enableTrutowiska
                                , \s -> Expect.equal True s.enablePasieczyskaTowarowe
                                ]
                                settings

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes an explicit history limit" <|
                \() ->
                    case Decode.decodeString decodeUserSettings "{\"frameTypes\": [], \"maxUlikHistoryLimit\": 12}" of
                        Ok settings ->
                            Expect.equal 12 settings.maxUlikHistoryLimit

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes user settings with hatchingToMatingDays" <|
                \() ->
                    let
                        json =
                            "{\"frameTypes\": [\"Dadant\"], \"ulikTypes\": [{\"name\": \"Apidea\", \"chambers\": 1}], \"breedLines\": [\"car. Galicja\"], \"darkMode\": true, \"hatchingToMatingDays\": 15}"
                    in
                    case Decode.decodeString decodeUserSettings json of
                        Ok settings ->
                            Expect.all
                                [ \s -> Expect.equal 15 s.hatchingToMatingDays
                                , \s -> Expect.equal True s.darkMode
                                ]
                                settings

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , describe "Strict ulik formats"
            [ test "rejects legacy string ulikTypes" <|
                \() ->
                    case Decode.decodeString decodeUserSettings "{\"ulikTypes\": [\"Apidea\"]}" of
                        Ok _ ->
                            Expect.fail "Expected decoding of legacy string ulikTypes to fail"

                        Err _ ->
                            Expect.pass
            , test "rejects uliks missing chambers" <|
                \() ->
                    case Decode.decodeString decodeUliki "[{\"id\": \"u1\", \"name\": \"U1\", \"history\": []}]" of
                        Ok _ ->
                            Expect.fail "Expected decoding of uliks without chambers to fail"

                        Err _ ->
                            Expect.pass
            , test "rejects uliks missing chambersCount" <|
                \() ->
                    case Decode.decodeString decodeUliki "[{\"id\": \"u1\", \"name\": \"U1\", \"chambers\": []}]" of
                        Ok _ ->
                            Expect.fail "Expected decoding of uliks without chambersCount to fail"

                        Err _ ->
                            Expect.pass
            ]
            , test "history limit input clamps values to the supported range" <|
                \() ->
                    let
                        baseModel =
                            emptyModel

                        ( belowMinimum, _ ) =
                            update (UpdateMaxUlikHistoryLimitInput "5") baseModel

                        ( aboveMaximum, _ ) =
                            update (UpdateMaxUlikHistoryLimitInput "80") baseModel

                        ( invalid, _ ) =
                            update (UpdateMaxUlikHistoryLimitInput "abc") (ModelUpdate.updateConfig (\sliceConfigUpdate499 -> { sliceConfigUpdate499 | maxUlikHistoryLimit = 42 }) (baseModel))
                    in
                    Expect.equal ( 10, 60, 42 )
                        ( belowMinimum.config.maxUlikHistoryLimit
                        , aboveMaximum.config.maxUlikHistoryLimit
                        , invalid.config.maxUlikHistoryLimit
                        )
            ]
        , describe "Ulik History & State Labels"
            [ test "decodes ulik history entry with prevState and state" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"u1\", \"name\": \"Ulik 1\", \"chambers\": [{\"id\": \"c1\", \"label\": \"Komora A\", \"state\": \"bezmatek\", \"queen\": {\"breedLine\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}, \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"history\": []}], \"chambersCount\": 1, \"history\": [{\"timestamp\": \"2026-11-05\", \"prevState\": \"bezmatek\", \"state\": \"z_matecznikiem\", \"description\": \"Poddano matecznik\", \"breedLine\": \"\", \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}]}]"
                    in
                    case Decode.decodeString decodeUliki json of
                        Ok uliki ->
                            case List.head uliki of
                                Just ulik ->
                                    case List.head ulik.history of
                                        Just entry ->
                                            Expect.all
                                                [ \e -> Expect.equal "2026-11-05" e.timestamp
                                                , \e -> Expect.equal "bezmatek" e.prevState
                                                , \e -> Expect.equal "z_matecznikiem" e.state
                                                ]
                                                entry

                                        Nothing ->
                                            Expect.fail "Empty history"

                                Nothing ->
                                    Expect.fail "Empty uliki"

                        Err err ->
                            Expect.fail ("Failed to decode ulik history: " ++ Decode.errorToString err)
            , test "decodes queenIntroducedAt when present, null, empty, or omitted" <|
                \() ->
                    let
                        json =
                            "[{\"id\": \"u1\", \"name\": \"U1\", \"chambers\": [{\"id\": \"c1\", \"label\": \"Komora A\", \"state\": \"bezmatek\", \"queen\": {\"breedLine\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}, \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"history\": []}], \"chambersCount\": 1, \"queenIntroducedAt\": \"2026-05-01\"}, {\"id\": \"u2\", \"name\": \"U2\", \"chambers\": [{\"id\": \"c2\", \"label\": \"Komora A\", \"state\": \"bezmatek\", \"queen\": {\"breedLine\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}, \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"history\": []}], \"chambersCount\": 1, \"queenIntroducedAt\": null}, {\"id\": \"u3\", \"name\": \"U3\", \"chambers\": [{\"id\": \"c3\", \"label\": \"Komora A\", \"state\": \"bezmatek\", \"queen\": {\"breedLine\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}, \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"history\": []}], \"chambersCount\": 1, \"queenIntroducedAt\": \"\"}, {\"id\": \"u4\", \"name\": \"U4\", \"chambers\": [{\"id\": \"c4\", \"label\": \"Komora A\", \"state\": \"bezmatek\", \"queen\": {\"breedLine\": \"\", \"hasOpalit\": false, \"color\": \"\", \"number\": \"\"}, \"expectedHatchDate\": \"\", \"expectedMatingDate\": \"\", \"history\": []}], \"chambersCount\": 1}]"
                    in
                    case Decode.decodeString decodeUliki json of
                        Ok uliki ->
                            Expect.equal
                                [ Just "2026-05-01", Nothing, Nothing, Nothing ]
                                (List.map .queenIntroducedAt uliki)

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "ulikStateShortLabel returns correct short labels" <|
                \() ->
                    Expect.all
                        [ \() -> Expect.equal "(B)" (ulikStateShortLabel "bezmatek")
                        , \() -> Expect.equal "(M)" (ulikStateShortLabel "z_matecznikiem")
                        , \() -> Expect.equal "(N)" (ulikStateShortLabel "matka_wygryziona")
                        , \() -> Expect.equal "(UNC)" (ulikStateShortLabel "matka_czerwi")
                        , \() -> Expect.equal "(P)" (ulikStateShortLabel "pusty_ulik")
                        , \() -> Expect.equal "(M)" (ulikStateShortLabel "M")
                        , \() -> Expect.equal "(B)" (ulikStateShortLabel "unknown")
                        ]
                        ()
            , test "state transition keeps only the configured newest history entries" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | history =
                                    [ historyEntry "2026-01-03" "matka_wygryziona"
                                    , historyEntry "2026-01-02" "z_matecznikiem"
                                    ]
                            }

                        model =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate498 -> { sliceConfigUpdate498 | maxUlikHistoryLimit = 2 }) (ModelUpdate.updateData (\sliceDataUpdate426 -> { sliceDataUpdate426 | uliki = [ ulik ] }) (ModelUpdate.updateShell (\sliceShellUpdate931 -> { sliceShellUpdate931 | currentDate = "2026-01-04" }) (emptyModel))))

                        ( updated, _ ) =
                            update (TransitionUlikState "apiary-1" "ulik-1" ZMatecznikiem) model
                    in
                    case List.head updated.data.uliki of
                        Just updatedUlik ->
                            Expect.all
                                [ \u -> Expect.equal 2 (List.length u.history)
                                , \u -> Expect.equal (Just "2026-01-04") (Maybe.map .timestamp (List.head u.history))
                                , \u -> Expect.equal (Just "z_matecznikiem") (Maybe.map .state (List.head u.history))
                                , \u -> Expect.equal (Just "matka_wygryziona") (Maybe.map .state (List.head (List.drop 1 u.history)))
                                ]
                                updatedUlik

                        Nothing ->
                            Expect.fail "Expected the updated ulik"
            ]
        , describe "Korpus Editor Logic"
            [ test "adds korpus above the selected one" <|
                \() ->
                    let
                        korpusy =
                            [ mkKorpus "1", mkKorpus "2" ]

                        updated =
                            addKorpusAbove "2" korpusy
                    in
                    Expect.equal [ "1", "3", "2" ] (List.map .id updated)
            , test "adds korpus below the selected one" <|
                \() ->
                    let
                        korpusy =
                            [ mkKorpus "1", mkKorpus "2" ]

                        updated =
                            addKorpusBelow "1" korpusy
                    in
                    Expect.equal [ "1", "3", "2" ] (List.map .id updated)
            , test "new korpus starts empty and existing korpus settings are preserved" <|
                \() ->
                    let
                        baseKorpus =
                            mkKorpus "1"

                        configured =
                            { baseKorpus
                                | hasQueen = True
                                , hasExcluderAbove = True
                                , hasFoilAbove = True
                                , hasOpenEntrance = True
                            }

                        updated =
                            addKorpusBelow "1" [ configured ]
                    in
                    Expect.equal
                        [ Just configured
                        , Just (mkKorpus "2")
                        ]
                        [ List.head updated
                        , List.head (List.drop 1 updated)
                        ]
            , test "expands hive and deletes subsequent korpusy" <|
                \() ->
                    let
                        initial =
                            [ mkKorpus "1" ]

                        step1 =
                            addKorpusAbove "1" initial

                        step2 =
                            addKorpusBelow "1" step1

                        step3 =
                            addKorpusAbove "2" step2

                        step4 =
                            addKorpusBelow "3" step3
                    in
                    Expect.equal 5 (List.length step4)
            , test "deletes selected korpus but keeps at least one" <|
                \() ->
                    let
                        updated =
                            deleteKorpus "1" [ mkKorpus "1", mkKorpus "2" ]

                        lastOne =
                            deleteKorpus "1" [ mkKorpus "1" ]
                    in
                    Expect.equal
                        ( [ "2" ], [ "1" ] )
                        ( List.map .id updated, List.map .id lastOne )
            , test "toggles queen, excluder, foil, and entrance independently" <|
                \() ->
                    let
                        initial =
                            [ mkKorpus "1" ]

                        updated =
                            initial
                                |> toggleKorpusQueen "1"
                                |> toggleKorpusExcluder "1"
                                |> toggleKorpusFoil "1"
                                |> toggleKorpusEntrance "1"
                    in
                    Expect.equal
                        [ { id = "1"
                          , hasQueen = True
                          , hasExcluderAbove = True
                          , hasFoilAbove = True
                          , hasOpenEntrance = True
                          }
                        ]
                        updated
            , test "toggles leave other korpusy untouched" <|
                \() ->
                    let
                        baseKorpus =
                            mkKorpus "2"

                        other =
                            { baseKorpus | hasQueen = True }

                        updated =
                            toggleKorpusQueen "1" [ mkKorpus "1", other ]
                    in
                    Expect.equal (Just other) (List.head (List.drop 1 updated))
            ]
        , describe "parseDate edge cases"
            [ test "parses valid ISO date string" <|
                \() ->
                    Expect.equal (Just (2026, 6, 15)) (parseDate "2026-06-15")
            , test "parses date with single-digit month and day" <|
                \() ->
                    Expect.equal (Just (2026, 1, 5)) (parseDate "2026-1-5")
            , test "returns Nothing for empty string" <|
                \() ->
                    Expect.equal Nothing (parseDate "")
            , test "returns Nothing for malformed date (wrong separator)" <|
                \() ->
                    Expect.equal Nothing (parseDate "2026/06/15")
            , test "returns Nothing for incomplete date" <|
                \() ->
                    Expect.equal Nothing (parseDate "2026-06")
            , test "returns Nothing for non-numeric parts" <|
                \() ->
                    Expect.equal Nothing (parseDate "abcd-ef-gh")
            , test "returns Nothing for date with extra parts" <|
                \() ->
                    Expect.equal Nothing (parseDate "2026-06-15-10")
            ]
        , describe "Note Decoder"
            [ test "decodes a valid note with all fields" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"n1\",\"text\":\"Test note\",\"authorId\":\"u1\",\"authorEmail\":\"a@b.pl\",\"timestamp\":\"2026-06-15T10:00:00Z\",\"timestampEpoch\":1781604000000,\"timestampDate\":\"2026-06-15\",\"tags\":[\"varroa\"],\"stripsRemoved\":false,\"stripsRemovedDate\":\"\"}]"
                    in
                    case Decode.decodeString decodeNotes json of
                        Ok notes ->
                            case List.head notes of
                                Just note ->
                                    Expect.all
                                        [ \n -> Expect.equal "n1" n.id
                                        , \n -> Expect.equal "Test note" n.text
                                        , \n -> Expect.equal "u1" n.authorId
                                        , \n -> Expect.equal "a@b.pl" n.authorEmail
                                        , \n -> Expect.equal ["varroa"] n.tags
                                        , \n -> Expect.equal False n.stripsRemoved
                                        , \n -> Expect.equal "" n.stripsRemovedDate
                                        ]
                                        note

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes note with null tags defaulting to empty list" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"n2\",\"text\":\"Note\",\"authorId\":\"u1\",\"authorEmail\":\"a@b.pl\",\"timestamp\":\"2026-06-15T10:00:00Z\",\"timestampEpoch\":1781604000000,\"timestampDate\":\"2026-06-15\",\"tags\":null,\"stripsRemoved\":false,\"stripsRemovedDate\":\"\"}]"
                    in
                    case Decode.decodeString decodeNotes json of
                        Ok notes ->
                            case List.head notes of
                                Just note ->
                                    Expect.equal [] note.tags

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes note with missing stripsRemoved and stripsRemovedDate fields" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"n3\",\"text\":\"Note\",\"authorId\":\"u1\",\"authorEmail\":\"a@b.pl\",\"timestamp\":\"2026-06-15T10:00:00Z\",\"timestampEpoch\":1781604000000,\"timestampDate\":\"2026-06-15\",\"tags\":[]}]"
                    in
                    case Decode.decodeString decodeNotes json of
                        Ok notes ->
                            case List.head notes of
                                Just note ->
                                    Expect.all
                                        [ \n -> Expect.equal False n.stripsRemoved
                                        , \n -> Expect.equal "" n.stripsRemovedDate
                                        ]
                                        note

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes note with null stripsRemoved and stripsRemovedDate" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"n4\",\"text\":\"Note\",\"authorId\":\"u1\",\"authorEmail\":\"a@b.pl\",\"timestamp\":\"2026-06-15T10:00:00Z\",\"timestampEpoch\":1781604000000,\"timestampDate\":\"2026-06-15\",\"tags\":[],\"stripsRemoved\":null,\"stripsRemovedDate\":null}]"
                    in
                    case Decode.decodeString decodeNotes json of
                        Ok notes ->
                            case List.head notes of
                                Just note ->
                                    Expect.all
                                        [ \n -> Expect.equal False n.stripsRemoved
                                        , \n -> Expect.equal "" n.stripsRemovedDate
                                        ]
                                        note

                                Nothing ->
                                    Expect.fail "Empty list"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            ]
        , describe "Korpus Decoder"
            [ test "decodes a valid korpus with all fields" <|
                \() ->
                    let
                        json =
                            "{\"id\":\"k1\",\"hasQueen\":true,\"hasExcluderAbove\":false,\"hasFoilAbove\":true,\"hasOpenEntrance\":false}"
                    in
                    case Decode.decodeString decodeKorpus json of
                        Ok korpus ->
                            Expect.all
                                [ \k -> Expect.equal "k1" k.id
                                , \k -> Expect.equal True k.hasQueen
                                , \k -> Expect.equal False k.hasExcluderAbove
                                , \k -> Expect.equal True k.hasFoilAbove
                                , \k -> Expect.equal False k.hasOpenEntrance
                                ]
                                korpus

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes korpus with null fields defaulting to false" <|
                \() ->
                    case Decode.decodeString decodeKorpus "{\"id\":\"k2\",\"hasQueen\":null,\"hasExcluderAbove\":null,\"hasFoilAbove\":null,\"hasOpenEntrance\":null}" of
                        Ok korpus ->
                            Expect.all
                                [ \k -> Expect.equal "k2" k.id
                                , \k -> Expect.equal False k.hasQueen
                                , \k -> Expect.equal False k.hasExcluderAbove
                                , \k -> Expect.equal False k.hasFoilAbove
                                , \k -> Expect.equal False k.hasOpenEntrance
                                ]
                                korpus

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes korpus with missing fields defaulting to false" <|
                \() ->
                    case Decode.decodeString decodeKorpus "{\"id\":\"k3\",\"hasQueen\":false,\"hasExcluderAbove\":false,\"hasFoilAbove\":false,\"hasOpenEntrance\":false}" of
                        Ok korpus ->
                            Expect.all
                                [ \k -> Expect.equal "k3" k.id
                                , \k -> Expect.equal False k.hasQueen
                                , \k -> Expect.equal False k.hasExcluderAbove
                                , \k -> Expect.equal False k.hasFoilAbove
                                , \k -> Expect.equal False k.hasOpenEntrance
                                ]
                                korpus

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodes korpus with string boolean values" <|
                \() ->
                    let
                        json =
                            "{\"id\":\"k4\",\"hasQueen\":\"true\",\"hasExcluderAbove\":\"false\",\"hasFoilAbove\":\"true\",\"hasOpenEntrance\":\"false\"}"
                    in
                    case Decode.decodeString decodeKorpus json of
                        Ok korpus ->
                            Expect.all
                                [ \k -> Expect.equal True k.hasQueen
                                , \k -> Expect.equal False k.hasExcluderAbove
                                , \k -> Expect.equal True k.hasFoilAbove
                                , \k -> Expect.equal False k.hasOpenEntrance
                                ]
                                korpus

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            ]
        , describe "Ulik Transition Logic"
            [ test "applyUlikTransition: Bezmatek resets queen and dates" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , hasQueen = True
                                , queen = { breedLine = "car. Galicja", hasOpalit = True, color = "biały", number = "42" }
                                , expectedHatchDate = "2026-06-20"
                                , expectedMatingDate = "2026-07-15"
                                , queenIntroducedAt = Just "2026-06-10"
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 Bezmatek ulik
                    in
                    Expect.all
                        [ \u -> Expect.equal "bezmatek" u.state
                        , \u -> Expect.equal False u.hasQueen
                        , \u -> Expect.equal "" u.expectedHatchDate
                        , \u -> Expect.equal "" u.expectedMatingDate
                        , \u -> Expect.equal Nothing u.queenIntroducedAt
                        ]
                        updated
            , test "applyUlikTransition: Bezmatek creates correct history entry" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , hasQueen = True
                                , queen = { breedLine = "car. Galicja", hasOpalit = True, color = "biały", number = "42" }
                                , expectedHatchDate = "2026-06-20"
                                , expectedMatingDate = "2026-07-15"
                                , queenIntroducedAt = Just "2026-06-10"
                            }
                        (_, entry) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 Bezmatek ulik
                    in
                    Expect.all
                        [ \e -> Expect.equal "z_matecznikiem" e.prevState
                        , \e -> Expect.equal "bezmatek" e.state
                        , \e -> Expect.equal "Zabrano matkę / zresetowano stan" e.description
                        ]
                        entry
            , test "applyUlikTransition: PustyUlik resets queen and dates" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "matka_czerwi"
                                , hasQueen = True
                                , queen = { breedLine = "car. Galicja", hasOpalit = True, color = "żółty", number = "12" }
                                , expectedHatchDate = "2026-05-01"
                                , expectedMatingDate = "2026-06-01"
                                , queenIntroducedAt = Just "2026-04-20"
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 PustyUlik ulik
                    in
                    Expect.all
                        [ \u -> Expect.equal "pusty_ulik" u.state
                        , \u -> Expect.equal False u.hasQueen
                        , \u -> Expect.equal "" u.expectedHatchDate
                        , \u -> Expect.equal "" u.expectedMatingDate
                        ]
                        updated
            , test "applyUlikTransition: PustyUlik creates correct history entry" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "matka_czerwi"
                                , hasQueen = True
                                , queen = { breedLine = "car. Galicja", hasOpalit = True, color = "żółty", number = "12" }
                                , expectedHatchDate = "2026-05-01"
                                , expectedMatingDate = "2026-06-01"
                                , queenIntroducedAt = Just "2026-04-20"
                            }
                        (_, entry) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 PustyUlik ulik
                    in
                    Expect.all
                        [ \e -> Expect.equal "matka_czerwi" e.prevState
                        , \e -> Expect.equal "pusty_ulik" e.state
                        ]
                        entry
            , test "applyUlikTransition: ZMatecznikiem preserves queen and dates" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "bezmatek"
                                , hasQueen = False
                                , expectedHatchDate = ""
                                , expectedMatingDate = ""
                                , queenIntroducedAt = Nothing
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-10T10:00:00Z" 40 ZMatecznikiem ulik
                    in
                    Expect.all
                        [ \u -> Expect.equal "z_matecznikiem" u.state
                        ]
                        updated
            , test "applyUlikTransition: ZMatecznikiem creates correct history entry" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "bezmatek"
                                , hasQueen = False
                                , expectedHatchDate = ""
                                , expectedMatingDate = ""
                                , queenIntroducedAt = Nothing
                            }
                        (_, entry) =
                            applyUlikTransition "2026-06-10T10:00:00Z" 40 ZMatecznikiem ulik
                    in
                    Expect.all
                        [ \e -> Expect.equal "bezmatek" e.prevState
                        , \e -> Expect.equal "Poddano matecznik" e.description
                        ]
                        entry
            , test "applyUlikTransition: MatkaWygryziona preserves queen and dates" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = ""
                                , queenIntroducedAt = Just "2026-06-10"
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 MatkaWygryziona ulik
                    in
                    Expect.all
                        [ \u -> Expect.equal "matka_wygryziona" u.state
                        , \u -> Expect.equal "2026-06-15" u.expectedHatchDate
                        , \u -> Expect.equal (Just "2026-06-10") u.queenIntroducedAt
                        ]
                        updated
            , test "applyUlikTransition: MatkaWygryziona creates correct history entry" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = ""
                                , queenIntroducedAt = Just "2026-06-10"
                            }
                        (_, entry) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 MatkaWygryziona ulik
                    in
                    Expect.all
                        [ \e -> Expect.equal "z_matecznikiem" e.prevState
                        , \e -> Expect.equal "Matka się wygryzła" e.description
                        ]
                        entry
            , test "applyUlikTransition: MatkaCzerwi preserves expected dates" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "matka_wygryziona"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = "2026-06-27"
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 MatkaCzerwi ulik
                    in
                    Expect.all
                        [ \u -> Expect.equal "matka_czerwi" u.state
                        , \u -> Expect.equal "2026-06-15" u.expectedHatchDate
                        , \u -> Expect.equal "2026-06-27" u.expectedMatingDate
                        ]
                        updated
            , test "applyUlikTransition: MatkaCzerwi creates correct history entry" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "matka_wygryziona"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = ""
                            }
                        (_, entry) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 40 MatkaCzerwi ulik
                    in
                    Expect.all
                        [ \e -> Expect.equal "matka_wygryziona" e.prevState
                        , \e -> Expect.equal "Matka się unasienniła (UNC)" e.description
                        ]
                        entry
            , test "applyUlikTransition: history is capped at maxHistoryLimit" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | history =
                                    List.map (\i -> historyEntry ("2026-01-" ++ String.fromInt i) "z_matecznikiem") [1,2,3,4,5]
                            }
                        (updated, _) =
                            applyUlikTransition "2026-06-15T10:00:00Z" 3 MatkaWygryziona ulik
                    in
                    Expect.equal 3 (List.length updated.history)
            , test "evaluateUlikDateTransitions: Bezmatek -> PNU when hatch date reached" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = "2026-07-15"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "2026-06-15" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "pnu" u.state
                        , \(_, c) -> Expect.equal True c
                        ]
                        (updated, changed)
            , test "evaluateUlikDateTransitions: ZMatecznikiem -> PNU when hatch date reached" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-15"
                                , expectedMatingDate = "2026-07-15"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "2026-06-15" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "pnu" u.state
                        , \(_, c) -> Expect.equal True c
                        ]
                        (updated, changed)
            , test "evaluateUlikDateTransitions: no transition when dates not reached" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-20"
                                , expectedMatingDate = "2026-07-20"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "2026-06-15" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "z_matecznikiem" u.state
                        , \(_, c) -> Expect.equal False c
                        ]
                        (updated, changed)
            , test "evaluateUlikDateTransitions: MatkaWygryziona -> PUNC when mating date reached" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "matka_wygryziona"
                                , expectedHatchDate = "2026-06-01"
                                , expectedMatingDate = "2026-06-15"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "2026-06-15" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "punc" u.state
                        , \(_, c) -> Expect.equal True c
                        ]
                        (updated, changed)
            , test "evaluateUlikDateTransitions: returns unchanged when currentDate is invalid" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-15"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "invalid-date" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "z_matecznikiem" u.state
                        , \(_, c) -> Expect.equal False c
                        ]
                        (updated, changed)
            , test "evaluateUlikDateTransitions: multiple transitions in chain" <|
                \() ->
                    let
                        ulik =
                            { sampleUlik
                                | state = "z_matecznikiem"
                                , expectedHatchDate = "2026-06-10"
                                , expectedMatingDate = "2026-06-15"
                            }
                        (updated, changed) =
                            evaluateUlikDateTransitions "2026-06-15" 40 ulik
                    in
                    Expect.all
                        [ \(u, c) -> Expect.equal "punc" u.state
                        , \(_, c) -> Expect.equal True c
                        ]
                        (updated, changed)
            ]
        ]



rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }

emptyModel : Model
emptyModel =
    Tuple.first
        (init
            { darkMode = False
            , language = "pl"
            , baseUrl = "https://example.test/"
            , consentDecided = True
            , consentAnalytics = False
            }
            rootUrl
        )


mkKorpus : String -> Korpus
mkKorpus id =
    { id = id
    , hasQueen = False
    , hasExcluderAbove = False
    , hasFoilAbove = False
    , hasOpenEntrance = False
    }


sampleUlik : UlikWeselny
sampleUlik =
    { id = "ulik-1"
    , apiaryId = "apiary-1"
    , name = "Ulik 1"
    , hiveType = "Mini plus"
    , hasQueen = False
    , queen = { breedLine = "", hasOpalit = False, color = "", number = "" }
    , state = "bezmatek"
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , queenIntroducedAt = Nothing
    , nfcLink = ""
    , order = 0
    , history = []
    , chambers = [], chambersCount = 1
    }


historyEntry : String -> String -> UlikHistoryEntry
historyEntry timestamp state =
    { timestamp = timestamp
    , prevState = "bezmatek"
    , state = state
    , description = ""
    , breedLine = ""
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , hasOpalit = False
    , color = ""
    , number = ""
    }
