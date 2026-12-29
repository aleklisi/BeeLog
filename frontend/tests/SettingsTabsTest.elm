module SettingsTabsTest exposing (suite)

import ModelUpdate
import Dict
import Expect
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import Navigation exposing (navigateToView)
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.User exposing (AuthState(..), User)
import Url
import Views.ApiaryList exposing (apiariesView)
import Views.PasieczyskoTowarowe exposing (hiveListView)
import Views.Settings exposing (settingsView)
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
    , order = 1
    , hiveCount = 0
    , ulikCount = 1
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki =
        [ { id = "ulik-1"
          , apiaryId = "apiary-2"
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
        ]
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
    (ModelUpdate.updateConfig (\sliceConfigUpdate473 -> { sliceConfigUpdate473 | enableTrutowiska = True, enablePasieczyskaTowarowe = True, enableVarroaMonitoring = True, enablePollenTrapping = True }) (ModelUpdate.updateData (\sliceDataUpdate391 -> { sliceDataUpdate391 | apiaries = [ baseCommercialApiary, baseMatingApiary ], uliki = baseMatingApiary.uliki, apiariesLoaded = True }) (ModelUpdate.updateShell (\sliceShellUpdate904 -> { sliceShellUpdate904 | authState = LoggedIn baseUser, viewState = HiveListView { apiaryId = "apiary-1", apiaryName = "Pasieka 1" }, language = PL, currentDate = "2026-12-16" }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate417 -> { sliceApiaryListUpdate417 | apiaryFilter = "all" }) (model))))))


baseMatingModel : Model
baseMatingModel =
    (ModelUpdate.updateShell (\sliceShellUpdate903 -> { sliceShellUpdate903 | viewState = UlikListView { apiaryId = "apiary-2", apiaryName = "Trutowisko 1" } }) (baseModel))


renderSettings : Model -> Query.Single Msg
renderSettings model =
    renderSettingsWith PL model


renderSettingsWith : Language -> Model -> Query.Single Msg
renderSettingsWith language model =
    settingsView (translationsFor language).settings baseUser model |> Query.fromHtml


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


renderHiveList : Model -> Query.Single Msg
renderHiveList model =
    renderHiveListWith PL model


renderHiveListWith : Language -> Model -> Query.Single Msg
renderHiveListWith language model =
    hiveListView (translationsFor language).commercialHives baseUser { apiaryId = "apiary-1", apiaryName = "Pasieka 1" } model |> Query.fromHtml


renderApiaryList : Model -> Query.Single Msg
renderApiaryList model =
    apiariesView (translationsFor PL).apiaryList model |> Query.fromHtml


renderMatingHiveList : Model -> Query.Single Msg
renderMatingHiveList model =
    renderMatingHiveListWith PL model


renderMatingHiveListWith : Language -> Model -> Query.Single Msg
renderMatingHiveListWith language model =
    ulikListView (translationsFor language).matingApiary baseUser { apiaryId = "apiary-2", apiaryName = "Trutowisko 1" } model |> Query.fromHtml


tabButtons : Query.Single Msg -> Query.Multiple Msg
tabButtons q =
    Query.findAll [ Selector.class "settings-tab" ] q


settingsTabButtons : Query.Single Msg -> Query.Multiple Msg
settingsTabButtons q =
    Query.findAll [ Selector.attribute (Attr.attribute "role" "tab") ] q


expectTabAt : Int -> String -> Query.Single Msg -> Expect.Expectation
expectTabAt index id q =
    tabButtons q |> Query.index index |> Query.has [ testId id ]


expectTabCount : Int -> Query.Single Msg -> Expect.Expectation
expectTabCount expected q =
    tabButtons q |> Query.count (Expect.equal expected)


expectTabLabel : String -> String -> Query.Single Msg -> Expect.Expectation
expectTabLabel id expectedText q =
    q |> Query.find [ testId id ] |> Query.has [ Selector.text expectedText ]


expectSettingsTabAt : Int -> String -> Query.Single Msg -> Expect.Expectation
expectSettingsTabAt index id q =
    settingsTabButtons q |> Query.index index |> Query.has [ testId id ]


expectSettingsTabCount : Int -> Query.Single Msg -> Expect.Expectation
expectSettingsTabCount expected q =
    settingsTabButtons q |> Query.count (Expect.equal expected)


expectSettingsTabLabel : String -> String -> Query.Single Msg -> Expect.Expectation
expectSettingsTabLabel id expectedText q =
    q |> Query.find [ testId id ] |> Query.has [ Selector.text expectedText ]


applyMsg : Msg -> Model -> Model
applyMsg msg model =
    Tuple.first (update msg model)


openCommercialSettings : Model -> Model
openCommercialSettings model =
    applyMsg (ToggleCommercialSubView "apiary-1" CHSubViewSettings) model


openMatingSettings : Model -> Model
openMatingSettings model =
    applyMsg (ToggleMatingSubView MatingSubViewSettings) model


commercialApiaryIn : Model -> Maybe Apiary
commercialApiaryIn model =
    List.head (List.filter (\a -> a.id == "apiary-1") model.data.apiaries)


matingApiaryIn : Model -> Maybe Apiary
matingApiaryIn model =
    List.head (List.filter (\a -> a.id == "apiary-2") model.data.apiaries)


withCommercialPollen : Bool -> Model -> Model
withCommercialPollen enabled model =
    (ModelUpdate.updateData (\sliceDataUpdate389 -> { sliceDataUpdate389 | apiaries = List.map
                (\a ->
                    if a.id == "apiary-1" then
                        { a | pollenTrappingEnabled = enabled }

                    else
                        a
                )
                model.data.apiaries }) (model))


errorMessage : String
errorMessage =
    "Interwał opróżniania poławiacza musi być liczbą całkowitą większą lub równą 1."


suite : Test
suite =
    describe "settings tabs"
        [ describe "commercial apiary tab bar"
            [ test "default tab is Ule" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> q |> Query.find [ testId "commercial-hive-view-hives" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "true") ]
                            , \q -> q |> Query.find [ testId "commercial-hive-view-varroa" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "false") ]
                            , \q -> q |> Query.find [ testId "commercial-hive-view-pollen" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "false") ]
                            , \q -> q |> Query.find [ testId "commercial-hive-view-settings" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "false") ]
                            , \q -> q |> Query.find [ testId "commercial-hive-view-zbor" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "false") ]
                            ]
            , test "tab order includes group actions after apiary views" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> expectTabCount 6 q
                            , \q -> expectTabAt 0 "commercial-hive-view-hives" q
                            , \q -> expectTabAt 1 "commercial-hive-view-varroa" q
                            , \q -> expectTabAt 2 "commercial-hive-view-pollen" q
                            , \q -> expectTabAt 3 "commercial-hive-view-settings" q
                            , \q -> expectTabAt 4 "commercial-hive-view-zbor" q
                            , \q -> expectTabAt 5 "commercial-hive-view-group-actions" q
                            ]
            , test "tab labels are Polish" <|
                \_ ->
                    renderHiveList baseModel
                        |> Expect.all
                            [ \q -> expectTabLabel "commercial-hive-view-hives" "Ule" q
                            , \q -> expectTabLabel "commercial-hive-view-varroa" "Monitorowanie warrozy" q
                            , \q -> expectTabLabel "commercial-hive-view-pollen" "Poławianie pyłku" q
                            , \q -> expectTabLabel "commercial-hive-view-settings" "Ustawienia" q
                            , \q -> expectTabLabel "commercial-hive-view-zbor" "Zbiór" q
                            , \q -> expectTabLabel "commercial-hive-view-group-actions" "Akcje grupowe" q
                            ]
            , test "hides varroa tab when global monitoring is off while Settings and Zbor stay visible" <|
                \_ ->
                    let
                        model = (ModelUpdate.updateConfig (\sliceConfigUpdate470 -> { sliceConfigUpdate470 | enableVarroaMonitoring = False }) (baseModel))
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> expectTabCount 5 q
                            , \q -> Query.hasNot [ testId "commercial-hive-view-varroa" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-pollen" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-settings" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-zbor" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-group-actions" ] q
                            ]
            , test "hides pollen tab when pollen trapping is disabled while Settings and Zbor stay visible" <|
                \_ ->
                    withCommercialPollen False baseModel
                        |> renderHiveList
                        |> Expect.all
                            [ \q -> expectTabCount 5 q
                            , \q -> Query.has [ testId "commercial-hive-view-varroa" ] q
                            , \q -> Query.hasNot [ testId "commercial-hive-view-pollen" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-settings" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-zbor" ] q
                            , \q -> Query.has [ testId "commercial-hive-view-group-actions" ] q
                            ]
            , test "hides both conditional tabs when both features are disabled" <|
                \_ ->
                    let
                        model =
                            withCommercialPollen False (ModelUpdate.updateConfig (\sliceConfigUpdate468 -> { sliceConfigUpdate468 | enableVarroaMonitoring = False }) (baseModel))
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> expectTabCount 4 q
                            , \q -> expectTabAt 0 "commercial-hive-view-hives" q
                            , \q -> expectTabAt 1 "commercial-hive-view-settings" q
                            , \q -> expectTabAt 2 "commercial-hive-view-zbor" q
                            , \q -> expectTabAt 3 "commercial-hive-view-group-actions" q
                            ]
            , test "English labels are rendered for all tabs" <|
                \_ ->
                    let
                        model = (ModelUpdate.updateShell (\sliceShellUpdate895 -> { sliceShellUpdate895 | language = EN }) (baseModel))
                    in
                    renderHiveListWith EN model
                        |> Expect.all
                            [ \q -> expectTabCount 6 q
                            , \q -> expectTabLabel "commercial-hive-view-hives" "Hives" q
                            , \q -> expectTabLabel "commercial-hive-view-varroa" "Varroa monitoring" q
                            , \q -> expectTabLabel "commercial-hive-view-pollen" "Pollen collection" q
                            , \q -> expectTabLabel "commercial-hive-view-settings" "Settings" q
                            , \q -> expectTabLabel "commercial-hive-view-zbor" "Harvest" q
                            , \q -> expectTabLabel "commercial-hive-view-group-actions" "Group actions" q
                            ]
            ]
        , describe "commercial apiary settings tab"
            [ test "clicking Settings initializes draft from saved apiary without saving" <|
                \_ ->
                    let
                        model = openCommercialSettings baseModel
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewSettings m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal (Just "apiary-1") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Pasieka 1" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal "osyp" m.apiaryList.editApiaryVarroaMethodInput
                        , \m -> Expect.equal "7" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "14" m.apiaryList.editApiaryPollenTopInput
                        , \m -> Expect.equal True m.apiaryList.editApiaryPollenTrappingEnabled
                        , \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        , \m -> Expect.equal baseModel.data.apiaries m.data.apiaries
                        ]
                        model
            , test "settings tab renders full form with intervals, NFC and actions" <|
                \_ ->
                    openCommercialSettings baseModel
                        |> renderHiveList
                        |> Expect.all
                            [ \q -> Query.has [ testId "apiary-settings-view" ] q
                            , \q -> Query.has [ Selector.text "Ustawienia pasieczyska" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Nazwa pasieczyska:") ] q
                            , \q -> Query.has [ testId "apiary-varroa-method" ] q
                            , \q -> q |> Query.find [ testId "apiary-pollen-trapping-toggle" ] |> Query.has [ Selector.checked True ]
                            , \q -> Query.has [ testId "apiary-pollen-bottom-interval" ] q
                            , \q -> Query.has [ testId "apiary-pollen-top-interval" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Link NFC pasieczyska") ] q
                            , \q -> Query.has [ Selector.text "Anuluj" ] q
                            , \q -> Query.has [ Selector.text "Zapisz" ] q
                            , \q -> Query.hasNot [ testId "commercial-hive-view-hives", Selector.class "ui-card" ] q
                            ]
            , test "settings tab hides interval fields when pollen trapping is disabled" <|
                \_ ->
                    let
                        model =
                            applyMsg (UpdateEditApiaryPollenTrappingEnabled False) (openCommercialSettings baseModel)
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> q |> Query.find [ testId "apiary-pollen-trapping-toggle" ] |> Query.has [ Selector.checked False ]
                            , \q -> Query.hasNot [ testId "apiary-pollen-bottom-interval" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-top-interval" ] q
                            , \q -> Query.has [ testId "apiary-settings-view" ] q
                            ]
            , test "settings tab renders translated English labels" <|
                \_ ->
                    let
                        model =
                            openCommercialSettings (ModelUpdate.updateShell (\sliceShellUpdate892 -> { sliceShellUpdate892 | language = EN }) (baseModel))
                    in
                    renderHiveListWith EN model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Apiary settings" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Apiary name:") ] q
                            , \q -> Query.has [ Selector.text "Varroa measurement method" ] q
                            , \q -> Query.has [ Selector.text "Enable pollen trapping" ] q
                            , \q -> Query.has [ Selector.text "How often to empty the bottom-mounted pollen trap (days)" ] q
                            , \q -> Query.has [ Selector.text "How often to empty the top-mounted pollen trap (days)" ] q
                            , \q -> Query.has [ Selector.text "Cancel" ] q
                            , \q -> Query.has [ Selector.text "Save" ] q
                            ]
            , test "invalid interval on enabled pollen shows validation error and does not save" <|
                \_ ->
                    let
                        checkInvalid value =
                            let
                                model =
                                    applyMsg SubmitUpdateApiary
                                        (applyMsg (UpdateEditApiaryPollenBottomInput value)
                                            (openCommercialSettings baseModel)
                                        )
                            in
                            Expect.all
                                [ \m -> Expect.equal (Just errorMessage) m.apiaryList.editApiaryPollenError
                                , \m -> Expect.equal baseModel.data.apiaries m.data.apiaries
                                , \m -> Expect.equal (Just "apiary-1") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                                , \m -> Expect.equal (Just "apiary-1") (Maybe.map .id (commercialApiaryIn m))
                                , \m -> Expect.equal value m.apiaryList.editApiaryPollenBottomInput
                                , \m -> Expect.equal CHSubViewSettings m.commercialHive.commercialHiveSubView
                                ]
                                model
                    in
                    Expect.all (List.map (\value () -> checkInvalid value) [ "", "0", "-2", "1.5", "abc" ]) ()
            , test "saving settings updates apiary fields and stays on settings tab" <|
                \_ ->
                    let
                        model =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryNameInput "Pasieka Nowa")
                                |> applyMsg (UpdateEditApiaryVarroaMethodInput "na100pszczol")
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "3")
                                |> applyMsg (UpdateEditApiaryPollenTopInput "10")
                                |> applyMsg SubmitUpdateApiary

                        savedApiary =
                            commercialApiaryIn model
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewSettings m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal (Just "apiary-1") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        , \m -> Expect.equal (Just "Pasieka Nowa") (Maybe.map .name savedApiary)
                        , \m -> Expect.equal (Just "na100pszczol") (Maybe.map .varroaMonitoringMethod savedApiary)
                        , \m -> Expect.equal (Just 3) (Maybe.map .pollenBottomTrapIntervalDays savedApiary)
                        , \m -> Expect.equal (Just 10) (Maybe.map .pollenTopTrapIntervalDays savedApiary)
                        , \m -> Expect.equal (Just True) (Maybe.map .pollenTrappingEnabled savedApiary)
                        , \m -> Expect.equal "3" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "10" m.apiaryList.editApiaryPollenTopInput
                        ]
                        model
            , test "saving with pollen disabled preserves intervals without validating hidden inputs" <|
                \_ ->
                    let
                        model =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryPollenTrappingEnabled False)
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "abc")
                                |> applyMsg (UpdateEditApiaryPollenTopInput "")
                                |> applyMsg SubmitUpdateApiary

                        savedApiary =
                            commercialApiaryIn model
                    in
                    Expect.all
                        [ \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        , \m -> Expect.equal (Just False) (Maybe.map .pollenTrappingEnabled savedApiary)
                        , \m -> Expect.equal (Just 7) (Maybe.map .pollenBottomTrapIntervalDays savedApiary)
                        , \m -> Expect.equal (Just 14) (Maybe.map .pollenTopTrapIntervalDays savedApiary)
                        , \m -> Expect.equal "7" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "14" m.apiaryList.editApiaryPollenTopInput
                        , \m -> Expect.equal CHSubViewSettings m.commercialHive.commercialHiveSubView
                        ]
                        model
            , test "validation error is rendered in the settings tab" <|
                \_ ->
                    let
                        model =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "0")
                                |> applyMsg SubmitUpdateApiary
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> Query.has [ testId "apiary-pollen-interval-error" ] q
                            , \q -> Query.has [ Selector.text errorMessage ] q
                            ]
            , test "cancel reloads saved values and does not change apiary data" <|
                \_ ->
                    let
                        model =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "9")
                                |> applyMsg (UpdateEditApiaryPollenTrappingEnabled False)
                                |> applyMsg CloseEditApiaryModal
                    in
                    Expect.all
                        [ \m -> Expect.equal baseModel.data.apiaries m.data.apiaries
                        , \m -> Expect.equal CHSubViewSettings m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal (Just "Pasieka 1") (Maybe.map .name m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Pasieka 1" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal "7" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "14" m.apiaryList.editApiaryPollenTopInput
                        , \m -> Expect.equal True m.apiaryList.editApiaryPollenTrappingEnabled
                        , \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        ]
                        model
            , test "switching tabs preserves draft and does not modify apiary data" <|
                \_ ->
                    let
                        withDraft =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "9")
                                |> applyMsg (UpdateEditApiaryPollenTrappingEnabled True)

                        onZbor =
                            applyMsg (ToggleCommercialSubView "apiary-1" CHSubViewZbor) withDraft

                        onHives =
                            applyMsg (ToggleCommercialSubView "apiary-1" CHSubViewHives) onZbor

                        onSettings =
                            applyMsg (ToggleCommercialSubView "apiary-1" CHSubViewSettings) onHives
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewZbor m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal (Just "apiary-1") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Szkic" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal "9" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal baseModel.data.apiaries m.data.apiaries
                        ]
                        onZbor
                        |> Expect.all
                            [ \_ -> Expect.equal CHSubViewHives onHives.commercialHive.commercialHiveSubView
                            , \_ -> Expect.equal "Szkic" onHives.apiaryList.editApiaryNameInput
                            , \_ -> Expect.equal "9" onHives.apiaryList.editApiaryPollenBottomInput
                            , \_ -> Expect.equal baseModel.data.apiaries onHives.data.apiaries
                            , \_ -> Expect.equal CHSubViewSettings onSettings.commercialHive.commercialHiveSubView
                            , \_ -> Expect.equal "Szkic" onSettings.apiaryList.editApiaryNameInput
                            , \_ -> Expect.equal "9" onSettings.apiaryList.editApiaryPollenBottomInput
                            , \_ -> Expect.equal baseModel.data.apiaries onSettings.data.apiaries
                            ]
            , test "reopening HiveListView resets to Ule and clears draft" <|
                \_ ->
                    let
                        withDraft =
                            openCommercialSettings baseModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")
                                |> applyMsg (UpdateEditApiaryPollenBottomInput "0")
                                |> applyMsg (UpdateEditApiaryPollenTopInput "0")
                                |> applyMsg (UpdateEditApiaryPollenTrappingEnabled False)

                        ( reset, _ ) =
                            navigateToView (HiveListView { apiaryId = "apiary-1", apiaryName = "Pasieka 1" }) withDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewHives m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal Nothing m.apiaryList.showEditApiaryModal
                        , \m -> Expect.equal "" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal "osyp" m.apiaryList.editApiaryVarroaMethodInput
                        , \m -> Expect.equal "" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "" m.apiaryList.editApiaryPollenTopInput
                        , \m -> Expect.equal False m.apiaryList.editApiaryPollenTrappingEnabled
                        , \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        , \m -> Expect.equal "" m.apiaryList.editApiaryBulkPollenTrapInput
                        , \m -> Expect.equal Nothing m.apiaryList.bulkPollenTrapConfirm
                        ]
                        reset
            ]
        , describe "commercial Zbor harvest tab"
            [ test "Zbor tab shows harvest chart view" <|
                \_ ->
                    let
                        model =
                            withCommercialPollen False
                                (ModelUpdate.updateConfig (\sliceConfigUpdate459 -> { sliceConfigUpdate459 | enableVarroaMonitoring = False }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1497 -> { sliceCommercialHiveUpdate1497 | commercialHiveSubView = CHSubViewZbor }) (baseModel))))
                    in
                    renderHiveList model
                        |> Expect.all
                            [ \q -> expectTabAt 2 "commercial-hive-view-zbor" q
                            , \q -> q |> Query.find [ testId "commercial-hive-view-zbor" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "true") ]
                            , \q -> Query.has [ testId "harvest-chart-view" ] q
                            , \q -> Query.has [ Selector.text "Zbiór" ] q
                            , \q -> Query.hasNot [ Selector.text "Funkcja w przygotowaniu" ] q
                            , \q -> Query.hasNot [ testId "apiary-settings-view" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-bottom-interval" ] q
                            , \q -> Query.hasNot [ testId "apiary-pollen-top-interval" ] q
                            , \q -> Query.hasNot [ Selector.text "Zapisz" ] q
                            ]
            , test "English harvest tab label" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate884 -> { sliceShellUpdate884 | language = EN }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate1496 -> { sliceCommercialHiveUpdate1496 | commercialHiveSubView = CHSubViewZbor }) (baseModel))))
                    in
                    renderHiveListWith EN model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Harvest" ] q
                            , \q -> Query.hasNot [ Selector.text "Feature coming soon" ] q
                            ]
            , test "opening Zbor without a draft clears the legacy edit modal and does not change apiary data" <|
                \_ ->
                    let
                        model =
                            applyMsg (ToggleCommercialSubView "apiary-1" CHSubViewZbor) baseModel
                    in
                    Expect.all
                        [ \m -> Expect.equal CHSubViewZbor m.commercialHive.commercialHiveSubView
                        , \m -> Expect.equal Nothing m.apiaryList.showEditApiaryModal
                        , \m -> Expect.equal baseModel.data.apiaries m.data.apiaries
                        ]
                        model
            ]
        , describe "mating apiary tab bar"
            [ test "defaults to Ule and shows only Ule and Settings" <|
                \_ ->
                    renderMatingHiveList baseMatingModel
                        |> Expect.all
                            [ \q -> expectTabCount 2 q
                            , \q -> expectTabAt 0 "trutowisko-view-uliki" q
                            , \q -> expectTabAt 1 "trutowisko-view-settings" q
                            , \q -> expectTabLabel "trutowisko-view-uliki" "Ule" q
                            , \q -> expectTabLabel "trutowisko-view-settings" "Ustawienia" q
                            , \q -> q |> Query.find [ testId "trutowisko-view-uliki" ] |> Query.has [ Selector.attribute (Attr.attribute "role" "tab"), Selector.attribute (Attr.attribute "aria-selected" "true") ]
                            , \q -> q |> Query.find [ testId "trutowisko-view-settings" ] |> Query.has [ Selector.attribute (Attr.attribute "role" "tab"), Selector.attribute (Attr.attribute "aria-selected" "false") ]
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "role" "tablist") ] q
                            , \q -> Query.has [ testId "ulik-state-filter-bar" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "id" "filter-action-required") ] q
                            ]
            , test "no Zbor tab or Harvest label in mating apiary" <|
                \_ ->
                    Expect.all
                        [ \_ ->
                            renderMatingHiveList baseMatingModel
                                |> Expect.all
                                    [ \q -> Query.hasNot [ testId "commercial-hive-view-zbor" ] q
                                    , \q -> Query.hasNot [ Selector.text "Zbor" ] q
                                    , \q -> expectTabCount 2 q
                                    ]
                        , \_ ->
                            renderMatingHiveListWith EN (ModelUpdate.updateShell (\sliceShellUpdate879 -> { sliceShellUpdate879 | language = EN }) (baseMatingModel))
                                |> Expect.all
                                    [ \q -> Query.hasNot [ Selector.text "Harvest" ] q
                                    , \q -> Query.hasNot [ testId "commercial-hive-view-zbor" ] q
                                    , \q -> expectTabCount 2 q
                                    , \q -> expectTabLabel "trutowisko-view-uliki" "Hives" q
                                    , \q -> expectTabLabel "trutowisko-view-settings" "Settings" q
                                    ]
                        ]
                        ()
            ]
        , describe "mating apiary settings tab"
            [ test "initializes draft and renders name and NFC without duplicating the ulik preview" <|
                \_ ->
                    let
                        model = openMatingSettings baseMatingModel
                    in
                    Expect.all
                        [ \m -> Expect.equal MatingSubViewSettings m.matingApiary.matingApiarySubView
                        , \m -> Expect.equal (Just "apiary-2") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Trutowisko 1" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal baseMatingModel.data.apiaries m.data.apiaries
                        ]
                        model
                        |> ( \_ ->
                                renderMatingHiveList model
                                    |> Expect.all
                                        [ \q -> Query.has [ testId "mating-apiary-settings-view" ] q
                                        , \q -> Query.has [ Selector.text "Ustawienia trutowiska" ] q
                                        , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Nazwa trutowiska:") ] q
                                        , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Link do NFC:") ] q
                                        , \q -> Query.hasNot [ Selector.text "Uliki weselne" ] q
                                        , \q -> Query.hasNot [ testId "mating-hive-settings-row" ] q
                                        , \q -> Query.hasNot [ Selector.text "Ulik 1" ] q
                                        , \q -> Query.has [ Selector.text "Anuluj" ] q
                                        , \q -> Query.has [ Selector.text "Zapisz" ] q
                                        , \q -> Query.hasNot [ testId "apiary-varroa-method" ] q
                                        , \q -> Query.hasNot [ testId "apiary-pollen-trapping-toggle" ] q
                                        , \q -> Query.hasNot [ testId "apiary-pollen-bottom-interval" ] q
                                        , \q -> Query.hasNot [ Selector.text "Monitorowanie warrozy" ] q
                                        , \q -> Query.hasNot [ Selector.text "Poławianie pyłku" ] q
                                        ]
                           )
            , test "empty ulik list does not show a duplicate empty state in settings" <|
                \_ ->
                    let
                        emptyApiary = { baseMatingApiary | uliki = [], ulikCount = 0 }
                        model =
                            (ModelUpdate.updateData (\sliceDataUpdate373 -> { sliceDataUpdate373 | apiaries = [ baseCommercialApiary, emptyApiary ], uliki = [] }) (baseMatingModel))
                                |> openMatingSettings
                    in
                    renderMatingHiveList model
                        |> Expect.all
                            [ \q -> Query.hasNot [ Selector.text "Brak ulików w tym trutowisku." ] q
                            , \q -> Query.hasNot [ testId "mating-hive-settings-row" ] q
                            , \q -> Query.has [ Selector.text "Anuluj" ] q
                            , \q -> Query.has [ Selector.text "Zapisz" ] q
                            ]
            , test "English mating settings labels" <|
                \_ ->
                    let
                        model =
                            openMatingSettings (ModelUpdate.updateShell (\sliceShellUpdate867 -> { sliceShellUpdate867 | language = EN }) (baseMatingModel))
                    in
                    renderMatingHiveListWith EN model
                        |> Expect.all
                            [ \q -> Query.has [ Selector.text "Mating apiary settings" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Mating apiary name:") ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "NFC link:") ] q
                            , \q -> Query.hasNot [ Selector.text "Mating hives" ] q
                            , \q -> Query.hasNot [ testId "mating-hive-settings-row" ] q
                            , \q -> Query.has [ Selector.text "Cancel" ] q
                            , \q -> Query.has [ Selector.text "Save" ] q
                            ]
            , test "saving mating apiary name updates only the name" <|
                \_ ->
                    let
                        model =
                            openMatingSettings baseMatingModel
                                |> applyMsg (UpdateEditApiaryNameInput "Nowe Trutowisko")
                                |> applyMsg SubmitUpdateApiary

                        savedApiary =
                            matingApiaryIn model
                    in
                    Expect.all
                        [ \m -> Expect.equal MatingSubViewSettings m.matingApiary.matingApiarySubView
                        , \m -> Expect.equal (Just "apiary-2") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Nowe Trutowisko" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal (Just "Nowe Trutowisko") (Maybe.map .name savedApiary)
                        , \m -> Expect.equal (Just "osyp") (Maybe.map .varroaMonitoringMethod savedApiary)
                        , \m -> Expect.equal (Just 2) (Maybe.map .pollenBottomTrapIntervalDays savedApiary)
                        , \m -> Expect.equal (Just 7) (Maybe.map .pollenTopTrapIntervalDays savedApiary)
                        , \m -> Expect.equal (Just False) (Maybe.map .pollenTrappingEnabled savedApiary)
                        , \m -> Expect.equal (Just baseMatingApiary.uliki) (Maybe.map .uliki savedApiary)
                        , \m -> Expect.equal baseMatingModel.data.uliki m.data.uliki
                        ]
                        model
            , test "cancel mating settings discards draft and restores saved name" <|
                \_ ->
                    let
                        model =
                            openMatingSettings baseMatingModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")
                                |> applyMsg CloseEditApiaryModal
                    in
                    Expect.all
                        [ \m -> Expect.equal baseMatingModel.data.apiaries m.data.apiaries
                        , \m -> Expect.equal MatingSubViewSettings m.matingApiary.matingApiarySubView
                        , \m -> Expect.equal (Just "Trutowisko 1") (Maybe.map .name m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Trutowisko 1" m.apiaryList.editApiaryNameInput
                        ]
                        model
            , test "switching mating tabs preserves draft" <|
                \_ ->
                    let
                        withDraft =
                            openMatingSettings baseMatingModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")

                        onUliki =
                            applyMsg (ToggleMatingSubView MatingSubViewUliki) withDraft

                        backOnSettings =
                            applyMsg (ToggleMatingSubView MatingSubViewSettings) onUliki
                    in
                    Expect.all
                        [ \m -> Expect.equal MatingSubViewUliki m.matingApiary.matingApiarySubView
                        , \m -> Expect.equal (Just "apiary-2") (Maybe.map .id m.apiaryList.showEditApiaryModal)
                        , \m -> Expect.equal "Szkic" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal baseMatingModel.data.apiaries m.data.apiaries
                        , \m -> Expect.equal MatingSubViewSettings backOnSettings.matingApiary.matingApiarySubView
                        , \m -> Expect.equal "Szkic" backOnSettings.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal baseMatingModel.data.apiaries backOnSettings.data.apiaries
                        ]
                        onUliki
            , test "reopening UlikListView resets to Ule and clears draft" <|
                \_ ->
                    let
                        withDraft =
                            openMatingSettings baseMatingModel
                                |> applyMsg (UpdateEditApiaryNameInput "Szkic")

                        ( reset, _ ) =
                            navigateToView (UlikListView { apiaryId = "apiary-2", apiaryName = "Trutowisko 1" }) withDraft
                    in
                    Expect.all
                        [ \m -> Expect.equal MatingSubViewUliki m.matingApiary.matingApiarySubView
                        , \m -> Expect.equal Nothing m.apiaryList.showEditApiaryModal
                        , \m -> Expect.equal "" m.apiaryList.editApiaryNameInput
                        , \m -> Expect.equal "osyp" m.apiaryList.editApiaryVarroaMethodInput
                        , \m -> Expect.equal "" m.apiaryList.editApiaryPollenBottomInput
                        , \m -> Expect.equal "" m.apiaryList.editApiaryPollenTopInput
                        , \m -> Expect.equal False m.apiaryList.editApiaryPollenTrappingEnabled
                        , \m -> Expect.equal Nothing m.apiaryList.editApiaryPollenError
                        , \m -> Expect.equal CHSubViewHives m.commercialHive.commercialHiveSubView
                        ]
                        reset
            , test "rename action from settings opens existing rename dialog" <|
                \_ ->
                    let
                        model = openMatingSettings baseMatingModel
                        afterOpen =
                            applyMsg (OpenRenameUlikModal "apiary-2" (List.head baseMatingApiary.uliki |> Maybe.withDefault { id = "", apiaryId = "", name = "", hiveType = "", hasQueen = False, queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, state = "", expectedHatchDate = "", expectedMatingDate = "", queenIntroducedAt = Nothing, nfcLink = "", order = 0, history = [], chambers = [], chambersCount = 1 })) model
                        afterCancel =
                            applyMsg CloseRenameUlikModal afterOpen
                    in
                    Expect.all
                        [ \m -> Expect.equal (Just { apiaryId = "apiary-2", ulikId = "ulik-1", ulikName = "Ulik 1" }) m.ulikList.showRenameUlikModal
                        , \m -> Expect.equal "Ulik 1" m.ulikList.renameUlikInput
                        , \m -> Expect.equal Nothing afterCancel.ulikList.showRenameUlikModal
                        , \m -> Expect.equal "" afterCancel.ulikList.renameUlikInput
                        , \m -> Expect.equal baseMatingModel.data.uliki afterCancel.data.uliki
                        ]
                        afterOpen
            ]
        , describe "pencil removal and preserved actions"
            [ test "no edit pencil on apiary card while delete remains" <|
                \_ ->
                    renderApiaryList baseModel
                        |> Expect.all
                            [ \q -> Query.has [ testId "apiary-card" ] q
                            , \q -> Query.hasNot [ testId "apiary-edit" ] q
                            , \q -> Query.hasNot [ Selector.text "✏️" ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "aria-label" "Usuń") ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "draggable" "true") ] q
                            , \q -> Query.has [ Selector.attribute (Attr.attribute "data-order-id" "apiary-1") ] q
                            ]
            , test "no rename pencil on ulik card in mating Ule tab" <|
                \_ ->
                    renderMatingHiveList baseMatingModel
                        |> Expect.all
                            [ \q -> Query.has [ testId "mating-hive-card" ] q
                            , \q -> Query.hasNot [ Selector.text "✏️" ] q
                            , \q -> Query.hasNot [ Selector.attribute (Attr.attribute "aria-label" "Zmień nazwę") ] q
                            , \q -> Query.has [ testId "MoveMatingHive" ] q
                            , \q -> Query.has [ testId "delete-ulik-trigger" ] q
                            , \q -> Query.has [ Selector.text "🚚" ] q
                            , \q -> Query.has [ Selector.text "🗑️" ] q
                            , \q -> Query.has [ Selector.text "!" ] q
                            ]
            , test "rename action is not duplicated in mating Settings tab" <|
                \_ ->
                    openMatingSettings baseMatingModel
                        |> renderMatingHiveList
                        |> Expect.all
                            [ Query.hasNot [ Selector.attribute (Attr.attribute "aria-label" "Zmień nazwę") ]
                            , Query.hasNot [ Selector.text "✏️" ]
                            ]
            ]
        , describe "main settings tabs"
            [ test "defaults to Public Profile tab with six tabs in order and aria state" <|
                \_ ->
                    let
                        initModel =
                            Tuple.first (init baseFlags rootUrl)
                    in
                    Expect.all
                        [ \m -> Expect.equal TabPublicProfile m.settings.activeSettingsTab
                        , \_ ->
                            renderSettings (ModelUpdate.updateSettings (\settings -> { settings | activeSettingsTab = initModel.settings.activeSettingsTab }) baseModel)
                                |> Expect.all
                                    [ \q -> expectSettingsTabCount 6 q
                                    , \q -> expectSettingsTabAt 0 "settings-tab-general" q
                                    , \q -> expectSettingsTabAt 1 "settings-tab-public-profile" q
                                    , \q -> expectSettingsTabAt 2 "settings-tab-commercial-apiaries" q
                                    , \q -> expectSettingsTabAt 3 "settings-tab-varroa-monitoring" q
                                    , \q -> expectSettingsTabAt 4 "settings-tab-queen-rearing" q
                                    , \q -> expectSettingsTabAt 5 "settings-tab-mating-apiaries" q
                                    , \q -> expectSettingsTabLabel "settings-tab-general" "Ogólne" q
                                    , \q -> expectSettingsTabLabel "settings-tab-public-profile" "Profil publiczny" q
                                    , \q -> expectSettingsTabLabel "settings-tab-commercial-apiaries" "Pasieczyska towarowe" q
                                    , \q -> expectSettingsTabLabel "settings-tab-varroa-monitoring" "Monitorowanie warrozy" q
                                    , \q -> expectSettingsTabLabel "settings-tab-queen-rearing" "Hodowla matek" q
                                    , \q -> expectSettingsTabLabel "settings-tab-mating-apiaries" "Trutowiska" q
                                    , \q ->
                                        q
                                            |> Query.find [ testId "settings-tab-public-profile" ]
                                            |> Query.has [ Selector.class "min-h-11", Selector.attribute (Attr.attribute "role" "tab"), Selector.attribute (Attr.attribute "aria-selected" "true") ]
                                    , \q ->
                                        q
                                            |> Query.find [ testId "settings-tab-general" ]
                                            |> Query.has [ Selector.attribute (Attr.attribute "aria-selected" "false") ]
                                    , \q -> Query.has [ Selector.attribute (Attr.attribute "role" "tablist") ] q
                                    , \q -> Query.has [ testId "settings-section-public-profile" ] q
                                    , \q -> Query.hasNot [ testId "settings-section-ogolne" ] q
                                    , \q -> Query.hasNot [ testId "settings-section-pasieczyska" ] q
                                    , \q -> Query.hasNot [ testId "settings-section-warroza" ] q
                                    , \q -> Query.hasNot [ testId "settings-section-trutowiska" ] q
                                    , \q -> Query.hasNot [ testId "settings-section-queen-rearing" ] q
                                    ]
                        ]
                        initModel
            , test "switching to Commercial Apiaries renders only that content" <|
                \_ ->
                    let
                        model =
                            applyMsg (SwitchSettingsTab TabCommercialApiaries) baseModel
                    in
                    Expect.equal TabCommercialApiaries model.settings.activeSettingsTab
                        |> (\_ ->
                                renderSettings model
                                    |> Expect.all
                                        [ \q -> q |> Query.find [ testId "settings-tab-commercial-apiaries" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-selected" "true") ]
                                        , \q -> q |> Query.find [ testId "settings-tab-public-profile" ] |> Query.has [ Selector.attribute (Attr.attribute "aria-selected" "false") ]
                                        , \q -> Query.has [ testId "settings-section-pasieczyska" ] q
                                        , \q -> Query.hasNot [ testId "settings-section-public-profile" ] q
                                        , \q -> Query.hasNot [ testId "settings-section-ogolne" ] q
                                        , \q -> Query.hasNot [ testId "settings-section-warroza" ] q
                                        , \q -> Query.hasNot [ testId "settings-section-trutowiska" ] q
                                        , \q -> Query.hasNot [ testId "settings-section-queen-rearing" ] q
                                        ]
                           )
            , test "switching tabs changes only the active tab" <|
                \_ ->
                    let
                        next =
                            applyMsg (SwitchSettingsTab TabQueenRearing) baseModel
                    in
                    Expect.all
                        [ \_ -> Expect.equal TabQueenRearing next.settings.activeSettingsTab
                        , \_ -> Expect.equal (ModelUpdate.updateSettings (\sliceSettingsUpdate261 -> { sliceSettingsUpdate261 | activeSettingsTab = TabQueenRearing }) (baseModel)) next
                        ]
                        ()
            , test "English tab labels are rendered" <|
                \_ ->
                    renderSettingsWith EN (ModelUpdate.updateShell (\sliceShellUpdate860 -> { sliceShellUpdate860 | language = EN }) (baseModel))
                        |> Expect.all
                            [ \q -> expectSettingsTabLabel "settings-tab-general" "General" q
                            , \q -> expectSettingsTabLabel "settings-tab-public-profile" "Public Profile" q
                            , \q -> expectSettingsTabLabel "settings-tab-commercial-apiaries" "Commercial Apiaries" q
                            , \q -> expectSettingsTabLabel "settings-tab-varroa-monitoring" "Varroa Monitoring" q
                            , \q -> expectSettingsTabLabel "settings-tab-queen-rearing" "Queen Rearing" q
                            , \q -> expectSettingsTabLabel "settings-tab-mating-apiaries" "Mating Apiaries" q
                            ]
            , test "re-entering Settings resets the active tab to Public Profile" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateSettings (\sliceSettingsUpdate259 -> { sliceSettingsUpdate259 | activeSettingsTab = TabVarroaMonitoring }) (baseModel))

                        ( reset, _ ) =
                            navigateToView SettingsView model
                    in
                    Expect.equal TabPublicProfile reset.settings.activeSettingsTab
            , test "tabs are 44px touch targets and the tablist wraps" <|
                \_ ->
                    renderSettings (ModelUpdate.updateSettings (\sliceSettingsUpdate256 -> { sliceSettingsUpdate256 | activeSettingsTab = TabPublicProfile }) (baseModel))
                        |> Expect.all
                            [ \q -> q |> Query.find [ Selector.attribute (Attr.attribute "role" "tablist") ] |> Query.has [ Selector.style "flex-wrap" "wrap" ]
                            , \q ->
                                settingsTabButtons q
                                    |> Query.each
                                        (\buttonQuery ->
                                            buttonQuery
                                                |> Query.has [ Selector.class "min-h-11", Selector.attribute (Attr.attribute "role" "tab") ]
                                        )
            ]
        ]
    , describe "ulik types with chambers"
        [ test "UpdateUlikTypeChambers changes chambers for a ulik type" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate435 -> { sliceConfigUpdate435 | ulikTypes = [ { name = "Mini plus", chambers = 1 }, { name = "Apidea", chambers = 2 } ] }) (baseModel))

                    updated =
                        applyMsg (UpdateUlikTypeChambers "Apidea" 4) model
            in
            Expect.all
                [ \_ -> Expect.equal 4 (List.head (List.filter (\t -> t.name == "Apidea") updated.config.ulikTypes) |> Maybe.withDefault { name = "", chambers = 0 }).chambers
                , \_ -> Expect.equal 1 (List.head (List.filter (\t -> t.name == "Mini plus") updated.config.ulikTypes) |> Maybe.withDefault { name = "", chambers = 0 }).chambers
                ]
                ()

        , test "AddUlikType creates type with 1 chamber" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate430 -> { sliceConfigUpdate430 | ulikTypes = [ { name = "Mini plus", chambers = 1 } ] }) ((ModelUpdate.updateSettings (\sliceSettingsUpdate252 -> { sliceSettingsUpdate252 | newUlikTypeInput = "Apidea" }) (baseModel))))

                    updated =
                        applyMsg (AddUlikType model.settings.newUlikTypeInput) model
            in
            Expect.all
                [ \_ -> Expect.equal 2 (List.length updated.config.ulikTypes)
                , \_ -> Expect.equal 1 (List.head (List.filter (\t -> t.name == "Apidea") updated.config.ulikTypes) |> Maybe.withDefault { name = "", chambers = 0 }).chambers
                ]
                ()

        , test "RemoveUlikType removes type by name" <|
            \_ ->
                let
                    model =
                        (ModelUpdate.updateConfig (\sliceConfigUpdate424 -> { sliceConfigUpdate424 | ulikTypes = [ { name = "Mini plus", chambers = 1 }, { name = "Apidea", chambers = 2 } ] }) (baseModel))

                    updated =
                        applyMsg (RemoveUlikType "Apidea") model
            in
            Expect.all
                [ \_ -> Expect.equal 1 (List.length updated.config.ulikTypes)
                , \_ -> Expect.equal Nothing (List.head (List.filter (\t -> t.name == "Apidea") updated.config.ulikTypes))
                ]
                ()
        ]
    ]

