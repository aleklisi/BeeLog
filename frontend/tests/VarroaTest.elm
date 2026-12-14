module VarroaTest exposing (suite)

import Dict
import Expect
import Html exposing (Html)
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Json.Decode as Decode
import Main exposing (Flags, init, update)
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.Note exposing (Note)
import Types.User exposing (..)
import Types.Decoders exposing (decodeHives, decodeVarroaMeasurementsPayload)
import Types.Helpers exposing (dateToDays)
import Url
import Varroa.Chart as VarroaChart
import Varroa.Measurement as VarroaMeasurement
import Varroa.Thresholds as VarroaThresholds
import Varroa.Treatment as VarroaTreatment
import Views.PasieczyskoTowarowe as PasieczyskoTowarowe
import Views.VarroaPanel as VarroaPanel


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


thresholdChartHtml : VarroaThresholds.Thresholds -> List { hiveId : String, hiveName : String, measurements : List { date : String, result : Float } } -> Html Msg
thresholdChartHtml thresholds measurements =
    VarroaChart.chartView
        { apiaryId = "apiary-1"
        , hives = [ baseHive ]
        , measurements =
            List.map
                (\entry ->
                    { hiveId = entry.hiveId
                    , hiveName = entry.hiveName
                    , measurements =
                        List.map (\m -> { date = m.date, result = m.result, method = "osyp" }) entry.measurements
                    }
                )
                measurements
        , selectedHiveId = Nothing
        , loading = False
        , error = Nothing
        , darkMode = False
        , localize = identity
        , isEnglish = False
        , unit = "szt./dzień"
        , dateFrom = "2026-06-01"
        , dateTo = "2026-06-30"
        , onSelectHive = \_ -> NoOp
        , onSelectMethod = \_ -> NoOp
        , onRefresh = NoOp
        , onDateFromChange = \_ -> NoOp
        , onDateToChange = \_ -> NoOp
        , onClearDateRange = NoOp
        , onWholeSeason = NoOp
        , method = "osyp"
        , thresholds = thresholds
        }
byTestId : String -> Selector.Selector
byTestId testId =
    Selector.attribute (Attr.attribute "data-testid" testId)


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
                                  , measurements = [ { date = "2026-06-01", result = 2.5, method = "osyp" } ]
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
                            """{"apiaryId":"apiary-1","hives":[{"hiveId":"h-1","hiveName":"Ul 1","measurements":[{"date":"2026-06-01","result":2.5,"method":"osyp"},{"date":"2026-06-08","result":3}]}],"ignoredCount":2}"""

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
                                        [ { date = "2026-06-01", result = 2.5, method = "osyp" }
                                        , { date = "2026-06-08", result = 3, method = "" }
                                        ]
                                  }
                                ]
                            , ignoredCount = 2
                            }
                        )
                        decoded
            ]
        , describe "threshold editor in settings"
            [ test "editing the draft does not change saved thresholds" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "2,5" ] (baseModel "osyp")

                        june =
                            List.filter (\row -> row.month == 6) model.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal VarroaThresholds.defaults m.varroaThresholds
                        , \_ -> Expect.equal (Just "2,5") (List.head june |> Maybe.map .osypSafe)
                        , \m -> Expect.equal Nothing m.varroaThresholdError
                        ]
                        model
            , test "saving valid thresholds updates saved values, draft and notice" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "2,5"
                                , SaveVarroaThresholds
                                ]
                                (baseModel "osyp")

                        june =
                            List.filter (\row -> row.month == 6) model.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal 5 (round (VarroaThresholds.monthValue "osyp" "safe" 6 m.varroaThresholds * 2))
                        , \m -> Expect.equal Nothing m.varroaThresholdError
                        , \m -> Expect.equal (Just "Zapisano progi.") m.varroaThresholdNotice
                        , \_ -> Expect.equal (Just "2,5") (List.head june |> Maybe.map .osypSafe)
                        ]
                        model
            , test "saving with safe above alarm keeps saved thresholds and shows an error" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "5"
                                , UpdateVarroaThresholdDraft 6 "osyp" "alarm" "3"
                                , SaveVarroaThresholds
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal VarroaThresholds.defaults m.varroaThresholds
                        , \m -> Expect.equal True (m.varroaThresholdError /= Nothing)
                        , \m -> Expect.equal Nothing m.varroaThresholdNotice
                        ]
                        model
            , test "saving with a non-numeric draft value shows an error" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaThresholdDraft 6 "na100pszczol" "safe" "abc"
                                , SaveVarroaThresholds
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal True (model.varroaThresholdError /= Nothing && model.varroaThresholds == VarroaThresholds.defaults)
            , test "restoring defaults refills only the draft" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "9"
                                , RestoreDefaultVarroaThresholds
                                ]
                                (baseModel "osyp")

                        june =
                            List.filter (\row -> row.month == 6) model.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal VarroaThresholds.defaults m.varroaThresholds
                        , \_ -> Expect.equal (Just "2") (List.head june |> Maybe.map .osypSafe)
                        ]
                        model
            , test "threshold tables are collapsed again after collapsing the settings section" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ ToggleSettingsSection SectionMonitorowanieWarrozy
                                , ToggleVarroaThresholdTable "osyp"
                                , ToggleSettingsSection SectionMonitorowanieWarrozy
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal [] model.varroaThresholdTablesExpanded
            , test "draft cannot be edited while varroa monitoring is disabled" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "9" ]
                                { base | enableVarroaMonitoring = False }

                        june =
                            List.filter (\row -> row.month == 6) model.varroaThresholdDraft
                    in
                    Expect.equal (Just "2") (List.head june |> Maybe.map .osypSafe)
            ]
        , describe "thresholds on the chart"
            [ test "y axis includes the alarm threshold above all measurements" <|
                \_ ->
                    let
                        measurements =
                            [ { hiveId = "h-1"
                              , hiveName = "Ul 1"
                              , measurements = [ { date = "2026-06-01", result = 1 }, { date = "2026-06-15", result = 1 } ]
                              }
                            ]
                    in
                    thresholdChartHtml VarroaThresholds.defaults measurements
                        |> Query.fromHtml
                        |> Query.has [ byTestId "varroa-axis-y-tick", Selector.text "5" ]
            , test "chart shows threshold lines, zones, legend entries and description" <|
                \_ ->
                    let
                        measurements =
                            [ { hiveId = "h-1"
                              , hiveName = "Ul 1"
                              , measurements = [ { date = "2026-06-01", result = 2 }, { date = "2026-06-15", result = 2.5 } ]
                              }
                            ]

                        query =
                            Query.fromHtml (thresholdChartHtml VarroaThresholds.defaults measurements)
                    in
                    Expect.all
                        [ \_ ->
                            query
                                |> Query.has [ byTestId "varroa-threshold-safe-line" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-threshold-alarm-line" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-threshold-zone-safe" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-threshold-zone-warning" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-threshold-zone-danger" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-legend-threshold-safe", Selector.text "Bezpieczny próg porażenia (szt./dzień)" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-legend-zone-danger", Selector.text "Strefa ryzyka" ]
                        , \_ ->
                            query
                                |> Query.has [ byTestId "varroa-chart-description", Selector.text "wspólne dla wszystkich pasieczysk" ]
                        ]
                        ()
            , test "threshold legend entries are hidden for empty chart data" <|
                \_ ->
                    thresholdChartHtml VarroaThresholds.defaults []
                        |> Query.fromHtml
                        |> Query.hasNot [ byTestId "varroa-legend-threshold-safe" ]
            , test "thresholds do not change the hidden data table" <|
                \_ ->
                    let
                        measurements =
                            [ { hiveId = "h-1"
                              , hiveName = "Ul 1"
                              , measurements = [ { date = "2026-06-01", result = 2 }, { date = "2026-06-15", result = 2.5 } ]
                              }
                            ]

                        highThresholds =
                            { osyp = { safe = [ 50, 50, 50, 50, 50, 50, 50, 50, 50 ], alarm = [ 60, 60, 60, 60, 60, 60, 60, 60, 60 ] }
                            , na100pszczol = VarroaThresholds.defaults.na100pszczol
                            }

                        tableHas thresholds =
                            (thresholdChartHtml thresholds measurements
                                |> Query.fromHtml
                                |> Query.has [ byTestId "varroa-data-table", Selector.text "2026-06-15" ]
                            )
                    in
                    Expect.all
                        [ \_ -> tableHas VarroaThresholds.defaults
                        , \_ -> tableHas highThresholds
                        ]
                        ()
            ]
        , describe "treatment efficacy"
            (let
                noteWith txt =
                    { id = "note-t1"
                    , text = txt
                    , authorId = "user-1"
                    , authorEmail = "user@example.test"
                    , timestamp = ""
                    , timestampEpoch = 0
                    , timestampDate = ""
                    , tags = [ "varroa" ]
                    }

                dropTreatmentNote stage insertion removal mites result =
                    noteWith (VarroaMeasurement.formatNoteOsyp insertion removal mites result ++ "\n[LECZENIE] " ++ stage)

                powderTreatmentNote stage date mites result =
                    noteWith (VarroaMeasurement.formatNotePowder date 300 mites result ++ "\n[LECZENIE] " ++ stage)

                beforeNote =
                    dropTreatmentNote "przed" "2026-06-01" "2026-06-08" 84 12

                afterNote =
                    dropTreatmentNote "po" "2026-06-10" "2026-06-17" 21 3

                panelHtml notes method =
                    let
                        base =
                            baseModel method
                    in
                    VarroaPanel.varroaMonitoringPanel (translationsFor PL).hiveDetail
                        { base | notes = notes, hiveDetailTab = VarroaTab }
                        baseHive
                        "apiary-1"
                        method
             in
             [ test "efficacy percent reduces, stays and can go negative" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaTreatment.efficacyPercent 12 3 |> Expect.equal (Just 75)
                        , \_ -> VarroaTreatment.efficacyPercent 12 12 |> Expect.equal (Just 0)
                        , \_ -> VarroaTreatment.efficacyPercent 12 15 |> Expect.equal (Just (-25))
                        , \_ -> VarroaTreatment.efficacyPercent 3 1 |> Expect.equal (Just 67)
                        , \_ -> VarroaTreatment.efficacyPercent 0 0 |> Expect.equal Nothing
                        , \_ -> VarroaTreatment.efficacyPercent 0 5 |> Expect.equal Nothing
                        ]
                        ()
             , test "treatment notes round-trip with stage, method, date and result" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            VarroaTreatment.parseNote beforeNote
                                |> Expect.equal (Just { stage = VarroaTreatment.BeforeTreatment, method = "osyp", date = "2026-06-08", result = 12 })
                        , \_ ->
                            VarroaTreatment.parseNote afterNote
                                |> Expect.equal (Just { stage = VarroaTreatment.AfterTreatment, method = "osyp", date = "2026-06-17", result = 3 })
                        , \_ ->
                            VarroaTreatment.parseNote (powderTreatmentNote "przed" "2026-06-08" 15 5)
                                |> Expect.equal (Just { stage = VarroaTreatment.BeforeTreatment, method = "na100pszczol", date = "2026-06-08", result = 5 })
                        , \_ ->
                            VarroaTreatment.parseNote (noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-01" "2026-06-08" 84 12))
                                |> Expect.equal Nothing
                        ]
                        ()
             , test "plain varroa notes without a treatment stage stay on the chart but are not treatment measurements" <|
                \_ ->
                    let
                        plain =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-01" "2026-06-08" 84 12)
                    in
                    Expect.all
                        [ \_ -> VarroaMeasurement.parseNote plain |> Expect.equal (Just { date = "2026-06-08", result = 12 })
                        , \_ -> VarroaTreatment.measurementsFromNotes [ plain ] |> Expect.equal []
                        ]
                        ()
             , test "latest pair pairs the newest after measurement with the preceding before measurement" <|
                \_ ->
                    let
                        measurements =
                            VarroaTreatment.measurementsFromNotes [ beforeNote, afterNote ]

                        pair =
                            VarroaTreatment.latestPair measurements
                    in
                    Expect.all
                        [ \_ -> pair |> Maybe.map .before |> Maybe.map .date |> Expect.equal (Just "2026-06-08")
                        , \_ -> pair |> Maybe.map .after |> Maybe.map .date |> Expect.equal (Just "2026-06-17")
                        , \_ -> pair |> Maybe.andThen VarroaTreatment.efficacyForPair |> Expect.equal (Just 75)
                        ]
                        ()
             , test "latest pair picks the most recent treatment cycle" <|
                \_ ->
                    let
                        before2 =
                            dropTreatmentNote "przed" "2026-07-01" "2026-07-08" 70 10

                        after2 =
                            dropTreatmentNote "po" "2026-07-10" "2026-07-17" 14 2

                        pair =
                            VarroaTreatment.latestPair (VarroaTreatment.measurementsFromNotes [ beforeNote, afterNote, before2, after2 ])
                    in
                    Expect.all
                        [ \_ -> pair |> Maybe.map .before |> Maybe.map .date |> Expect.equal (Just "2026-07-08")
                        , \_ -> pair |> Maybe.map .after |> Maybe.map .date |> Expect.equal (Just "2026-07-17")
                        , \_ -> pair |> Maybe.andThen VarroaTreatment.efficacyForPair |> Expect.equal (Just 80)
                        ]
                        ()
             , test "no pair without a before measurement or across different methods" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaTreatment.latestPair (VarroaTreatment.measurementsFromNotes [ afterNote ]) |> Expect.equal Nothing
                        , \_ ->
                            VarroaTreatment.latestPair (VarroaTreatment.measurementsFromNotes [ beforeNote, powderTreatmentNote "po" "2026-06-17" 9 3 ])
                                |> Expect.equal Nothing
                        , \_ ->
                            VarroaTreatment.latestPair (VarroaTreatment.measurementsFromNotes [ dropTreatmentNote "przed" "2026-06-10" "2026-06-17" 84 12, dropTreatmentNote "po" "2026-06-01" "2026-06-08" 21 3 ])
                                |> Expect.equal Nothing
                        ]
                        ()
             , test "buildMeasurement writes a standard varroa note with the treatment stage" <|
                \_ ->
                    case VarroaTreatment.buildMeasurement VarroaTreatment.BeforeTreatment "osyp" "2026-06-01" "2026-06-08" "84" 0 "2026-06-20" of
                        Ok built ->
                            Expect.all
                                [ \_ -> Expect.equal 12 built.result
                                , \_ -> Expect.equal "2026-06-08" built.date
                                , \_ -> Expect.equal True (String.contains "[BeeLog warroza v1]" built.text)
                                , \_ -> Expect.equal True (String.contains "[WYNIK] 12" built.text)
                                , \_ -> Expect.equal True (String.contains "[LECZENIE] przed" built.text)
                                , \_ -> VarroaTreatment.parseNote (noteWith built.text) |> Expect.equal (Just { stage = VarroaTreatment.BeforeTreatment, method = "osyp", date = "2026-06-08", result = 12 })
                                ]
                                ()

                        Err error ->
                            Expect.fail ("unexpected error: " ++ Debug.toString error)
             , test "buildMeasurement rejects invalid treatment measurements" <|
                \_ ->
                    Expect.all
                        [ \_ -> VarroaTreatment.buildMeasurement VarroaTreatment.BeforeTreatment "osyp" "2026-06-01" "2026-06-08" "-1" 0 "2026-06-20" |> Expect.equal (Err VarroaTreatment.NegativeMites)
                        , \_ -> VarroaTreatment.buildMeasurement VarroaTreatment.BeforeTreatment "osyp" "2026-06-01" "2026-06-01" "10" 0 "2026-06-20" |> Expect.equal (Err VarroaTreatment.ZeroDayPeriod)
                        , \_ -> VarroaTreatment.buildMeasurement VarroaTreatment.BeforeTreatment "osyp" "2026-06-01" "2026-06-08" "10" 0 "2026-06-05" |> Expect.equal (Err VarroaTreatment.FutureDates)
                        , \_ -> VarroaTreatment.buildMeasurement VarroaTreatment.AfterTreatment "na100pszczol" "2026-06-10" "" "5" 0 "2026-06-20" |> Expect.equal (Err VarroaTreatment.MissingBeeCount)
                        , \_ -> VarroaTreatment.buildMeasurement VarroaTreatment.BeforeTreatment "osyp" "2026-06-01" "2026-06-08" "abc" 0 "2026-06-20" |> Expect.equal (Err VarroaTreatment.InvalidMiteCount)
                        ]
                        ()
             , test "saving the after measurement without a before measurement is blocked" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaTreatmentField "po" "insertionDate" "2026-06-10"
                                , UpdateVarroaTreatmentField "po" "removalDate" "2026-06-17"
                                , UpdateVarroaTreatmentField "po" "miteCount" "21"
                                , SaveVarroaTreatmentMeasurement "apiary-1" "h-1" "po"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal (Just "Najpierw zarejestruj pomiar przed zabiegiem.") m.varroaTreatmentError
                        , \m -> Expect.equal Nothing m.varroaTreatmentPendingStage
                        ]
                        model
             , test "saving the before measurement marks it pending without an error" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ UpdateVarroaTreatmentField "przed" "insertionDate" "2026-06-01"
                                , UpdateVarroaTreatmentField "przed" "removalDate" "2026-06-08"
                                , UpdateVarroaTreatmentField "przed" "miteCount" "84"
                                , SaveVarroaTreatmentMeasurement "apiary-1" "h-1" "przed"
                                ]
                                (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.varroaTreatmentError
                        , \m -> Expect.equal (Just "przed") m.varroaTreatmentPendingStage
                        ]
                        model
             , test "saving the after measurement works once a before note exists" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs
                                [ UpdateVarroaTreatmentField "po" "insertionDate" "2026-06-10"
                                , UpdateVarroaTreatmentField "po" "removalDate" "2026-06-17"
                                , UpdateVarroaTreatmentField "po" "miteCount" "21"
                                , SaveVarroaTreatmentMeasurement "apiary-1" "h-1" "po"
                                ]
                                { base | notes = [ beforeNote ], currentDate = "2026-06-20" }
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.varroaTreatmentError
                        , \m -> Expect.equal (Just "po") m.varroaTreatmentPendingStage
                        ]
                        model
             , test "after measurement dated before the before measurement is blocked" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs
                                [ UpdateVarroaTreatmentField "po" "insertionDate" "2026-06-01"
                                , UpdateVarroaTreatmentField "po" "removalDate" "2026-06-03"
                                , UpdateVarroaTreatmentField "po" "miteCount" "21"
                                , SaveVarroaTreatmentMeasurement "apiary-1" "h-1" "po"
                                ]
                                { base | notes = [ beforeNote ], currentDate = "2026-06-20" }
                    in
                    Expect.all
                        [ \m -> Expect.equal True (m.varroaTreatmentError /= Nothing)
                        , \m -> Expect.equal Nothing m.varroaTreatmentPendingStage
                        ]
                        model
             , test "saved callback clears the pending stage form and shows a notice" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs [ VarroaMeasurementSaved { apiaryId = "apiary-1", hiveId = "h-1" } ]
                                { base
                                    | varroaTreatmentPendingStage = Just "po"
                                    , varroaTreatmentAfterInsertionDate = "2026-06-10"
                                    , varroaTreatmentAfterMiteCount = "21"
                                }
                    in
                    Expect.all
                        [ \m -> Expect.equal "" m.varroaTreatmentAfterInsertionDate
                        , \m -> Expect.equal "" m.varroaTreatmentAfterMiteCount
                        , \m -> Expect.equal Nothing m.varroaTreatmentPendingStage
                        , \m -> Expect.equal (Just "Zapisano pomiar po zabiegu.") m.varroaTreatmentNotice
                        ]
                        model
             , test "panel shows the computed efficacy for a complete pair" <|
                \_ ->
                    panelHtml [ beforeNote, afterNote ] "osyp"
                        |> Query.fromHtml
                        |> Query.has [ byTestId "varroa-treatment-efficacy-result", Selector.text "Skuteczność leczenia: 75%" ]
             , test "panel requires the before measurement before the after form is usable" <|
                \_ ->
                    let
                        query =
                            Query.fromHtml (panelHtml [] "osyp")
                    in
                    Expect.all
                        [ \_ -> Query.has [ byTestId "varroa-treatment-after-hint", Selector.text "Najpierw zarejestruj pomiar przed zabiegiem." ] query
                        , \_ -> Query.hasNot [ byTestId "varroa-treatment-efficacy-result" ] query
                        , \_ -> Query.has [ byTestId "varroa-treatment-after-save", Selector.text "Zapisz pomiar po zabiegu" ] query
                        ]
                        ()
             , test "panel shows the before measurement and asks for the after measurement" <|
                \_ ->
                    let
                        query =
                            Query.fromHtml (panelHtml [ beforeNote ] "osyp")
                    in
                    Expect.all
                        [ \_ -> Query.has [ byTestId "varroa-treatment-before-summary", Selector.text "2026-06-08" ] query
                        , \_ -> Query.has [ byTestId "varroa-treatment-after-summary", Selector.text "Brak pomiaru po zabiegu." ] query
                        , \_ -> Query.hasNot [ byTestId "varroa-treatment-efficacy-result" ] query
                        ]
                        ()
             , test "panel explains that efficacy cannot be computed from a zero before measurement" <|
                \_ ->
                    let
                        zeroBefore =
                            dropTreatmentNote "przed" "2026-06-01" "2026-06-08" 0 0

                        zeroAfter =
                            dropTreatmentNote "po" "2026-06-10" "2026-06-17" 0 0
                    in
                    panelHtml [ zeroBefore, zeroAfter ] "osyp"
                        |> Query.fromHtml
                        |> Query.has [ byTestId "varroa-treatment-efficacy-result", Selector.text "Nie można wyliczyć skuteczności, ponieważ pomiar przed zabiegiem wynosi 0." ]
             ]
            )
        , describe "chart method preview selector"
            [ test "selecting a chart method sets only the preview override" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs [ SelectVarroaChartMethod "na100pszczol" ] base

                        apiaryMethod =
                            List.head model.apiaries |> Maybe.map .varroaMonitoringMethod
                    in
                    Expect.all
                        [ \m -> Expect.equal (Just "na100pszczol") m.varroaChartMethod
                        , \_ -> Expect.equal (Just "osyp") apiaryMethod
                        ]
                        model
            , test "invalid or legacy wszystkie preview method falls back to osyp" <|
                \_ ->
                    let
                        modelBogus =
                            applyMsgs [ SelectVarroaChartMethod "bogus" ] (baseModel "na100pszczol")

                        modelWszystkie =
                            applyMsgs [ SelectVarroaChartMethod "wszystkie" ] (baseModel "na100pszczol")
                    in
                    Expect.all
                        [ \_ -> Expect.equal (Just "osyp") modelBogus.varroaChartMethod
                        , \_ -> Expect.equal (Just "osyp") modelWszystkie.varroaChartMethod
                        ]
                        ()
            , test "entering the varroa subview resets the preview override" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ SelectVarroaChartMethod "na100pszczol"
                                , ToggleVarroaSubView "apiary-1" CHSubViewVarroa
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal Nothing model.varroaChartMethod
            , test "changing the apiary method clears the preview override" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ SelectVarroaChartMethod "osyp"
                                , SetApiaryVarroaMethod "apiary-1" "na100pszczol"
                                ]
                                (applyMsgs [ VarroaWholeSeason ] (baseModel "na100pszczol"))

                        model2 =
                            applyMsgs [ SelectVarroaChartMethod "osyp", SetApiaryVarroaMethod "apiary-1" "na100pszczol" ] (baseModel "osyp")
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.varroaChartMethod
                        , \_ -> Expect.equal (Just "na100pszczol") (List.head model2.apiaries |> Maybe.map .varroaMonitoringMethod)
                        ]
                        model
            , test "chart renders method options with the current method pressed" <|
                \_ ->
                    let
                        measurements =
                            [ { hiveId = "h-1"
                               , hiveName = "Ul 1"
                               , measurements = [ { date = "2026-06-01", result = 2 } ]
                               }
                            ]

                        query =
                            Query.fromHtml (thresholdChartHtml VarroaThresholds.defaults measurements)
                    in
                    Expect.all
                        [ \_ -> Query.has [ byTestId "varroa-method-option-osyp", Selector.text "Naturalny osyp (szt./dzień)" ] query
                        , \_ -> Query.has [ byTestId "varroa-method-option-na100pszczol", Selector.text "Test pudrowy (roztocze na 100 pszczół)" ] query
                        ]
                        ()
            , test "varroa info icon includes chart description and other-method points do not trigger ignored count" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            { base
                                | commercialHiveSubView = CHSubViewVarroa
                                , varroaLoadedApiaryId = Just "apiary-1"
                                , varroaMeasurements =
                                    [ { hiveId = "h-1"
                                      , hiveName = "Ul 1"
                                      , measurements =
                                            [ { date = "2026-06-01", result = 2, method = "osyp" }
                                            , { date = "2026-06-05", result = 4, method = "na100pszczol" }
                                            ]
                                      }
                                    ]
                                , varroaIgnoredCount = 0
                            }

                        user =
                            { uid = "user-1", email = "user@example.test" }

                        t =
                            (translationsFor PL).commercialHives

                        query =
                            Query.fromHtml (PasieczyskoTowarowe.hiveListView t user { apiaryId = "apiary-1", apiaryName = "Pasieka 1" } model)

                        modelWithInvalid =
                            { model | varroaIgnoredCount = 1 }

                        queryWithInvalid =
                            Query.fromHtml (PasieczyskoTowarowe.hiveListView t user { apiaryId = "apiary-1", apiaryName = "Pasieka 1" } modelWithInvalid)
                    in
                    Expect.all
                        [ \_ ->
                            query
                                |> Query.find [ byTestId "varroa-chart-info" ]
                                |> Query.has
                                    [ Selector.attribute (Attr.attribute "title" "Wykres zbiera pomiary warrozy ze wszystkich uli tej pasieki. Nowy pomiar dodasz w karcie ula, w sekcji „Monitorowanie warrozy”. Wszystkie serie widoczne. Oczekiwane podwojenie populacji to 3–4 tygodnie. Kliknij nazwę ula w legendzie, aby filtrować. Zielone i czerwone linie oraz strefy pokazują bezpieczny i alarmowy próg porażenia z Ustawień (wspólne dla wszystkich pasieczysk), interpolowane między miesiącami.")
                                    ]
                        , \_ ->
                            query
                                |> Query.findAll [ byTestId "varroa-ignored-count" ]
                                |> Query.count (Expect.equal 0)
                        , \_ ->
                            queryWithInvalid
                                |> Query.has [ byTestId "varroa-ignored-count", Selector.text "Pominięto 1 pomiarów o nieprawidłowym formacie." ]
                        ]
                        ()
            ]
        ]
