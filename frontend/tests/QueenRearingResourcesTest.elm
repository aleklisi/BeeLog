module QueenRearingResourcesTest exposing (suite)

import ModelUpdate
import Dict
import Expect
import Html.Attributes as Attr
import I18n exposing (translationsFor)
import Main exposing (Flags, init, update)
import QueenRearing.Occupancy as Occupancy
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Types.QueenRearing as QR
import Url
import Views.QueenRearingResources exposing (queenRearingResourcesView)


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


baseModel : Model
baseModel =
    let
        model =
            Tuple.first (init baseFlags rootUrl)
    in
    (ModelUpdate.updateData (\sliceDataUpdate424 -> { sliceDataUpdate424 | queenRearingData = QR.QueenRearingData
                [ breederQueen "q1" ]
                [ colony "s1" 5, colony "s2" 6 ]
                [ colony "f1" 12 ]
                [ breedingFrame "fr1" "RF-1" 24 ]
                [] }) (ModelUpdate.updateShell (\sliceShellUpdate929 -> { sliceShellUpdate929 | viewState = QueenRearingResourcesView, language = PL }) (model)))


breederQueen : String -> QR.BreederQueen
breederQueen id =
    { id = id
    , breed = "car"
    , line = "Galicja"
    , markingColor = "blue"
    , markingCode = "1"
    , hiveNumber = 7
    , active = True
    }


colony : String -> Int -> QR.Colony
colony id hiveNumber =
    { id = id
    , name = ""
    , hiveNumber = hiveNumber
    , availability = Occupancy.Available
    , completedSeries = 0
    , activeBatchId = Nothing
    }


breedingFrame : String -> String -> Int -> QR.BreedingFrame
breedingFrame id number larvaeCount =
    { id = id
    , number = number
    , larvaeCount = larvaeCount
    , nfcTagId = "TAG-1"
    , nfcLink = "#breeding-frame/" ++ id
    }


renderResources : Model -> Query.Single Msg
renderResources model =
    queenRearingResourcesView (translationsFor PL).common model
        |> Query.fromHtml


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


suite : Test
suite =
    describe "Queen rearing resources tabs"
        [ test "defaults to the breeder queens tab on init" <|
            \_ ->
                Expect.equal QRResourcesTabBreederQueens
                    (Tuple.first (init baseFlags rootUrl)).queenRearing.queenRearingResourcesTab
        , test "switching tabs updates only the active tab field" <|
            \_ ->
                let
                    model =
                        baseModel

                    ( next, _ ) =
                        update (SetQueenRearingResourcesTab QRResourcesTabFinishers) model
                in
                Expect.all
                    [ \_ -> Expect.equal QRResourcesTabFinishers next.queenRearing.queenRearingResourcesTab
                    , \_ -> Expect.equal model.settings.activeSettingsTab next.settings.activeSettingsTab
                    , \_ -> Expect.equal model.queenRearing.queenRearingForm next.queenRearing.queenRearingForm
                    , \_ -> Expect.equal model.data.queenRearingData next.data.queenRearingData
                    ]
                    ()
        , test "renders four tabs with the breeder queens tab active by default" <|
            \_ ->
                let
                    view =
                        renderResources baseModel
                in
                Expect.all
                    [ \_ ->
                        view
                            |> Query.find [ testId "qr-resources-view-switcher" ]
                            |> Query.findAll [ Selector.tag "button" ]
                            |> Query.count (Expect.equal 4)
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-breederQueens" ]
                            |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "true") ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-starterColonies" ]
                            |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "false") ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resource-section-breederQueens" ]
                            |> Query.has [ Selector.text "7 · car Galicja" ]
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-section-starterColonies" ]
                            |> Query.count (Expect.equal 0)
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-section-finisherColonies" ]
                            |> Query.count (Expect.equal 0)
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-section-breedingFrames" ]
                            |> Query.count (Expect.equal 0)
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-toggle-breederQueens" ]
                            |> Query.count (Expect.equal 0)
                    ]
                    ()
        , test "shows counts in tab labels" <|
            \_ ->
                let
                    view =
                        renderResources baseModel
                in
                Expect.all
                    [ \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-breederQueens" ]
                            |> Query.has [ Selector.text "Matki reproduktorki", Selector.text "1" ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-starterColonies" ]
                            |> Query.has [ Selector.text "Startery", Selector.text "2" ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-finisherColonies" ]
                            |> Query.has [ Selector.text "Finishery", Selector.text "1" ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-breedingFrames" ]
                            |> Query.has [ Selector.text "Ramki hodowlane", Selector.text "1" ]
                    ]
                    ()
        , test "renders only the active tab content" <|
            \_ ->
                let
                    view =
                        renderResources (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate361 -> { sliceQueenRearingUpdate361 | queenRearingResourcesTab = QRResourcesTabStarters }) (baseModel))
                in
                Expect.all
                    [ \_ ->
                        view
                            |> Query.find [ testId "qr-resources-tab-starterColonies" ]
                            |> Query.has [ Selector.attribute (Attr.attribute "aria-pressed" "true") ]
                    , \_ ->
                        view
                            |> Query.find [ testId "qr-resource-section-starterColonies" ]
                            |> Query.has [ Selector.text "5" ]
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-section-breederQueens" ]
                            |> Query.count (Expect.equal 0)
                    , \_ ->
                        view
                            |> Query.findAll [ testId "qr-resource-section-breedingFrames" ]
                            |> Query.count (Expect.equal 0)
                    ]
                    ()
        , test "preserves form draft when switching tabs" <|
            \_ ->
                let
                    draft =
                        Dict.fromList [ ( "starterColonies.hiveNumber", "42" ) ]

                    model =
                        (ModelUpdate.updateQueenRearing (\sliceQueenRearingUpdate360 -> { sliceQueenRearingUpdate360 | queenRearingForm = draft }) (baseModel))

                    ( next, _ ) =
                        update (SetQueenRearingResourcesTab QRResourcesTabFinishers) model
                in
                Expect.equal (Just "42") (Dict.get "starterColonies.hiveNumber" next.queenRearing.queenRearingForm)
        ]
