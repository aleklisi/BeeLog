module HiveSectionsTest exposing (suite)

import ModelUpdate
import Dict
import Expect
import Hive.DetailTabs as DetailTabs
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Main exposing (Flags, init)
import Navigation exposing (NavigationHistoryMode(..), applyNavigation)
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Helpers exposing (toggleHiveSection, workFrameTag)
import Types.Hive exposing (Hive)
import Types.Language exposing (Language(..))
import Types.Note exposing (Note)
import Types.User exposing (AuthState(..), User)
import Update.BreedingEvaluation exposing (updateBreedingEvaluation)
import Update.Hive exposing (updateHive)
import Update.Notes exposing (updateNotes)
import Update.Varroa exposing (updateVarroa)
import Url
import Views.HiveDetail exposing (hiveDetailView)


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
    { id = "h1"
    , apiaryId = "a1"
    , name = "Ul 1"
    , hiveType = "korpusowy"
    , frameType = "Dadant"
    , broodFrameType = "Dadant"
    , broodFrameCount = 10
    , maxBroodFrames = 10
    , hasSuper = False
    , superFrameType = "Dadant 1/2"
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 10
    , nfcLink = ""
    , queen = { hasOpalit = True, color = "blue", number = "12", breedLine = "" }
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
    , varroaMonitoringEnabled = False
    , isActive = True
    }


baseApiary : Apiary
baseApiary =
    { id = "a1"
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
    , pollenTrappingEnabled = True
    }


baseUser : User
baseUser =
    { uid = "user-1", email = "user@example.test" }


hiveInfo : { apiaryId : String, hiveId : String, hiveName : String }
hiveInfo =
    { apiaryId = "a1", hiveId = "h1", hiveName = "Ul 1" }


renderHiveDetail : Language -> Model -> Query.Single Msg
renderHiveDetail lang model =
    let
        tr =
            translationsFor lang
    in
    hiveDetailView tr.hiveDetail tr.hiveActions baseUser hiveInfo model
        |> Query.fromHtml


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateData (\sliceDataUpdate423 -> { sliceDataUpdate423 | hives = [ baseHive ], apiaries = [ baseApiary ] }) (ModelUpdate.updateShell (\sliceShellUpdate928 -> { sliceShellUpdate928 | currentDate = "2026-06-10", authState = LoggedIn baseUser, language = PL, viewState = HiveDetailView hiveInfo }) (model)))


sampleNote : String -> String -> Int -> List String -> Note
sampleNote id text epoch tags =
    { id = id
    , text = text
    , authorId = "user-1"
    , authorEmail = "user@example.test"
    , timestamp = "2026-06-10 10:00"
    , timestampEpoch = epoch
    , timestampDate = "2026-06-10"
    , tags = tags
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


suite : Test
suite =
    describe "hive section state and commercial hive detail tabs"
        [ describe "ulik collapsible sections"
            [ test "opens the single settings section" <|
                \_ ->
                    Expect.equal [ "settings" ] (toggleHiveSection "settings" [])
            , test "closes the single settings section" <|
                \_ ->
                    Expect.equal [] (toggleHiveSection "settings" [ "settings" ])
            ]
        , describe "availableHiveDetailTabs and effectiveHiveDetailTab"
            [ test "shows only always-present tabs when all conditional features are disabled" <|
                \_ ->
                    Expect.equal
                        [ StateTab, QueenTab, VarroaTreatmentTab, SettingsTab ]
                        (DetailTabs.availableHiveDetailTabs baseModel baseHive)
            , test "orders all conditional tabs correctly when global and per-hive flags are enabled" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateConfig (\sliceConfigUpdate496 -> { sliceConfigUpdate496 | enableVarroaMonitoring = True, enableBreedingEvaluation = True }) (baseModel))

                        hive =
                            { baseHive
                                | usesWorkFrame = True
                                , varroaMonitoringEnabled = True
                                , breedingEvaluationEnabled = True
                                , pollenTrap = "powalkowy"
                            }
                    in
                    Expect.equal
                        [ StateTab, QueenTab, WorkFrameTab, VarroaTab, VarroaTreatmentTab, EvaluationTab, PollenTab, SettingsTab ]
                        (DetailTabs.availableHiveDetailTabs model hive)
            , test "hides varroa and evaluation tabs when global toggles are off even if hive flags are on" <|
                \_ ->
                    let
                        hive =
                            { baseHive
                                | varroaMonitoringEnabled = True
                                , breedingEvaluationEnabled = True
                                , pollenTrap = ""
                            }
                    in
                    Expect.equal
                        [ StateTab, QueenTab, VarroaTreatmentTab, SettingsTab ]
                        (DetailTabs.availableHiveDetailTabs baseModel hive)
            , test "hides PollenTab and falls back to StateTab when apiary pollen trapping is disabled" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateData (\sliceDataUpdate421 -> { sliceDataUpdate421 | apiaries = [ { baseApiary | pollenTrappingEnabled = False } ] }) (baseModel))

                        hive =
                            { baseHive | pollenTrap = "dennicowy" }
                    in
                    Expect.all
                        [ \_ ->
                            Expect.equal False
                                (List.member PollenTab (DetailTabs.availableHiveDetailTabs model hive))
                        , \_ ->
                            Expect.equal StateTab
                                (DetailTabs.effectiveHiveDetailTab (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate591 -> { sliceHiveDetailUpdate591 | hiveDetailTab = PollenTab }) (model)) hive)
                        ]
                        ()
            , test "falls back to StateTab when active conditional tab is no longer available" <|
                \_ ->
                    Expect.equal StateTab
                        (DetailTabs.effectiveHiveDetailTab (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate590 -> { sliceHiveDetailUpdate590 | hiveDetailTab = WorkFrameTab }) (baseModel)) baseHive)
            , test "keeps active tab when available" <|
                \_ ->
                    Expect.equal WorkFrameTab
                        (DetailTabs.effectiveHiveDetailTab
                            (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate588 -> { sliceHiveDetailUpdate588 | hiveDetailTab = WorkFrameTab }) (baseModel))
                            { baseHive | usesWorkFrame = True }
                        )
            ]
        , describe "special notes filtering, legacy predicates, and deduplication"
            [ test "recognizes legacy work frame, varroa, and evaluation notes and excludes plain notes" <|
                \_ ->
                    let
                        wfTagNote =
                            sampleNote "wf1" "Wycięto sekcję" 100 [ workFrameTag ]

                        wfMarkerNote =
                            sampleNote "wf2" "[BeeLog ramka pracy v1]\nSekcja: 1" 200 []

                        varroaNote =
                            sampleNote "v1" "[BeeLog warroza v1]\n[METODA] na100pszczol\n[DATA] 2026-06-10\n[WYNIK] 2.0" 300 []

                        evalNote =
                            sampleNote "e1" "[BeeLog ocena hodowlana v1]\n[DATA] Data przeglądu: 2026-06-10\n[Q1] Ile ramek?: 3" 400 []

                        plainNote =
                            sampleNote "p1" "Zwykła notatka o warrozie i ramce pracy" 500 []
                    in
                    Expect.all
                        [ \_ -> Expect.equal True (DetailTabs.isLegacySpecialNote WorkFrameTab wfTagNote)
                        , \_ -> Expect.equal True (DetailTabs.isLegacySpecialNote WorkFrameTab wfMarkerNote)
                        , \_ -> Expect.equal False (DetailTabs.isLegacySpecialNote WorkFrameTab plainNote)
                        , \_ -> Expect.equal True (DetailTabs.isLegacySpecialNote VarroaTab varroaNote)
                        , \_ -> Expect.equal False (DetailTabs.isLegacySpecialNote VarroaTab plainNote)
                        , \_ -> Expect.equal True (DetailTabs.isLegacySpecialNote EvaluationTab evalNote)
                        , \_ -> Expect.equal False (DetailTabs.isLegacySpecialNote EvaluationTab plainNote)
                        ]
                        ()
            , test "mergeSpecialNotes deduplicates by id and sorts descending by timestampEpoch" <|
                \_ ->
                    let
                        fetched =
                            [ sampleNote "n1" "[BeeLog ramka pracy v1]\nSekcja: 1" 100 []
                            , sampleNote "n2" "[BeeLog ramka pracy v1]\nSekcja: 2" 300 []
                            ]

                        loaded =
                            [ sampleNote "n2" "[BeeLog ramka pracy v1]\nSekcja: 2" 300 []
                            , sampleNote "n3" "Stare wycięcie" 200 [ workFrameTag ]
                            , sampleNote "n4" "Zwykła notatka" 400 []
                            ]

                        merged =
                            DetailTabs.mergeSpecialNotes WorkFrameTab fetched loaded
                    in
                    Expect.equal [ "n2", "n3", "n1" ] (List.map .id merged)
            ]
        , describe "hiveDetailView rendering per tab"
            [ test "renders tab bar with StateTab selected by default and no collapsible hive-section toggles" <|
                \_ ->
                    let
                        query =
                            renderHiveDetail PL baseModel
                    in
                    Expect.all
                        [ \_ ->
                            query
                                |> Query.find [ testId "hive-detail-tabs" ]
                                |> Query.find [ testId "hive-detail-tab-state" ]
                                |> Query.has [ Selector.attribute (Attr.attribute "aria-selected" "true") ]
                        , \_ ->
                            query
                                |> Query.findAll [ testId "hive-section-toggle-settings" ]
                                |> Query.count (Expect.equal 0)
                        , \_ ->
                            query
                                |> Query.has [ Selector.text "Szybka notatka" ]
                        ]
                        ()
            , test "QueenTab shows queen fields and hides function toggles; SettingsTab shows function toggles and hides queen fields" <|
                \_ ->
                    let
                        queenQuery =
                            renderHiveDetail PL (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate585 -> { sliceHiveDetailUpdate585 | hiveDetailTab = QueenTab }) (baseModel))

                        settingsQuery =
                            renderHiveDetail PL
                                (ModelUpdate.updateConfig (\sliceConfigUpdate494 -> { sliceConfigUpdate494 | enableVarroaMonitoring = True, enableBreedingEvaluation = True }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate581 -> { sliceHiveDetailUpdate581 | hiveDetailTab = SettingsTab }) (baseModel))))
                    in
                    Expect.all
                        [ \_ ->
                            queenQuery
                                |> Query.has [ testId "hive-queen-has-opalit" ]
                        , \_ ->
                            queenQuery
                                |> Query.findAll [ testId "hive-function-toggles" ]
                                |> Query.count (Expect.equal 0)
                        , \_ ->
                            settingsQuery
                                |> Query.find [ testId "hive-function-toggles" ]
                                |> Query.has
                                    [ testId "work-frame-toggle"
                                    , testId "hive-varroa-monitoring-toggle"
                                    , testId "hive-breeding-evaluation-toggle"
                                    ]
                        , \_ ->
                            settingsQuery
                                |> Query.findAll [ testId "hive-queen-has-opalit" ]
                                |> Query.count (Expect.equal 0)
                        ]
                        ()
            , test "PollenTab renders the pollen collection form and history in PL and EN" <|
                \_ ->
                    let
                        hive =
                            { baseHive | pollenTrap = "dennicowy" }

                        plQuery =
                            renderHiveDetail PL (ModelUpdate.updateData (\sliceDataUpdate417 -> { sliceDataUpdate417 | hives = [ hive ] }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate576 -> { sliceHiveDetailUpdate576 | hiveDetailTab = PollenTab }) (baseModel))))

                        enQuery =
                            renderHiveDetail EN (ModelUpdate.updateData (\sliceDataUpdate414 -> { sliceDataUpdate414 | hives = [ hive ] }) (ModelUpdate.updateShell (\sliceShellUpdate923 -> { sliceShellUpdate923 | language = EN }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate570 -> { sliceHiveDetailUpdate570 | hiveDetailTab = PollenTab }) (baseModel)))))
                    in
                    Expect.all
                        [ \_ ->
                            plQuery
                                |> Query.find [ testId "pollen-form-date" ]
                                |> Query.has [ Selector.attribute (Attr.value "2026-06-10") ]
                        , \_ ->
                            plQuery
                                |> Query.find [ testId "pollen-form-grams" ]
                                |> Query.has [ Selector.attribute (Attr.value "") ]
                        , \_ ->
                            plQuery
                                |> Query.find [ testId "pollen-form-save" ]
                                |> Query.has [ Selector.text "Zapisz pobranie" ]
                        , \_ ->
                            plQuery
                                |> Query.find [ testId "hive-special-notes" ]
                                |> Query.has [ Selector.text "Historia pobrań pyłku" ]
                        , \_ ->
                            enQuery
                                |> Query.find [ testId "pollen-form-save" ]
                                |> Query.has [ Selector.text "Save collection" ]
                        , \_ ->
                            enQuery
                                |> Query.find [ testId "hive-special-notes" ]
                                |> Query.has [ Selector.text "Pollen collection history" ]
                        ]
                        ()
            , test "WorkFrameTab renders empty state, error with retry, and loaded special notes" <|
                \_ ->
                    let
                        hive =
                            { baseHive | usesWorkFrame = True }

                        emptyQuery =
                            renderHiveDetail PL
                                (ModelUpdate.updateData (\sliceDataUpdate410 -> { sliceDataUpdate410 | hives = [ hive ] }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate563 -> { sliceHiveDetailUpdate563 | hiveDetailTab = WorkFrameTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just WorkFrameTab, hiveSpecialNotesStatus = SpecialNotesLoaded [] }) (baseModel))))

                        errorQuery =
                            renderHiveDetail PL
                                (ModelUpdate.updateData (\sliceDataUpdate405 -> { sliceDataUpdate405 | hives = [ hive ] }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate555 -> { sliceHiveDetailUpdate555 | hiveDetailTab = WorkFrameTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just WorkFrameTab, hiveSpecialNotesStatus = SpecialNotesFailed "boom" }) (baseModel))))

                        loadedQuery =
                            renderHiveDetail PL
                                (ModelUpdate.updateData (\sliceDataUpdate399 -> { sliceDataUpdate399 | hives = [ hive ] }) ((ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate546 -> { sliceHiveDetailUpdate546 | hiveDetailTab = WorkFrameTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just WorkFrameTab, hiveSpecialNotesStatus = SpecialNotesLoaded [ sampleNote "wf-1" "Wycięcie sekcji 1" 500 [ workFrameTag ] ] }) (baseModel))))
                    in
                    Expect.all
                        [ \_ ->
                            emptyQuery
                                |> Query.has [ testId "hive-special-notes-empty" ]
                        , \_ ->
                            errorQuery
                                |> Query.has
                                    [ testId "hive-special-notes-error"
                                    , testId "hive-special-notes-retry"
                                    ]
                        , \_ ->
                            loadedQuery
                                |> Query.find [ testId "hive-special-notes" ]
                                |> Query.has [ Selector.text "Wycięcie sekcji 1" ]
                        ]
                        ()
            ]
        , describe "tab state updates, special notes refresh, and navigation reset"
            [ test "switching to non-special tab produces Cmd.none and does not start loading" <|
                \_ ->
                    let
                        ( updated, cmd ) =
                            updateHive (SetHiveDetailTab QueenTab) baseModel
                                |> Maybe.withDefault ( baseModel, Cmd.none )
                    in
                    Expect.all
                        [ \_ -> Expect.equal QueenTab updated.hiveDetail.hiveDetailTab
                        , \_ -> Expect.equal Cmd.none cmd
                        , \_ -> Expect.equal SpecialNotesNotLoaded updated.hiveDetail.hiveSpecialNotesStatus
                        ]
                        ()
            , test "switching to special tab sets SpecialNotesLoading and ignores mismatched responses" <|
                \_ ->
                    let
                        ( loadingModel, _ ) =
                            updateHive (SetHiveDetailTab WorkFrameTab) baseModel
                                |> Maybe.withDefault ( baseModel, Cmd.none )

                        ( afterMismatch, _ ) =
                            updateHive
                                (HiveSpecialNotesReceived
                                    (Ok { hiveId = "other-hive", kind = "work-frame", notes = [], error = Nothing })
                                )
                                loadingModel
                                |> Maybe.withDefault ( loadingModel, Cmd.none )

                        ( afterMatch, _ ) =
                            updateHive
                                (HiveSpecialNotesReceived
                                    (Ok { hiveId = "h1", kind = "work-frame", notes = [], error = Nothing })
                                )
                                afterMismatch
                                |> Maybe.withDefault ( afterMismatch, Cmd.none )
                    in
                    Expect.all
                        [ \_ -> Expect.equal SpecialNotesLoading loadingModel.hiveDetail.hiveSpecialNotesStatus
                        , \_ -> Expect.equal SpecialNotesLoading afterMismatch.hiveDetail.hiveSpecialNotesStatus
                        , \_ -> Expect.equal (SpecialNotesLoaded []) afterMatch.hiveDetail.hiveSpecialNotesStatus
                        ]
                        ()
            , test "saving a special note on the active tab triggers SpecialNotesLoading to refresh" <|
                \_ ->
                    let
                        wfModel =
                            (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate536 -> { sliceHiveDetailUpdate536 | hiveDetailTab = WorkFrameTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just WorkFrameTab, hiveSpecialNotesStatus = SpecialNotesLoaded [] }) (baseModel))

                        ( afterWf, _ ) =
                            updateNotes (WorkFrameCutSaved { apiaryId = "a1", hiveId = "h1", section = 1, cutDate = "2026-06-10" }) wfModel
                                |> Maybe.withDefault ( wfModel, Cmd.none )

                        evalModel =
                            (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate525 -> { sliceHiveDetailUpdate525 | hiveDetailTab = EvaluationTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just EvaluationTab, hiveSpecialNotesStatus = SpecialNotesLoaded [] }) (baseModel))

                        ( afterEval, _ ) =
                            updateBreedingEvaluation (BreedingEvaluationSaved { apiaryId = "a1", hiveId = "h1" }) evalModel
                                |> Maybe.withDefault ( evalModel, Cmd.none )

                        varroaModel =
                            (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate513 -> { sliceHiveDetailUpdate513 | hiveDetailTab = VarroaTab, hiveSpecialNotesHiveId = "h1", hiveSpecialNotesKind = Just VarroaTab, hiveSpecialNotesStatus = SpecialNotesLoaded [] }) (baseModel))

                    in
                    Expect.all
                        [ \_ -> Expect.equal SpecialNotesLoading afterWf.hiveDetail.hiveSpecialNotesStatus
                        , \_ -> Expect.equal SpecialNotesLoading afterEval.hiveDetail.hiveSpecialNotesStatus
                        ]
                        ()
            , test "navigating to HiveDetailView resets hiveDetailTab to StateTab" <|
                \_ ->
                    let
                        ( navigated, _ ) =
                            applyNavigation KeepHistory
                                (HiveDetailView hiveInfo)
                                (ModelUpdate.updateHiveDetail (\sliceHiveDetailUpdate500 -> { sliceHiveDetailUpdate500 | hiveDetailTab = QueenTab }) (baseModel))
                    in
                    Expect.equal StateTab navigated.hiveDetail.hiveDetailTab
            ]
        ]
