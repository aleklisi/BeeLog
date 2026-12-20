module VarroaTest exposing (suite)

import ModelUpdate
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
import Varroa.TreatmentForm as VarroaTreatmentForm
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
    , queen = { hasOpalit = False, color = "biały", number = "", breedLine = "" }
    , pollenTrap = "brak"
    , pollenTrapSince = ""
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy = []
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = True
    , isActive = True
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
    , pollenBottomTrapIntervalDays = 2
    , pollenTopTrapIntervalDays = 7
    , pollenTrappingEnabled = False
    }


baseModel : String -> Model
baseModel method =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateConfig (\sliceConfigUpdate500 -> { sliceConfigUpdate500 | enableVarroaMonitoring = True }) (ModelUpdate.updateData (\sliceDataUpdate427 -> { sliceDataUpdate427 | hives = [ baseHive ], apiaries = [ baseApiary method ] }) (ModelUpdate.updateShell (\sliceShellUpdate932 -> { sliceShellUpdate932 | currentDate = "2026-06-10", authState = LoggedIn { uid = "user-1", email = "user@example.test" }, viewState = HiveDetailView { apiaryId = "apiary-1", hiveId = "h-1", hiveName = "Ul 1" } }) (model))))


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
        , treatments = []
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
treatmentChartHtml :
    Maybe String
    ->
        List
            { hiveId : String
            , hiveName : String
            , label : String
            , dateFrom : String
            , dateTo : Maybe String
            }
    -> Html Msg
treatmentChartHtml selectedHiveId treatments =
    VarroaChart.chartView
        { apiaryId = "apiary-1"
        , hives = [ baseHive, { baseHive | id = "h-2", name = "Ul 2" } ]
        , measurements =
            [ { hiveId = "h-1", hiveName = "Ul 1", measurements = [ { date = "2026-06-01", result = 2, method = "osyp" }, { date = "2026-06-15", result = 2.5, method = "osyp" } ] } ]
        , treatments = treatments
        , selectedHiveId = selectedHiveId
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
        , thresholds = VarroaThresholds.defaults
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
                        [ \m -> Expect.equal CHSubViewVarroa m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal (Just "apiary-1") m.commercialHive.varroaLoadedApiaryId
                        , \m -> Expect.equal True m.commercialHive.varroaLoading
                        , \m -> Expect.equal Nothing m.commercialHive.varroaSelectedHiveId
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
                        |> .commercialHive
                        |> .varroaLoading
                        |> Expect.equal False
            , test "selecting empty hive id clears chart filter" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SelectVarroaHive "h-1", SelectVarroaHive "" ] (baseModel "osyp")
                    in
                    Expect.equal Nothing model.commercialHive.varroaSelectedHiveId
            , test "selecting a hive filters the chart to that hive" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SelectVarroaHive "h-1" ] (baseModel "osyp")
                    in
                    Expect.equal (Just "h-1") model.commercialHive.varroaSelectedHiveId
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
                                 ModelUpdate.updateCommercialHive (\commercialHive -> { commercialHive | varroaLoading = True }) base
                                )
                    in
                    Expect.all
                        [ \m -> Expect.equal payload.hives m.commercialHive.varroaMeasurements
                        , \m -> Expect.equal 1 m.commercialHive.varroaIgnoredCount
                        , \m -> Expect.equal False m.commercialHive.varroaLoading
                        , \m -> Expect.equal (Just "apiary-1") m.commercialHive.varroaLoadedApiaryId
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
                        [ \m -> Expect.equal "2026-05-01" m.commercialHive.varroaChartDateFrom
                        , \m -> Expect.equal "2026-05-31" m.commercialHive.varroaChartDateTo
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
                        [ \m -> Expect.equal "" m.commercialHive.varroaChartDateFrom
                        , \m -> Expect.equal "" m.commercialHive.varroaChartDateTo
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
                    Expect.equal "" model.commercialHive.varroaChartDateFrom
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
                        [ \m -> Expect.equal Nothing m.commercialHive.varroaFormError
                        , \m -> Expect.equal "12 roztoczy/dzień" m.commercialHive.varroaFormResultPreview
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                                 ModelUpdate.updateData (\data -> { data | hives = [ { baseHive | varroaMonitoringEnabled = False } ] }) base
                                )
                    in
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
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
                        [ \m -> Expect.equal Nothing m.commercialHive.varroaFormError
                        , \m -> Expect.equal "2 %" m.commercialHive.varroaFormResultPreview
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
                    Expect.equal True (model.commercialHive.varroaFormError /= Nothing)
            ]
        , describe "method selection in hive card"
            [ test "selecting powder method in the hive card updates the apiary method" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "na100pszczol" ] (baseModel "osyp")
                    in
                    Expect.equal "na100pszczol"
                        (List.head model.data.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
            , test "unknown method falls back to natural drop" <|
                \_ ->
                    let
                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "nieznana" ] (baseModel "na100pszczol")
                    in
                    Expect.equal "osyp"
                        (List.head model.data.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
            , test "method cannot be changed for a mating apiary" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        matingApiary =
                            baseApiary "osyp"

                        model =
                            applyMsgs [ SetApiaryVarroaMethod "apiary-1" "na100pszczol" ]
                                (ModelUpdate.updateData (\data -> { data | apiaries = [ { matingApiary | apiaryType = "trutowisko" } ] }) base)
                    in
                    Expect.equal "osyp"
                        (List.head model.data.apiaries |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "")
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
                                (ModelUpdate.updateData (\data -> { data | hives = [ unmonitored ] }) base)
                    in
                    Expect.equal True
                        (List.head model.data.hives |> Maybe.map .varroaMonitoringEnabled |> Maybe.withDefault False)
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
                    , stripsRemoved = False
                    , stripsRemovedDate = ""
                    }
            in
            [ test "natural drop note round-trips" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-01" "2026-06-06" 60 12))
                        |> Expect.equal (Just { date = "2026-06-06", result = 12, method = "osyp" })
            , test "powder note round-trips" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith (VarroaMeasurement.formatNotePowder "2026-06-01" 300 5 2))
                        |> Expect.equal (Just { date = "2026-06-01", result = 2, method = "na100pszczol" })
            , test "parser tolerates whitespace and a decimal comma" <|
                \_ ->
                    VarroaMeasurement.parseNote
                        (noteWith "  [BeeLog warroza v1]  \n [METODA]  na100pszczol \n [DATA] 2026-06-01 \n [ROZTOCZE] 3,5 \n [WYNIK] 3,5  ")
                        |> Expect.equal (Just { date = "2026-06-01", result = 3.5, method = "na100pszczol" })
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
                            List.filter (\row -> row.month == 6) model.settings.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal VarroaThresholds.defaults m.config.varroaThresholds
                        , \_ -> Expect.equal (Just "2,5") (List.head june |> Maybe.map .osypSafe)
                        , \m -> Expect.equal Nothing m.settings.varroaThresholdError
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
                            List.filter (\row -> row.month == 6) model.settings.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal 5 (round (VarroaThresholds.monthValue "osyp" "safe" 6 m.config.varroaThresholds * 2))
                        , \m -> Expect.equal Nothing m.settings.varroaThresholdError
                        , \m -> Expect.equal (Just "Zapisano progi.") m.settings.varroaThresholdNotice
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
                        [ \m -> Expect.equal VarroaThresholds.defaults m.config.varroaThresholds
                        , \m -> Expect.equal True (m.settings.varroaThresholdError /= Nothing)
                        , \m -> Expect.equal Nothing m.settings.varroaThresholdNotice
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
                    Expect.equal True (model.settings.varroaThresholdError /= Nothing && model.config.varroaThresholds == VarroaThresholds.defaults)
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
                            List.filter (\row -> row.month == 6) model.settings.varroaThresholdDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal VarroaThresholds.defaults m.config.varroaThresholds
                        , \_ -> Expect.equal (Just "2") (List.head june |> Maybe.map .osypSafe)
                        ]
                        model
            , test "switching settings tabs preserves expanded threshold tables" <|
                \_ ->
                    let
                        model =
                            applyMsgs
                                [ SwitchSettingsTab TabVarroaMonitoring
                                , ToggleVarroaThresholdTable "osyp"
                                , SwitchSettingsTab TabGeneral
                                ]
                                (baseModel "osyp")
                    in
                    Expect.equal [ "osyp" ] model.settings.varroaThresholdTablesExpanded
            , test "draft cannot be edited while varroa monitoring is disabled" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs [ UpdateVarroaThresholdDraft 6 "osyp" "safe" "9" ]
                                (ModelUpdate.updateConfig (\config -> { config | enableVarroaMonitoring = False }) base)

                        june =
                            List.filter (\row -> row.month == 6) model.settings.varroaThresholdDraft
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
                    , stripsRemoved = False
                    , stripsRemovedDate = ""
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
                        (ModelUpdate.updateData (\data -> { data | notes = notes }) (ModelUpdate.updateHiveDetail (\hiveDetail -> { hiveDetail | hiveDetailTab = VarroaTab }) base))
                        baseHive
                        "apiary-1"
                        method
             in
             [ test "efficacyForTreatment pairs closest same-method measurements and ignores same-day points" <|
                \_ ->
                    let
                        measurement date result method =
                            { date = date, result = result, method = method }

                        effectiveness =
                            VarroaTreatment.efficacyForTreatment
                                { dateFrom = "2026-06-10", dateTo = Just "2026-06-12" }
                                [ measurement "2026-06-05" 20 "osyp"
                                , measurement "2026-06-10" 50 "osyp"
                                , measurement "2026-06-11" 40 "osyp"
                                , measurement "2026-06-12" 35 "osyp"
                                , measurement "2026-06-15" 2 "osyp"
                                ]
                    in
                    Expect.all
                        [ \r -> Expect.equal (Maybe.map .date r.before) (Just "2026-06-05")
                        , \r -> Expect.equal (Maybe.map .date r.after) (Just "2026-06-15")
                        , \r -> Expect.equal r.percent (Just 90)
                        ]
                        effectiveness
             , test "efficacyForTreatment considers each method separately and picks the closest valid pair" <|
                \_ ->
                    let
                        measurement date result method =
                            { date = date, result = result, method = method }

                        effectiveness =
                            VarroaTreatment.efficacyForTreatment
                                { dateFrom = "2026-06-10", dateTo = Nothing }
                                [ measurement "2026-06-01" 30 "osyp"
                                , measurement "2026-06-14" 4 "osyp"
                                , measurement "2026-06-09" 10 "na100pszczol"
                                , measurement "2026-06-11" 8 "na100pszczol"
                                ]
                    in
                    Expect.all
                        [ \r -> Expect.equal (Maybe.map .method r.before) (Just "na100pszczol")
                        , \r -> Expect.equal (Maybe.map .result r.before) (Just 10)
                        , \r -> Expect.equal (Maybe.map .result r.after) (Just 8)
                        , \r -> Expect.equal r.percent (Just 20)
                        ]
                        effectiveness
             , test "efficacy percent reduces, stays and can go negative" <|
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
             , test "panel shows computed efficacy from closest before and after measurements" <|
                \_ ->
                    let
                        treatment =
                            noteWith (VarroaTreatmentForm.buildNoteText
                                { treatmentType = VarroaTreatmentForm.Apiwarol
                                , dateFrom = "2026-06-01"
                                , dateTo = Just "2026-06-08"
                                , amount = Nothing
                                , unit = Nothing
                                })
                        beforeMeasurement =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-05-25" "2026-05-30" 84 12)
                        afterMeasurement =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-10" "2026-06-17" 21 3)
                    in
                    panelHtml [ treatment, beforeMeasurement, afterMeasurement ] "osyp"
                        |> Query.fromHtml
                        |> Query.has [ Selector.text "Skuteczność: 75%" ]
             , test "panel does not show efficacy when there are no measurements" <|
                \_ ->
                    let
                        treatment =
                            noteWith (VarroaTreatmentForm.buildNoteText
                                { treatmentType = VarroaTreatmentForm.Apiwarol
                                , dateFrom = "2026-06-01"
                                , dateTo = Just "2026-06-08"
                                , amount = Nothing
                                , unit = Nothing
                                })
                        query =
                            Query.fromHtml (panelHtml [ treatment ] "osyp")
                    in
                    Expect.all
                        [ \_ -> Query.hasNot [ Selector.text "Skuteczność: 75%" ] query
                        ]
                        ()
             , test "panel shows cannot compute when before measurement is zero" <|
                \_ ->
                    let
                        treatment =
                            noteWith (VarroaTreatmentForm.buildNoteText
                                { treatmentType = VarroaTreatmentForm.Apiwarol
                                , dateFrom = "2026-06-01"
                                , dateTo = Just "2026-06-08"
                                , amount = Nothing
                                , unit = Nothing
                                })
                        beforeZero =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-05-25" "2026-05-30" 0 0)
                        afterMeasurement =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-06-10" "2026-06-17" 21 3)
                    in
                    panelHtml [ treatment, beforeZero, afterMeasurement ] "osyp"
                        |> Query.fromHtml
                        |> Query.has [ Selector.text "Nie można wyliczyć redukcji, ponieważ pomiar przed zabiegiem wynosi 0." ]
             , test "panel shows method mismatch when before and after use different methods" <|
                \_ ->
                    let
                        treatment =
                            noteWith (VarroaTreatmentForm.buildNoteText
                                { treatmentType = VarroaTreatmentForm.Apiwarol
                                , dateFrom = "2026-06-01"
                                , dateTo = Just "2026-06-08"
                                , amount = Nothing
                                , unit = Nothing
                                })
                        beforeOsyp =
                            noteWith (VarroaMeasurement.formatNoteOsyp "2026-05-25" "2026-05-30" 84 12)
                        afterPowder =
                            noteWith (VarroaMeasurement.formatNotePowder "2026-06-15" 300 21 3)
                    in
                    panelHtml [ treatment, beforeOsyp, afterPowder ] "osyp"
                        |> Query.fromHtml
                        |> Query.has [ Selector.text "Brak pary pomiarów tej samej metody przed i po zabiegu." ]
             ]
            )
        , describe "treatment markers on chart"
            [ test "renders one-day marker and multi-day range with legend entries" <|
                \_ ->
                    let
                        treatments =
                            [ { hiveId = "h-1", hiveName = "Ul 1", label = "Sublimacja kwasu szczawiowego", dateFrom = "2026-06-10", dateTo = Nothing }
                            , { hiveId = "h-1", hiveName = "Ul 1", label = "Zastosowanie pasków", dateFrom = "2026-06-05", dateTo = Just "2026-06-20" }
                            ]

                        query =
                            Query.fromHtml (treatmentChartHtml Nothing treatments)
                    in
                    Expect.all
                        [ \_ -> query |> Query.findAll [ byTestId "varroa-treatment-marker" ] |> Query.count (Expect.equal 1)
                        , \_ -> query |> Query.findAll [ byTestId "varroa-treatment-range" ] |> Query.count (Expect.equal 1)
                        , \_ -> query |> Query.has [ byTestId "varroa-legend-treatment-marker" ]
                        , \_ -> query |> Query.has [ byTestId "varroa-legend-treatment-range" ]
                        ]
                        ()
            , test "does not render treatments outside the selected date range" <|
                \_ ->
                    let
                        treatments =
                            [ { hiveId = "h-1", hiveName = "Ul 1", label = "Sublimacja kwasu szczawiowego", dateFrom = "2026-05-10", dateTo = Nothing }
                            , { hiveId = "h-1", hiveName = "Ul 1", label = "Zastosowanie pasków", dateFrom = "2026-05-05", dateTo = Just "2026-05-20" }
                            ]

                        query =
                            Query.fromHtml (treatmentChartHtml Nothing treatments)
                    in
                    Expect.all
                        [ \_ -> query |> Query.findAll [ byTestId "varroa-treatment-marker" ] |> Query.count (Expect.equal 0)
                        , \_ -> query |> Query.findAll [ byTestId "varroa-treatment-range" ] |> Query.count (Expect.equal 0)
                        , \_ -> query |> Query.hasNot [ byTestId "varroa-legend-treatment-marker" ]
                        , \_ -> query |> Query.hasNot [ byTestId "varroa-legend-treatment-range" ]
                        ]
                        ()
            , test "selected hive filters treatments to that hive" <|
                \_ ->
                    let
                        treatments =
                            [ { hiveId = "h-1", hiveName = "Ul 1", label = "Sublimacja kwasu szczawiowego", dateFrom = "2026-06-10", dateTo = Nothing }
                            , { hiveId = "h-2", hiveName = "Ul 2", label = "Sublimacja kwasu szczawiowego", dateFrom = "2026-06-12", dateTo = Nothing }
                            ]

                        query =
                            Query.fromHtml (treatmentChartHtml (Just "h-2") treatments)
                    in
                    Expect.all
                        [ \_ -> query |> Query.findAll [ byTestId "varroa-treatment-marker" ] |> Query.count (Expect.equal 1)
                        , \_ -> query |> Query.findAll [ byTestId "varroa-treatment-marker", Selector.attribute (Attr.attribute "data-hive-id" "h-2") ] |> Query.count (Expect.equal 1)
                        ]
                        ()
            , test "treatment marker is visible even without measurements in the range" <|
                \_ ->
                    let
                        treatments =
                            [ { hiveId = "h-1", hiveName = "Ul 1", label = "Sublimacja kwasu szczawiowego", dateFrom = "2026-06-10", dateTo = Nothing }
                            ]

                        html =
                            VarroaChart.chartView
                                { apiaryId = "apiary-1"
                                , hives = [ baseHive ]
                                , measurements = [ { hiveId = "h-1", hiveName = "Ul 1", measurements = [] } ]
                                , treatments = treatments
                                , selectedHiveId = Nothing
                                , loading = False
                                , error = Nothing
                                , darkMode = True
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
                                , thresholds = VarroaThresholds.defaults
                                }
                    in
                    Query.fromHtml html
                        |> Query.has [ byTestId "varroa-treatment-marker" ]
            ]
        , describe "chart method preview selector"
            [ test "selecting a chart method sets only the preview override" <|
                \_ ->
                    let
                        base =
                            baseModel "osyp"

                        model =
                            applyMsgs [ SelectVarroaChartMethod "na100pszczol" ] base

                        apiaryMethod =
                            List.head model.data.apiaries |> Maybe.map .varroaMonitoringMethod
                    in
                    Expect.all
                        [ \m -> Expect.equal (Just "na100pszczol") m.commercialHive.varroaChartMethod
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
                        [ \_ -> Expect.equal (Just "osyp") modelBogus.commercialHive.varroaChartMethod
                        , \_ -> Expect.equal (Just "osyp") modelWszystkie.commercialHive.varroaChartMethod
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
                    Expect.equal Nothing model.commercialHive.varroaChartMethod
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
                        [ \m -> Expect.equal Nothing m.commercialHive.varroaChartMethod
                        , \_ -> Expect.equal (Just "na100pszczol") (List.head model2.data.apiaries |> Maybe.map .varroaMonitoringMethod)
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
                            ModelUpdate.updateCommercialHive (\commercialHive ->
                                { commercialHive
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
                                }) base

                        user =
                            { uid = "user-1", email = "user@example.test" }

                        t =
                            (translationsFor PL).commercialHives

                        query =
                            Query.fromHtml (PasieczyskoTowarowe.hiveListView t user { apiaryId = "apiary-1", apiaryName = "Pasieka 1" } model)

                        modelWithInvalid =
                            (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1498 -> { sliceCommercialHiveUpdate1498 | varroaIgnoredCount = 1 }) (model))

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
