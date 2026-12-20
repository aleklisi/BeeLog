module TrutowskoTabsTest exposing (suite)

import ModelUpdate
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


baseUlik : UlikWeselny
baseUlik =
    { id = "ulik-1"
    , apiaryId = "apiary-1"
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


baseApiary : Apiary
baseApiary =
    { id = "apiary-1"
    , name = "Trutowisko 1"
    , apiaryType = "trutowisko"
    , adminId = "user-1"
    , nfcLink = ""
    , order = 0
    , hiveCount = 0
    , ulikCount = 1
    , ulikStateCounts = Dict.empty
    , frameTypeCounts = Dict.empty
    , uliki = [ baseUlik ]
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
    (ModelUpdate.updateConfig (\sliceConfigUpdate501 -> { sliceConfigUpdate501 | enableTrutowiska = True }) (ModelUpdate.updateData (\sliceDataUpdate434 -> { sliceDataUpdate434 | apiaries = [ baseApiary ], apiariesLoaded = True }) (ModelUpdate.updateShell (\sliceShellUpdate936 -> { sliceShellUpdate936 | authState = LoggedIn baseUser, language = PL, currentDate = "2026-12-16" }) ((ModelUpdate.updateApiaryList (\sliceApiaryListUpdate419 -> { sliceApiaryListUpdate419 | apiaryFilter = "trutowisko" }) (model))))))


testId : String -> Selector.Selector
testId id =
    Selector.attribute (Attr.attribute "data-testid" id)


render : Model -> Query.Single Msg
render model =
    apiariesView (translationsFor PL).apiaryList model |> Query.fromHtml


suite : Test
suite =
    describe "mating apiaries list tabs"
        [ test "shows both tabs with Trutowiska active and the apiary list" <|
            \_ ->
                render baseModel
                    |> Expect.all
                        [ \q -> Query.has [ testId "trutowsk-tab-trutowiska", Selector.attribute (Attr.attribute "aria-selected" "true") ] q
                        , \q -> Query.has [ testId "trutowsk-tab-zapotrzebowanie", Selector.attribute (Attr.attribute "aria-selected" "false") ] q
                        , \q -> Query.has [ testId "apiary-card" ] q
                        , \q -> Query.hasNot [ testId "zapotrzebowanie-search" ] q
                        ]
        , test "switching to the demand tab shows the form and hides the apiary list" <|
            \_ ->
                let
                    model =
                        Tuple.first (update (SetTrutowskActiveTab "zapotrzebowanie") baseModel)
                in
                render model
                    |> Expect.all
                        [ \q -> Query.has [ testId "trutowsk-tab-zapotrzebowanie", Selector.attribute (Attr.attribute "aria-selected" "true") ] q
                        , \q -> Query.has [ testId "trutowsk-tab-trutowiska", Selector.attribute (Attr.attribute "aria-selected" "false") ] q
                        , \q -> Query.has [ testId "zapotrzebowanie-search" ] q
                        , \q -> Query.hasNot [ testId "apiary-card" ] q
                        ]
        , test "switching back to Trutowiska restores the list and keeps demand form state" <|
            \_ ->
                let
                    withForm =
                        (ModelUpdate.updateUlikList (\sliceUlikListUpdate669 -> { sliceUlikListUpdate669 | zapotrzebowanieLiczbaMatek = "5", zapotrzebowanieTryb = "szukajUliki" }) (baseModel))

                    demandTab =
                        Tuple.first (update (SetTrutowskActiveTab "zapotrzebowanie") withForm)

                    listTab =
                        Tuple.first (update (SetTrutowskActiveTab "trutowiska") demandTab)
                in
                render listTab
                    |> Expect.all
                        [ \q -> Query.has [ testId "trutowsk-tab-trutowiska", Selector.attribute (Attr.attribute "aria-selected" "true") ] q
                        , \q -> Query.has [ testId "apiary-card" ] q
                        , \q -> Query.hasNot [ testId "zapotrzebowanie-search" ] q
                        , \_ -> Expect.equal "5" listTab.ulikList.zapotrzebowanieLiczbaMatek
                        ]
        ]
