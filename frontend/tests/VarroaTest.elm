module VarroaTest exposing (suite)

import Dict
import Expect
import Json.Decode as Decode
import Main exposing (Flags, init, update)
import Test exposing (..)
import Types.Core exposing (..)
import Types.Decoders exposing (decodeHives, decodeVarroaMeasurementsPayload)
import Url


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
