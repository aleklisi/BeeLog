module WorkFrameTest exposing (suite)

import ModelUpdate
import Expect
import Main exposing (Flags, init, update)
import Url
import Test exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Types.Helpers exposing (isFutureWorkFrameDate, isValidWorkFrameDate, nextWorkFrameSection, workFrameNoteText)



rootUrl : Url.Url
rootUrl =
    { protocol = Url.Https
    , host = "example.test"
    , port_ = Nothing
    , path = "/"
    , query = Nothing
    , fragment = Nothing
    }

baseFlags : Flags
baseFlags =
    { darkMode = False
    , language = "pl"
    , baseUrl = "https://example.test/"
    , consentDecided = True
    , consentAnalytics = False
    }


baseHive : String -> Hive
baseHive id =
    { id = id
    , apiaryId = "apiary-1"
    , name = "Ul " ++ id
    , hiveType = "korpusowy"
    , frameType = "Wielkopolska"
    , broodFrameType = "Wielkopolska"
    , broodFrameCount = 10
    , maxBroodFrames = 24
    , hasSuper = False
    , superFrameType = "Wielkopolska 1/2"
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 18
    , nfcLink = ""
    , queen = { hasOpalit = False, color = "biały", number = "", breedLine = "" }
    , pollenTrap = "brak"
    , pollenTrapSince = ""
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy = [ { id = "k1", hasQueen = True, hasExcluderAbove = False, hasFoilAbove = False, hasOpenEntrance = False } ]
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateData (\sliceDataUpdate433 -> { sliceDataUpdate433 | hives = [ baseHive "h-1" ] }) (ModelUpdate.updateShell (\sliceShellUpdate935 -> { sliceShellUpdate935 | currentDate = "2026-06-10", authState = LoggedIn { uid = "user-1", email = "user@example.test" } }) (model)))


applyMsgs : List Msg -> Model -> Model
applyMsgs msgs model =
    List.foldl (\msg current -> Tuple.first (update msg current)) model msgs


suite : Test
suite =
    describe "commercial hive work frame"
        [ describe "section cycle"
            [ test "starts at section 1 when nothing has been cut" <|
                \_ -> Expect.equal 1 (nextWorkFrameSection 0)
            , test "cycles 1 -> 2 -> 3 -> 1" <|
                \_ ->
                    Expect.equal [ 2, 3, 1 ]
                        (List.map nextWorkFrameSection [ 1, 2, 3 ])
            , test "falls back to section 1 for invalid stored values" <|
                \_ ->
                    Expect.equal [ 1, 1 ]
                        (List.map nextWorkFrameSection [ -1, 4 ])
            ]
        , describe "cut note"
            [ test "contains stable section and date markers plus the work frame tag text" <|
                \_ ->
                    Expect.equal
                        "[BeeLog ramka pracy v1] Wycięto sekcję 2 ramki pracy. [SEKCJA] 2 [DATA] 2026-06-15"
                        (workFrameNoteText 2 "2026-06-15")
            ]
        , describe "cut date validation"
            [ test "accepts a valid calendar date" <|
                \_ -> Expect.equal True (isValidWorkFrameDate "2026-06-15")
            , test "rejects empty or malformed dates" <|
                \_ ->
                    Expect.equal [ False, False, False, False ]
                        (List.map isValidWorkFrameDate [ "", "2026-13-01", "2026-02-30", "not-a-date" ])
            , test "detects future dates relative to today" <|
                \_ ->
                    Expect.equal [ True, False, False ]
                        (List.map (isFutureWorkFrameDate "2026-06-15") [ "2026-06-16", "2026-06-15", "2026-06-14" ])
            ]
        , describe "update flow"
            [ test "enabling remembers the current date as the reference date" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ ToggleWorkFrame "apiary-1" "h-1" ] baseModel

                        hive =
                            List.head model.data.hives
                    in
                    Expect.equal ( Just ( True, "2026-06-10" ) )
                        (Maybe.map (\h -> ( h.usesWorkFrame, h.workFrameEnabledAt )) hive)
            , test "disabling keeps the stored state so re-enabling resumes the cycle" <|
                \_ ->
                    let
                        enabled =
                            let
                                base =
                                    baseHive "h-1"
                            in
                            (ModelUpdate.updateData (\sliceDataUpdate432 -> { sliceDataUpdate432 | hives = [ { base
                                        | usesWorkFrame = True
                                        , workFrameEnabledAt = "2026-06-01"
                                        , lastWorkFrameSection = 2
                                        , lastWorkFrameCutDate = "2026-06-08"
                                      }
                                    ] }) (baseModel))

                        model =
                            applyMsgs [ ToggleWorkFrame "apiary-1" "h-1" ] enabled

                        hive =
                            List.head model.data.hives
                    in
                    case hive of
                        Just h ->
                            Expect.all
                                [ \x -> Expect.equal False x.usesWorkFrame
                                , \x -> Expect.equal 2 x.lastWorkFrameSection
                                , \x -> Expect.equal "2026-06-08" x.lastWorkFrameCutDate
                                , \x -> Expect.equal "2026-06-01" x.workFrameEnabledAt
                                ]
                                h

                        Nothing ->
                            Expect.fail "Hive missing"
            , test "a future cut date is rejected without changing hive state" <|
                \_ ->
                    let
                        model =
                            let
                                base =
                                    baseHive "h-1"
                            in
                            applyMsgs
                                [ UpdateWorkFrameSection 2
                                , UpdateWorkFrameCutDate "2026-06-11"
                                , CutWorkFrameSection "apiary-1" "h-1"
                                ]
                                (ModelUpdate.updateData (\sliceDataUpdate430 -> { sliceDataUpdate430 | hives = [ { base | usesWorkFrame = True, workFrameEnabledAt = "2026-06-01" } ] }) (baseModel))

                        hive =
                            List.head model.data.hives
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (model.hiveDetail.workFrameError /= Nothing)
                        , \_ -> Expect.equal False model.hiveDetail.workFrameSaving
                        , \_ -> Expect.equal (Just ( 0, "" )) (Maybe.map (\h -> ( h.lastWorkFrameSection, h.lastWorkFrameCutDate )) hive)
                        ]
                        ()
            , test "a saved cut advances the cycle and clears the form" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ WorkFrameCutSaved { apiaryId = "apiary-1", hiveId = "h-1", section = 2, cutDate = "2026-06-10" } ]
                                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate592 -> { sliceHiveDetailUpdate592 | workFrameCutDate = "2026-06-10", workFrameSelectedSection = 2, workFrameSaving = True }) (baseModel))

                        hive =
                            List.head model.data.hives
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just ( 2, "2026-06-10" )) (Maybe.map (\h -> ( h.lastWorkFrameSection, h.lastWorkFrameCutDate )) hive)
                        , \_ -> Expect.equal "" model.hiveDetail.workFrameCutDate
                        , \_ -> Expect.equal 0 model.hiveDetail.workFrameSelectedSection
                        , \_ -> Expect.equal False model.hiveDetail.workFrameSaving
                        ]
                        ()
            ]
        ]
