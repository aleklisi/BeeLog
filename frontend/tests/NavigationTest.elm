module NavigationTest exposing (suite)

import ModelUpdate
import Expect
import Main exposing (Flags, init, update)
import Url
import Test exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)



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
    Tuple.first (init baseFlags rootUrl)


signedInModel : Model
signedInModel =
    Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) baseModel)


navigate : ViewState -> Model -> Model
navigate state model =
    Tuple.first (update (NavigateTo state) model)


goBack : ViewState -> Model -> Model
goBack fallback model =
    Tuple.first (update (NavigateBack fallback) model)


onUrlChange : String -> Model -> Model
onUrlChange path model =
    Tuple.first (update (UrlChanged { rootUrl | path = path }) model)


ulikList : ViewState
ulikList =
    UlikListView { apiaryId = "apiary-1", apiaryName = "Trutowisko" }


ulikDetail : ViewState
ulikDetail =
    UlikDetailView { apiaryId = "apiary-1", ulikId = "ulik-1", ulikName = "Ulik 1" }


suite : Test
suite =
    describe "contextual back navigation"
        [ describe "forward navigation"
            [ test "records the view being left" <|
                \_ ->
                    let
                        model =
                            navigate MatingApiariesView signedInModel
                    in
                    Expect.equal [ TodoView ] model.shell.viewHistory
            , test "records a projection before opening a detail" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate ulikList
                                |> navigate ulikDetail
                    in
                    Expect.equal [ ulikList, MatingApiariesView, TodoView ] model.shell.viewHistory
            , test "does not duplicate the current view" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate MatingApiariesView
                    in
                    Expect.equal [ TodoView ] model.shell.viewHistory
            , test "caps the history at 20 entries" <|
                \_ ->
                    let
                        model =
                            List.range 1 25
                                |> List.foldl
                                    (\index current ->
                                        navigate
                                            (HiveDetailView { apiaryId = "apiary-1", hiveId = "hive-" ++ String.fromInt index, hiveName = "Hive" })
                                            current
                                    )
                                    signedInModel
                    in
                    Expect.equal 20 (List.length model.shell.viewHistory)
            ]
        , describe "back navigation"
            [ test "pops the most recent view without recording the current one" <|
                \_ ->
                    let
                        beforeBack =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate ulikList
                                |> navigate ulikDetail

                        afterBack =
                            goBack TodoView beforeBack

                        afterSecondBack =
                            goBack TodoView afterBack
                    in
                    Expect.equal
                        [ ( ulikList, [ MatingApiariesView, TodoView ] )
                        , ( MatingApiariesView, [ TodoView ] )
                        ]
                        [ ( afterBack.shell.viewState, afterBack.shell.viewHistory )
                        , ( afterSecondBack.shell.viewState, afterSecondBack.shell.viewHistory )
                        ]
            , test "returns to the detail's projection after opening it from a projection" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate ulikList
                                |> navigate ulikDetail
                                |> goBack TodoView
                    in
                    Expect.equal ulikList model.shell.viewState
            , test "uses the context fallback when history is empty" <|
                \_ ->
                    let
                        model =
                            goBack TodoView signedInModel
                    in
                    Expect.equal ( TodoView, [] ) ( model.shell.viewState, model.shell.viewHistory )
            ]
        , describe "history exclusions and resets"
            [ test "does not record the login view" <|
                \_ ->
                    Expect.equal [] (navigate TodoView baseModel).shell.viewHistory
            , test "does not record public views" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate915 -> { sliceShellUpdate915 | viewState = PublicProfileView "beekeeper" }) (signedInModel))
                    in
                    Expect.equal [] (navigate TodoView model).shell.viewHistory
            , test "clears the history on sign-in" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate914 -> { sliceShellUpdate914 | viewHistory = [ ulikList, TodoView ] }) (baseModel))
                    in
                    Expect.equal [] ((Tuple.first (update (AuthStateUpdated { uid = "user-1", email = "user@example.test" }) model)).shell.viewHistory)
            , test "clears the history on sign-out" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate912 -> { sliceShellUpdate912 | viewHistory = [ ulikList, TodoView ] }) (signedInModel))
                    in
                    Expect.equal [] ((Tuple.first (update ClickLogout model)).shell.viewHistory)
            , test "clears the history when a module is disabled" <|
                \_ ->
                    let
                        model =
                            (ModelUpdate.updateShell (\sliceShellUpdate909 -> { sliceShellUpdate909 | viewHistory = [ ulikList, TodoView ] }) (signedInModel))
                    in
                    Expect.equal [] ((Tuple.first (update ToggleEnableTrutowiska model)).shell.viewHistory)
            ]
        , describe "browser URL navigation"
            [ test "treats the URL change caused by NavigateTo as an echo" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> onUrlChange "/panel/trutowiska"
                    in
                    Expect.equal ( MatingApiariesView, [ TodoView ], "/panel/trutowiska" )
                        ( model.shell.viewState, model.shell.viewHistory, model.shell.url.path )
            , test "browser Back pops the matching head of the history" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate ulikList
                                |> onUrlChange "/panel/trutowiska"
                    in
                    Expect.equal ( MatingApiariesView, [ TodoView ] )
                        ( model.shell.viewState, model.shell.viewHistory )
            , test "browser Forward records the current view" <|
                \_ ->
                    let
                        model =
                            signedInModel
                                |> navigate MatingApiariesView
                                |> navigate ulikList
                                |> onUrlChange "/panel/trutowiska"
                                |> onUrlChange "/panel/pasieki/apiary-1/uliki"
                    in
                    Expect.equal
                        ( UlikListView { apiaryId = "apiary-1", apiaryName = "" }, [ MatingApiariesView, TodoView ] )
                        ( model.shell.viewState, model.shell.viewHistory )
            , test "unknown URL only updates the stored URL" <|
                \_ ->
                    let
                        model =
                            onUrlChange "/foo/bar" signedInModel
                    in
                    Expect.equal ( TodoView, "/foo/bar" )
                        ( model.shell.viewState, model.shell.url.path )
            ]
        ]
