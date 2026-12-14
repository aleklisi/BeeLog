module VarroaTest exposing (suite)

import Dict
import Expect
import Json.Decode as Decode
import Main exposing (Flags, init, update)
import Test exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (decodeHives, decodeVarroaMeasurementsPayload)
import Types.Helpers exposing (dateToDays)
import Url
import Varroa.Chart as VarroaChart
import Varroa.Measurement as VarroaMeasurement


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


baseHive : Hive
baseHive =
    { id = "h-1"
    , apiaryId = "apiary-1"
    , name = "Ul 1"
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
    , queen = { hasOpalit = False, color = "biały", number = "" }
    , pollenTrap = "brak"
    , order = 0
    , korpusy = []
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = True
    }


baseApiary : String -> Apiary
baseApiary method =
    { id = "apiary-1"
    , name = "Pasieka 1"
    , apiaryType = "towarowe"
    , adminId = "user-1"
    , nfcLink = ""
    , order = 0
    , hiveCount = 1
    , ulikCount = 0
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = []
    , hives = []
    , varroaMonitoringMethod = method
    }


baseModel : String -> Model
baseModel method =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    { model
        | hives = [ baseHive ]
        , apiaries = [ baseApiary method ]
        , currentDate = "2026-06-10"
        , authState = LoggedIn { uid = "user-1", email = "user@example.test" }
        , enableVarroaMonitoring = True
        , viewState = HiveDetailView { apiaryId = "apiary-1", hiveId = "h-1", hiveName = "Ul 1" }
    }


applyMsgs : List Msg -> Model -> Model
applyMsgs msgs model =
    List.foldl (\msg current -> Tuple.first (update msg current)) model msgs


dayNumber : Int -> Int -> Int -> Float
dayNumber year month day =
    toFloat (dateToDays year month day)


suite : Test
suite =
    describe "varroa monitoring"
        [ describe "apiary subview"
            [ test "switching to varroa loads measurements for that apiary" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ ToggleVarroaSubView "apiary-1" CHSubViewVarroa ] (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewVarroa m.commercialHiveSubView
                        , \m -> Expect.equal (Just "apiary-1") m.varroaLoadedApiaryId
                        , \m -> Expect.equal True m.varroaLoading
                        , \m -> Expect.equal Nothing m.varroaSelectedHiveId
                        ]
                        model
            , test "returning to the same apiary reuses cached measurements" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"
                    in
                    applyMsgs
                        [ ToggleVarroaSubView "apiary-1" CHSubViewVarroa
                        , VarroaMeasurementsReceived
                            (Ok { apiaryId = "apiary-1", hives = [], ignoredCount = 0 })
                        , ToggleVarroaSubView "apiary-1" CHSubViewHives
                        , ToggleVarroaSubView "apiary-1" CHSubViewVarroa
                        ]
                        base
                        |> .varroaLoading
                        |> Expect.equal False
            , test "selecting empty hive id clears chart filter" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SelectVarroaHive "h-1", SelectVarroaHive "" ] (baseModel "osyp")
                    in
                    Expect.equal Nothing model.varroaSelectedHiveId
            , test "selecting a hive filters the chart to that hive" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SelectVarroaHive "h-1" ] (baseModel "osyp")
                    in
                    Expect.equal (Just "h-1") model.varroaSelectedHiveId
            , test "received measurements are stored with ignored count" <|
                \_ ->
                    let
                        payload =
                            { apiaryId = "apiary-1"
                            , hives =
                                [ { hiveId = "h-1"
                                  , hiveName = "Ul 1"
                                  , measurements = [ { date = "2026-06-01", result = 2.5 } ]
                                  }
                                ]
                            , ignoredCount = 1
                            }

                        model =
                            applyMsgs [ VarroaMeasurementsReceived (Ok payload) ]
                                (let
                                    base =
                                        baseModel "osyp"
                                 in
                                 { base | varroaLoading = True }
                                )
                    in
                    Expect.all
                        [ \m -> Expect.equal payload.hives m.varroaMeasurements
                        , \m -> Expect.equal 1 m.varroaIgnoredCount
                        , \m -> Expect.equal False m.varroaLoading
                        , \m -> Expect.equal (Just "apiary-1") m.varroaLoadedApiaryId
                        ]
                        model
            ]
        , describe "chart date range"
            [ test "from and to messages store the selected range" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaChartDateFrom "2026-05-01"
                                , UpdateVarroaChartDateTo "2026-05-31"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal "2026-05-01" m.varroaChartDateFrom
                        , \m -> Expect.equal "2026-05-31" m.varroaChartDateTo
                        ]
                        model
            , test "clearing the range resets both bounds" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaChartDateFrom "2026-05-01"
                                , UpdateVarroaChartDateTo "2026-05-31"
                                , ClearVarroaChartDateRange
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal "" m.varroaChartDateFrom
                        , \m -> Expect.equal "" m.varroaChartDateTo
                        ]
                        model
            , test "switching the subview resets the range" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaChartDateFrom "2026-05-01"
                                , ToggleVarroaSubView "apiary-1" CHSubViewHives
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal "" model.varroaChartDateFrom
            , test "dateInRange includes both bounds and open ends" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaChart.dateInRange "2026-05-01" "2026-05-31" "2026-05-01" |> Expect.equal True
                        , \_ -> VarroaChart.dateInRange "2026-05-01" "2026-05-31" "2026-05-31" |> Expect.equal True
                        , \_ -> VarroaChart.dateInRange "2026-05-01" "2026-05-31" "2026-05-15" |> Expect.equal True
                        , \_ -> VarroaChart.dateInRange "2026-05-01" "2026-05-31" "2026-04-30" |> Expect.equal False
                        , \_ -> VarroaChart.dateInRange "2026-05-01" "2026-05-31" "2026-06-01" |> Expect.equal False
                        , \_ -> VarroaChart.dateInRange "" "" "2026-05-15" |> Expect.equal True
                        , \_ -> VarroaChart.dateInRange "2026-05-10" "" "2026-05-01" |> Expect.equal False
                        , \_ -> VarroaChart.dateInRange "" "2026-05-10" "2026-05-15" |> Expect.equal False
                        ]
                        ()
            , test "isInvalidDateRange detects from after to" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaChart.isInvalidDateRange "2026-06-01" "2026-05-01" |> Expect.equal True
                        , \_ -> VarroaChart.isInvalidDateRange "2026-05-01" "2026-06-01" |> Expect.equal False
                        , \_ -> VarroaChart.isInvalidDateRange "2026-05-01" "2026-05-01" |> Expect.equal False
                        , \_ -> VarroaChart.isInvalidDateRange "" "2026-05-01" |> Expect.equal False
                        , \_ -> VarroaChart.isInvalidDateRange "2026-05-01" "" |> Expect.equal False
                        ]
                        ()
            , test "xAxisRange starts at Od and ends at Do regardless of points" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            VarroaChart.xAxisRange "2026-05-01" "2026-05-31" [ dayNumber 2026 5 10, dayNumber 2026 5 20 ]
                                |> Expect.equal (Just ( dayNumber 2026 5 1, dayNumber 2026 5 31 ))
                        , \_ ->
                            VarroaChart.xAxisRange "2026-05-01" "" [ dayNumber 2026 5 10, dayNumber 2026 5 20 ]
                                |> Expect.equal (Just ( dayNumber 2026 5 1, dayNumber 2026 5 20 ))
                        , \_ ->
                            VarroaChart.xAxisRange "" "2026-05-31" [ dayNumber 2026 5 10, dayNumber 2026 5 20 ]
                                |> Expect.equal (Just ( dayNumber 2026 5 10, dayNumber 2026 5 31 ))
                        , \_ ->
                            VarroaChart.xAxisRange "" "" [ dayNumber 2026 5 10, dayNumber 2026 5 20 ]
                                |> Expect.equal (Just ( dayNumber 2026 5 10, dayNumber 2026 5 20 ))
                        , \_ ->
                            VarroaChart.xAxisRange "2026-05-01" "2026-05-31" []
                                |> Expect.equal (Just ( dayNumber 2026 5 1, dayNumber 2026 5 31 ))
                        , \_ ->
                            VarroaChart.xAxisRange "" "" [] |> Expect.equal Nothing
                        , \_ ->
                            VarroaChart.xAxisRange "2026-05-31" "2026-05-01" []
                                |> Expect.equal (Just ( dayNumber 2026 5 1, dayNumber 2026 5 31 ))
                        ]
                        ()
            ]
        , describe "measurement form in hive detail"
            [ test "natural drop computes daily result for the hive from the message" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-01"
                                , UpdateVarroaFormRemovalDate "2026-06-06"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.varroaFormError
                        , \m -> Expect.equal "12 roztoczy/dzień" m.varroaFormResultPreview
                        ]
                        model
            , test "removal before insertion is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-06"
                                , UpdateVarroaFormRemovalDate "2026-06-01"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "same-day natural drop is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-01"
                                , UpdateVarroaFormRemovalDate "2026-06-01"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "future natural drop date is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-01"
                                , UpdateVarroaFormRemovalDate "2026-06-20"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "invalid natural drop date is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-02-30"
                                , UpdateVarroaFormRemovalDate "2026-03-05"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "future powder date is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-20"
                                , UpdateVarroaFormBeeCount 300
                                , UpdateVarroaFormMiteCount "5"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "na100pszczol")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "measurement is rejected when monitoring is disabled for the hive" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormInsertionDate "2026-06-01"
                                , UpdateVarroaFormRemovalDate "2026-06-06"
                                , UpdateVarroaFormMiteCount "60"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (let
                                    base =
                                        baseModel "osyp"
                                 in
                                 { base | hives = [ { baseHive | varroaMonitoringEnabled = False } ] }
                                )
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "powder test rounds up mites per 100 bees and defaults to today" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormBeeCount 300
                                , UpdateVarroaFormMiteCount "5"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "na100pszczol")
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.varroaFormError
                        , \m -> Expect.equal "2 %" m.varroaFormResultPreview
                        ]
                        model
            , test "powder test without bee count is rejected" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaFormMiteCount "5"
                                , SaveVarroaMeasurement "apiary-1" "h-1"
                                ]
                                (baseModel "na100pszczol")
                    in
                    Expect.equal True (model.varroaFormError /= Nothing)
            , test "saved measurement clears the form and marks the apiary as loaded" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ VarroaMeasurementSaved { apiaryId = "apiary-1", hiveId = "h-1" } ]
                                (let
                                    base =
                                        baseModel "osyp"
                                 in
                                 { base
                                     | varroaFormInsertionDate = "2026-06-01"
                                     , varroaFormMiteCount = "60"
                                     , varroaFormResultPreview = "12 roztoczy/dzień"
                                 }
                                )
                    in
                    Expect.all
                        [ \m -> Expect.equal "" m.varroaFormInsertionDate
                        , \m -> Expect.equal "" m.varroaFormMiteCount
                        , \m -> Expect.equal "" m.varroaFormResultPreview
                        , \m -> Expect.equal (Just "apiary-1") m.varroaLoadedApiaryId
                        ]
                        model
            ]
        , describe "method selection in hive card"
            [ test "selecting powder method in the hive card updates the apiary method" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "na100pszczol" ] (baseModel "osyp")
                    in
                    Expect.equal "na100pszczol"
                        (List.head model.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
            , test "unknown method falls back to natural drop" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "nieznana" ] (baseModel "na100pszczol")
                    in
                    Expect.equal "osyp"
                        (List.head model.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
            , test "method cannot be changed for a mating apiary" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        matingApiary =
                            baseApiary "osyp"

                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "na100pszczol" ]
                                { base | apiaries = [ { matingApiary | apiaryType = "trutowisko" } ] }
                    in
                    Expect.equal "osyp"
                        (List.head model.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
            ]
        , describe "hive decoder flag"
            [ test "decodes saved varroaMonitoringEnabled true from a snapshot payload" <|
                \_ ->
                    case Decode.decodeString decodeHives "[{\"id\":\"h-1\",\"name\":\"Ul 1\",\"varroaMonitoringEnabled\":true}]" of
                        Ok hives ->
                            Expect.equal True
                                (List.head hives |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False)

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "toggling the flag on updates the hive without any measurement" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        unmonitored =
                            { baseHive | varroaMonitoringEnabled = False }

                        model =
                            applyMsgs [ UpdateHiveField "apiary-1" "h-1" "varroaMonitoringEnabled" "true" ]
                                { base | hives = [ unmonitored ] }
                    in
                    Expect.equal True
                        (List.head model.hives |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False)
            ]
        , describe "measurement note format" <|
            let
                noteWith txt =
                    { id = "note-1"
                    , text = txt
                    , authorId = "user-1"
                    , authorEmail = "user@example.test"
                    , timestamp = ""
                    , timestampEpoch = 0
                    , timestampDate = ""
                    , tags = []
                    }
            in
            [ test "natural drop note round-trips" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-01" "2026-06-06" 60 12))
                        |> Expect.equal (Just { date = "2026-06-06", result = 12 })
            , test "powder note round-trips" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith (VarroaMeasurement.formatNotePowder "2026-06-01" 300 5 2))
                        |> Expect.equal (Just { date = "2026-06-01", result = 2 })
            , test "parser tolerates whitespace and a decimal comma" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith "  [BeeLog warroza v1]  \n [METODA]  na100pszczol \n [DATA] 2026-06-01 \n [ROZTOCZE] 3,5 \n [WYNIK] 3,5  ")
                        |> Expect.equal (Just { date = "2026-06-01", result = 3.5 })
            , test "parser ignores broken notes" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaMeasurement.parseNote (noteWith "no marker [METODA] osyp") |> Expect.equal Nothing
                        , \_ -> VarroaMeasurement.parseNote (noteWith "[BeeLog warroza v1]\n[METODA] osyp\n[DATA-WYJECIA] 2026-06-06") |> Expect.equal Nothing
                        , \_ -> VarroaMeasurement.parseNote (noteWith "[BeeLog warroza v1]\n[METODA] osyp\n[DATA-WYJECIA] 2026-02-30\n[WYNIK] 2") |> Expect.equal Nothing
                        ]
                        ()
            , test "daily drop is 12 for 60 mites over 5 days" <|
                \_ ->
                    VarroaMeasurement.calcOsypResult 60 5 |> Expect.equal 12
            , test "powder result rounds up" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaMeasurement.calcPowderResult 5 300 |> Expect.equal 2
                        , \_ -> VarroaMeasurement.calcPowderResult 7 400 |> Expect.equal 2
                        ]
                        ()
            ]
        , describe "measurements payload decoder"
            [ test "decodes hives with measurements and ignored count" <|
                \_ ->
                    let
                        json =
                            """{"apiaryId":"apiary-1","hives":[{"hiveId":"h-1","hiveName":"Ul 1","measurements":[{"date":"2026-06-01","result":2.5},{"date":"2026-06-08","result":3}]}],"ignoredCount":2}"""

                        decoded =
                            Decode.decodeString decodeVarroaMeasurementsPayload json
                    in
                    Expect.equal
                        (Ok
                            { apiaryId = "apiary-1"
                            , hives =
                                [ { hiveId = "h-1"
                                  , hiveName = "Ul 1"
                                  , measurements =
                                        [ { date = "2026-06-01", result = 2.5 }
                                        , { date = "2026-06-08", result = 3 }
                                        ]
                                  }
                                ]
                            , ignoredCount = 2
                            }
                        )
                        decoded
            ]
        ]
