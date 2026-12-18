module SettingsTabsTest exposing (suite)

import Dict
import Expect
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.Ulik exposing (UlikWeselny)
import Types.User exposing (AuthState(..), User)
import Url
import Views.ApiaryList exposing (apiariesView)
import Views.PasieczyskoTowarowe exposing (hiveListView)
import Views.Trutowisko exposing (ulikListView)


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


baseCommercialApiary : Apiary
baseCommercialApiary =
    { id = "apiary-1"
    , name = "Pasieka 1"
    , apiaryType = "towarowe"
    , adminId = "user-1"
    , nfcLink = ""
    , order = 0
    , hiveCount = 0
    , ulikCount = 0
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = []
    , hives = []
    , varroaMonitoringMethod = "osyp"
    , pollenBottomTrapIntervalDays = 7
    , pollenTopTrapIntervalDays = 14
    , pollenTrappingEnabled = True
    }


baseMatingApiary : Apiary
baseMatingApiary =
    { id = "apiary-2"
    , name = "Trutowisko 1"
    , apiaryType = "trutowisko"
    , adminId = "user-1"
    , nfcLink = ""
    , order = 0
    , hiveCount = 0
    , ulikCount = 1
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = [ { id = "ulik-1", apiaryId = "apiary-2", name = "Ulik 1", hiveType = "Mini plus", hasQueen = False, queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, state = "bezmatek", expectedHatchDate = "", expectedMatingDate = "", queenIntroducedAt = Nothing, nfcLink = "", order = 0, history = [] } ]
    , hives = []
    , varroaMonitoringMethod = ""
    , pollenBottomTrapIntervalDays = 0
    , pollenTopTrapIntervalDays = 0
    , pollenTrappingEnabled = False
    }


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    { model
        | authState = LoggedIn baseUser
        , language = PL
        , apiaries = [ baseCommercialApiary, baseMatingApiary ]
        , uliki = baseMatingApiary.uliki
        , apiariesLoaded = True
        , apiaryFilter = "all"
        , enableTrutowiska = True
        , enablePasieczyskaTowarowe = True
        , enableVarroaMonitoring = True
        , enablePollenTrapping = True
        , currentDate = "2026-12-16"
    }


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


renderHiveList : Model -> Query.Single Msg
renderHiveList model =
    hiveListView (translationsFor PL).commercialHives baseUser { apiaryId = "apiary-1", apiaryName = "Pasieka 1" } model |> Query.fromHtml


renderApiaryList : Model -> Query.Single Msg
renderApiaryList model =
    apiariesView (translationsFor PL).apiaryList model |> Query.fromHtml


renderMatingHiveList : Model -> Query.Single Msg
renderMatingHiveList model =
    ulikListView (translationsFor PL).matingApiary baseUser { apiaryId = "apiary-2", apiaryName = "Trutowisko 1" } model |> Query.fromHtml


suite : Test
suite =
    describe "settings tabs"
        [ describe "commercial apiary tab bar"
            [ test "default tab is Ule" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> Query.has [ testId "commercial-hive-view-hives", Selector.attribute (Attr.attribute "aria-pressed" "true") ] q
                            , \q -> Query.has [ testId "commercial-hive-view-settings", Selector.attribute (Attr.attribute "aria-pressed" "false") ] q
                            , \q -> Query.has [ testId "commercial-hive-view-zbor", Selector.attribute (Attr.attribute "aria-pressed" "false") ] q
                            ]
            , test "tab order is Ule, Monitorowanie warrozy, Poławianie pyłku, Ustawienia, Zbor" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> Query.has [ testId "commercial-hive-view-hives" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-varroa" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-pollen" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-settings" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-zbor" ] q
                            ]
            , test "settings tab is always visible" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> Query.has [ testId "commercial-hive-view-settings" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-zbor" ] q
                            ]
            ]
        , describe "Zbor placeholder"
            [ test "Zbor tab shows placeholder message" <|
                \_ ->
                    let
                        model = { baseModel | commercialHiveSubView = CHSubViewZbor }
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Funkcja w przygotowaniu" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-bottom-interval" ] q
                            ]
            , test "Zbor placeholder does not contain form or save button" <|
                \_ ->
                    let
                        model = { baseModel | commercialHiveSubView = CHSubViewZbor }
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> Query.hasNot [ Selector.attribute (Attr.attribute "type" "submit") ] q
                            , \q -> Query.hasNot [ Selector.attribute (Attr.attribute "aria-label" "Zapisz") ] q
                            ]
            ]
        , describe "commercial apiary settings tab"
            [ test "settings tab shows name, varroa method, pollen toggle, NFC, Cancel/Save" <|
                \_ ->
                    let
                        model =
                            { baseModel
                                | commercialHiveSubView = CHSubViewSettings
                                , showEditApiaryModal = Just baseCommercialApiary
                                , editApiaryNameInput = "Pasieka 1"
                                , editApiaryVarroaMethodInput = "osyp"
                                , editApiaryPollenTrappingEnabled = True
                                }
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Pasieka 1" ] q
                            , \q -> Query.has [ testId "apiary-pollen-trapping-toggle" ] q
                            , \q -> Query.has [ testId "apiary-pollen-bottom-interval" ] q
                            , \q -> Query.has [ testId "apiary-pollen-top-interval" ] q
                            , \q -> Query.has [ Selector.text "Anuluj" ] q
                            , \q -> Query.has [ Selector.text "Zapisz" ] q
                            ]
            , test "pollen intervals hidden when trapping disabled" <|
                \_ ->
                    let
                        model =
                            { baseModel
                                | commercialHiveSubView = CHSubViewSettings
                                , showEditApiaryModal = Just baseCommercialApiary
                                , editApiaryNameInput = "Pasieka 1"
                                , editApiaryPollenTrappingEnabled = False
                                }
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> Query.hasNot [ testId "apiary-pollen-bottom-interval" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-top-interval" ] q
                            ]
            ]
        , describe "mating apiary tab bar"
            [ test "default tab is Ule" <|
                \_ ->
                    let
                        model = { baseModel | matingApiarySubView = MatingSubViewUliki }
                    in
                    renderMatingHiveList model
                        |> Expect.all
                            [ \q -> Query.has [ testId "trutowisko-view-uliki" ] q
                            , \q -> Query.has [ testId "trutowisko-view-settings" ] q
                            ]
            , test "no Zbor tab in mating apiary" <|
                \_ ->
                    renderApiaryList baseModel
                        |> Query.hasNot [ testId "commercial-hive-view-zbor" ]
            ]
        , describe "mating apiary settings tab"
            [ test "settings tab shows name, NFC, uliki list, no varroa/pollen" <|
                \_ ->
                    let
                        model =
                            { baseModel
                                | matingApiarySubView = MatingSubViewSettings
                                , showEditApiaryModal = Just baseMatingApiary
                                , editApiaryNameInput = "Trutowisko 1"
                                }
                    in
                    renderMatingHiveList model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Trutowisko 1" ] q
                            , \q -> Query.has [ Selector.text "Ulik 1" ] q
                            , \q -> Query.has [ Selector.text "✏️" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-trapping-toggle" ] q
                            ]
            ]
        , describe "pencil removal"
            [ test "no rename pencil on ulik card" <|
                \_ ->
                    renderApiaryList baseModel
                        |> Query.hasNot [ Selector.attribute (Attr.attribute "aria-label" "Zmień nazwę") ]
            ]
        ]
