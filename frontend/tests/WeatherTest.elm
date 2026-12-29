module WeatherTest exposing (suite)

import Dict
import Expect
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Json.Decode as Decode
import Json.Encode as Encode
import Main exposing (Flags, init, update)
import ModelUpdate
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Hive exposing (Hive)
import Types.Language exposing (Language(..))
import Types.User exposing (AuthState(..), PublicProfile, User)
import Types.Weather as WeatherTypes
import Url
import Views.HiveNotes exposing (weatherControlsView)
import Views.PrivacyPolicy exposing (privacyPolicyView)
import Weather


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


baseUser : User
baseUser =
    { uid = "user-1", email = "user@example.test" }


profileWithAddress : PublicProfile
profileWithAddress =
    { slug = "apiary-one"
    , displayName = "Apiary One"
    , descriptionMarkdown = ""
    , photoDataUrl = ""
    , addressText = "Kraków, ul. Pszczela 1"
    , phone = ""
    , published = True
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


baseApiary : Apiary
baseApiary =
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
    , varroaMonitoringMethod = "osyp"
    , pollenBottomTrapIntervalDays = 2
    , pollenTopTrapIntervalDays = 7
    , pollenTrappingEnabled = False
    }


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateData (\data -> { data | hives = [ baseHive ], apiaries = [ baseApiary ] }) (ModelUpdate.updatePublicProfile (\publicProfile -> { publicProfile | publicProfile = Just profileWithAddress }) (ModelUpdate.updateShell (\shell -> { shell | currentDate = "2026-06-10", authState = LoggedIn baseUser, language = PL, viewState = HiveDetailView { apiaryId = "apiary-1", hiveId = "h-1", hiveName = "Ul 1" } }) (model))))


applyMsg : Msg -> Model -> Model
applyMsg msg model =
    Tuple.first (update msg model)


applyMsgs : List Msg -> Model -> Model
applyMsgs msgs model =
    List.foldl (\msg current -> applyMsg msg current) model msgs


weatherData : WeatherTypes.WeatherData
weatherData =
    { tempC = 19.4
    , windKmh = 11.2
    , precipMm = 0.04
    , code = 61
    , summary = "Slight rain"
    , city = "Kraków"
    }


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


suite : Test
suite =
    describe "weather context for inspections"
        [ describe "Weather formatting and upsert"
            [ test "formatFixed1 keeps one decimal place including zero and negative values" <|
                \_ ->
                    Expect.equal
                        [ "19.4", "0.0", "10.0", "11.0", "-2.0" ]
                        [ Weather.formatFixed1 19.4
                        , Weather.formatFixed1 0
                        , Weather.formatFixed1 10
                        , Weather.formatFixed1 10.96
                        , Weather.formatFixed1 -2.04
                        ]
            , test "formatLine includes the locality city and uses localized labels" <|
                \_ ->
                    Expect.equal
                        [ "[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm"
                        , "[WEATHER] Kraków: 19.4°C, wind 11 km/h, precip 0.0 mm"
                        ]
                        [ Weather.formatLine PL weatherData
                        , Weather.formatLine EN weatherData
                        ]
            , test "formatLine omits the city prefix when no locality is known" <|
                \_ ->
                    Expect.equal
                        [ "[POGODA] 19.4°C, wiatr 11 km/h, opady 0.0 mm"
                        , "[WEATHER] 19.4°C, wind 11 km/h, precip 0.0 mm"
                        ]
                        [ Weather.formatLine PL { weatherData | city = "" }
                        , Weather.formatLine EN { weatherData | city = "   " }
                        ]
            , test "upsertWeatherLine inserts, updates in place and never duplicates weather lines" <|
                \_ ->
                    let
                        firstLine =
                            "[POGODA] 19.4°C, wiatr 11 km/h, opady 0.0 mm"

                        secondLine =
                            "[POGODA] 21.3°C, wiatr 5 km/h, opady 1.2 mm"

                        inserted =
                            Weather.upsertWeatherLine firstLine ""

                        appended =
                            Weather.upsertWeatherLine firstLine "Przegląd rodzin"

                        updated =
                            Weather.upsertWeatherLine secondLine appended

                        duplicated =
                            Weather.upsertWeatherLine secondLine (appended ++ "\n" ++ firstLine ++ "\n[WEATHER] stara linia")
                    in
                    Expect.all
                        [ \_ -> Expect.equal firstLine inserted
                        , \_ -> Expect.equal ("Przegląd rodzin\n" ++ firstLine) appended
                        , \_ -> Expect.equal ("Przegląd rodzin\n" ++ secondLine) updated
                        , \_ -> Expect.equal ("Przegląd rodzin\n" ++ secondLine) duplicated
                        , \_ -> Expect.equal 1 (List.length (String.indexes "[POGODA]" duplicated))
                        , \_ -> Expect.equal 0 (List.length (String.indexes "[WEATHER]" duplicated))
                        ]
                        ()
            ]
        , describe "Weather response decoding and errors"
            [ test "decodes success and failure payloads" <|
                \_ ->
                    let
                        successJson =
                            """{"target":"note","ok":true,"weather":{"tempC":19.4,"windKmh":11,"precipMm":0,"code":61,"summary":"Slight rain","city":"Kraków"}}"""

                        legacyJson =
                            """{"target":"note","ok":true,"weather":{"tempC":19.4,"windKmh":11,"precipMm":0,"code":61,"summary":"Slight rain"}}"""

                        failureJson =
                            """{"target":"varroa","ok":false,"reason":"offline"}"""

                        missingReasonJson =
                            """{"target":"note","ok":false}"""
                    in
                    Expect.equal
                        [ Ok (WeatherTypes.WeatherResponse "note" (Ok { tempC = 19.4, windKmh = 11, precipMm = 0, code = 61, summary = "Slight rain", city = "Kraków" }))
                        , Ok (WeatherTypes.WeatherResponse "note" (Ok { tempC = 19.4, windKmh = 11, precipMm = 0, code = 61, summary = "Slight rain", city = "" }))
                        , Ok (WeatherTypes.WeatherResponse "varroa" (Err "offline"))
                        , Ok (WeatherTypes.WeatherResponse "note" (Err "network"))
                        ]
                        [ Decode.decodeString WeatherTypes.weatherResponseDecoder successJson
                        , Decode.decodeString WeatherTypes.weatherResponseDecoder legacyJson
                        , Decode.decodeString WeatherTypes.weatherResponseDecoder failureJson
                        , Decode.decodeString WeatherTypes.weatherResponseDecoder missingReasonJson
                        ]
            , test "malformed weather payloads decode to Err without throwing" <|
                \_ ->
                    Expect.equal
                        [ True, True, True ]
                        [ Result.toMaybe (WeatherTypes.decodeWeatherResponse (Encode.string "nope")) == Nothing
                        , Result.toMaybe (WeatherTypes.decodeWeatherResponse (Encode.object [])) == Nothing
                        , Result.toMaybe (WeatherTypes.decodeWeatherResponse (Encode.int 1)) == Nothing
                        ]
            , test "errorMessage returns localized non-blocking warnings" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (String.contains "Możesz nadal zapisać notatkę" (Weather.errorMessage PL "http"))
                        , \_ -> Expect.equal True (String.contains "Brak połączenia" (Weather.errorMessage PL "offline"))
                        , \_ -> Expect.equal True (String.contains "You can still save the note" (Weather.errorMessage EN "timeout"))
                        , \_ -> Expect.equal True (String.contains "Add the apiary address" (Weather.errorMessage EN "no-address"))
                        , \_ -> Expect.equal (Weather.errorMessage PL "coś-nowego") (Weather.errorMessage PL "network")
                        ]
                        ()
            ]
        , describe "Weather update flow in Main"
            [ test "missing apiary address sets an error and does not start loading" <|
                \_ ->
                    let
                        model =
                            ModelUpdate.updatePublicProfile (\publicProfile -> { publicProfile | publicProfile = Nothing }) baseModel

                        next =
                            applyMsg (AddWeather "note" "apiary-1") model
                    in
                    Expect.all
                        [ \_ -> Expect.equal False next.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal (Just "no-address") next.hiveDetail.noteWeatherError
                        ]
                        ()
            , test "note weather request toggles loading and inserts an editable weather line once" <|
                \_ ->
                    let
                        afterClick =
                            applyMsg (AddWeather "note" "apiary-1") baseModel

                        afterSuccess =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "note" (Ok weatherData)))) afterClick

                        updatedData =
                            { weatherData | tempC = 21.3, windKmh = 5.4, precipMm = 1.2 }

                        afterSecondClick =
                            applyMsg (AddWeather "note" "apiary-1") afterSuccess

                        afterSecondSuccess =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "note" (Ok updatedData)))) afterSecondClick
                    in
                    Expect.all
                        [ \_ -> Expect.equal True afterClick.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal Nothing afterClick.hiveDetail.noteWeatherError
                        , \_ -> Expect.equal False afterSuccess.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal (Just "[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm") (Just afterSuccess.hiveDetail.newNoteText)
                        , \_ -> Expect.equal True afterSecondClick.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal "[POGODA] Kraków: 21.3°C, wiatr 5 km/h, opady 1.2 mm" afterSecondSuccess.hiveDetail.newNoteText
                        , \_ -> Expect.equal 1 (List.length (String.indexes "[POGODA]" afterSecondSuccess.hiveDetail.newNoteText))
                        , \_ -> Expect.equal [ "pogoda" ] afterSuccess.hiveDetail.draftNoteTags
                        , \_ -> Expect.equal [ "pogoda" ] afterSecondSuccess.hiveDetail.draftNoteTags
                        ]
                        ()
            , test "note weather failure keeps draft and does not block saving the note" <|
                \_ ->
                    let
                        draftModel =
                            applyMsg (UpdateNewNoteText "Przegląd rodziny") baseModel

                        afterClick =
                            applyMsg (AddWeather "note" "apiary-1") draftModel

                        afterFailure =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "note" (Err "offline")))) afterClick

                        afterSave =
                            applyMsg (SubmitSaveNote "apiary-1" "h-1" afterFailure.hiveDetail.newNoteText "user-1" "user@example.test") afterFailure
                    in
                    Expect.all
                        [ \_ -> Expect.equal "Przegląd rodziny" afterFailure.hiveDetail.newNoteText
                        , \_ -> Expect.equal False afterFailure.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal (Just "offline") afterFailure.hiveDetail.noteWeatherError
                        , \_ -> Expect.equal "" afterSave.hiveDetail.newNoteText
                        , \_ -> Expect.equal Nothing afterSave.hiveDetail.noteWeatherError
                        ]
                        ()
            , test "late weather response after saving the note does not modify the next draft" <|
                \_ ->
                    let
                        afterSave =
                            applyMsg (SubmitSaveNote "apiary-1" "h-1" "Przegląd rodziny" "user-1" "user@example.test")
                                (applyMsg (AddWeather "note" "apiary-1") baseModel)

                        afterLateResponse =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "note" (Ok weatherData)))) afterSave
                    in
                    Expect.all
                        [ \_ -> Expect.equal "" afterSave.hiveDetail.newNoteText
                        , \_ -> Expect.equal False afterSave.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal "" afterLateResponse.hiveDetail.newNoteText
                        , \_ -> Expect.equal Nothing afterLateResponse.hiveDetail.noteWeatherError
                        ]
                        ()
            , test "varroa weather request stores an editable line and updates it on repeat" <|
                \_ ->
                    let
                        afterClick =
                            applyMsg (AddWeather "varroa" "apiary-1") baseModel

                        afterSuccess =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "varroa" (Ok weatherData)))) afterClick

                        edited =
                            applyMsg (UpdateVarroaWeatherLine "[POGODA] własna linia") afterSuccess

                        afterSecondSuccess =
                            applyMsg
                                (WeatherReceived
                                    (Ok (WeatherTypes.WeatherResponse "varroa"
                                        (Ok { weatherData | tempC = 5, windKmh = 2, precipMm = 3 }))
                                    )
                                )
                                (applyMsg (AddWeather "varroa" "apiary-1") edited)
                    in
                    Expect.all
                        [ \_ -> Expect.equal True afterClick.commercialHive.varroaWeatherLoading
                        , \_ -> Expect.equal False afterSuccess.commercialHive.varroaWeatherLoading
                        , \_ -> Expect.equal "[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm" afterSuccess.commercialHive.varroaWeatherLine
                        , \_ -> Expect.equal "[POGODA] własna linia" edited.commercialHive.varroaWeatherLine
                        , \_ -> Expect.equal "[POGODA] Kraków: 5.0°C, wiatr 2 km/h, opady 3.0 mm" afterSecondSuccess.commercialHive.varroaWeatherLine
                        , \_ -> Expect.equal 1 (List.length (String.indexes "[POGODA]" afterSecondSuccess.commercialHive.varroaWeatherLine))
                        ]
                        ()
            , test "malformed weather payload results in a localized error state without crashing" <|
                \_ ->
                    let
                        afterClick =
                            applyMsg (AddWeather "note" "apiary-1") baseModel

                        afterMalformed =
                            applyMsg (WeatherReceived (Err "invalid json")) afterClick
                    in
                    Expect.all
                        [ \_ -> Expect.equal False afterMalformed.hiveDetail.noteWeatherLoading
                        , \_ -> Expect.equal (Just "parse") afterMalformed.hiveDetail.noteWeatherError
                        ]
                        ()
            ]
        , describe "Weather controls in views"
            [ test "button is disabled with a clear hint when the apiary has no address" <|
                \_ ->
                    let
                        model =
                            ModelUpdate.updatePublicProfile (\publicProfile -> { publicProfile | publicProfile = Nothing }) baseModel
                    in
                    weatherControlsView (translationsFor PL).hiveDetail model "note" "apiary-1"
                        |> Query.fromHtml
                        |> Expect.all
                            [ \q -> q |> Query.find [ testId "add-weather-note" ] |> Query.has [ Selector.disabled True ]
                            , \q -> q |> Query.find [ testId "weather-hint-note" ] |> Query.has [ Selector.text "Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę." ]
                            ]
            , test "button is enabled with address and shows loading label while fetching" <|
                \_ ->
                    let
                        loadingModel =
                            applyMsg (AddWeather "note" "apiary-1") baseModel
                    in
                    Expect.all
                        [ \_ ->
                            weatherControlsView (translationsFor PL).hiveDetail baseModel "note" "apiary-1"
                                |> Query.fromHtml
                                |> Query.find [ testId "add-weather-note" ]
                                |> Query.has [ Selector.disabled False, Selector.text "Dodaj pogodę" ]
                        , \_ ->
                            weatherControlsView (translationsFor PL).hiveDetail baseModel "note" "apiary-1"
                                |> Query.fromHtml
                                |> Query.hasNot [ testId "weather-hint-note" ]
                        , \_ ->
                            weatherControlsView (translationsFor PL).hiveDetail loadingModel "note" "apiary-1"
                                |> Query.fromHtml
                                |> Query.find [ testId "add-weather-note" ]
                                |> Query.has [ Selector.disabled True, Selector.text "Pobieranie pogody..." ]
                        ]
                        ()
            , test "English controls and error warning render in active language" <|
                \_ ->
                    let
                        model =
                            applyMsg (WeatherReceived (Ok (WeatherTypes.WeatherResponse "note" (Err "offline"))))
                                (applyMsg (AddWeather "note" "apiary-1")
                                    (ModelUpdate.updateShell (\shell -> { shell | language = EN }) baseModel)
                                )
                    in
                    weatherControlsView (translationsFor EN).hiveDetail model "note" "apiary-1"
                        |> Query.fromHtml
                        |> Expect.all
                            [ \q -> q |> Query.find [ testId "add-weather-note" ] |> Query.has [ Selector.text "Add weather" ]
                            , \q -> q |> Query.find [ testId "weather-error-note" ] |> Query.has [ Selector.text "You are offline and no cached weather is available. You can still save the note." ]
                            ]
            , test "privacy policy discloses Open-Meteo on demand in both languages" <|
                \_ ->
                    let
                        base =
                            Tuple.first (init baseFlags rootUrl)

                        privacyModel language =
                            ModelUpdate.updateShell (\shell -> { shell | showPrivacyPolicy = True, language = language }) base
                    in
                    Expect.all
                        [ \_ ->
                            privacyPolicyView (translationsFor PL).common (privacyModel PL)
                                |> Query.fromHtml
                                |> Query.has [ Selector.text "Kontekst pogodowy (Open-Meteo)" ]
                        , \_ ->
                            privacyPolicyView (translationsFor EN).common (privacyModel EN)
                                |> Query.fromHtml
                                |> Query.has [ Selector.text "Weather context (Open-Meteo)" ]
                        ]
                        ()
            ]
        ]
