module Route exposing (Route(..), fromUrl, routeForViewState, routeParser, sameViewTarget, toPath, viewStateForRoute)

import PublicProfile exposing (validSlug)
import Types.Core exposing (ViewState(..))
import Url exposing (Url)
import Url.Parser as Parser exposing ((</>))


type Route
    = Landing
    | Login
    | PublicDirectory
    | PublicProfile String
    | Apiaries
    | MatingApiaries
    | CommercialApiaries
    | Todo
    | QueenRearing
    | QueenRearingBatch String
    | QueenRearingResources
    | QueenResourceDetail String String
    | HiveList String
    | HiveDetail String String
    | UlikList String
    | UlikDetail String String
    | Settings
    | Performance
    | NotFound


routeParser =
    Parser.oneOf
        [ Parser.map Landing Parser.top
        , Parser.map Landing (Parser.s "index.html")
        , Parser.map Landing (Parser.s "frontend" </> Parser.s "index.html")
        , Parser.map Login (Parser.s "login")
        , Parser.map PublicDirectory (Parser.s "nasze-pasieki")
        , Parser.map QueenRearingBatch (Parser.s "panel" </> Parser.s "hodowla" </> Parser.s "serie" </> Parser.string)
        , Parser.map QueenResourceDetail (Parser.s "panel" </> Parser.s "hodowla" </> Parser.s "zasoby" </> Parser.string </> Parser.string)
        , Parser.map QueenRearingResources (Parser.s "panel" </> Parser.s "hodowla" </> Parser.s "zasoby")
        , Parser.map QueenRearing (Parser.s "panel" </> Parser.s "hodowla")
        , Parser.map HiveDetail (Parser.s "panel" </> Parser.s "pasieki" </> Parser.string </> Parser.s "ule" </> Parser.string)
        , Parser.map HiveList (Parser.s "panel" </> Parser.s "pasieki" </> Parser.string </> Parser.s "ule")
        , Parser.map UlikDetail (Parser.s "panel" </> Parser.s "pasieki" </> Parser.string </> Parser.s "uliki" </> Parser.string)
        , Parser.map UlikList (Parser.s "panel" </> Parser.s "pasieki" </> Parser.string </> Parser.s "uliki")
        , Parser.map MatingApiaries (Parser.s "panel" </> Parser.s "trutowiska")
        , Parser.map CommercialApiaries (Parser.s "panel" </> Parser.s "towarowe")
        , Parser.map Todo (Parser.s "panel" </> Parser.s "todo")
        , Parser.map Settings (Parser.s "panel" </> Parser.s "ustawienia")
        , Parser.map Performance (Parser.s "panel" </> Parser.s "statystyki")
        , Parser.map Apiaries (Parser.s "panel")
        , Parser.map PublicProfile Parser.string
        ]


fromUrl : Url -> Route
fromUrl url =
    let
        normalizedPath =
            if String.endsWith "/" url.path && url.path /= "/" then
                String.dropRight 1 url.path

            else if String.isEmpty url.path then
                "/"

            else
                url.path

        normalizedUrl =
            { url | path = normalizedPath }
    in
    case Parser.parse routeParser normalizedUrl of
        Just (PublicProfile slug) ->
            if validSlug slug && slug /= "panel" then
                PublicProfile slug

            else
                NotFound

        Just route ->
            route

        Nothing ->
            NotFound


toPath : Route -> String
toPath route =
    case route of
        Landing ->
            "/"

        Login ->
            "/login"

        PublicDirectory ->
            "/nasze-pasieki"

        PublicProfile slug ->
            "/" ++ slug

        Apiaries ->
            "/panel"

        MatingApiaries ->
            "/panel/trutowiska"

        CommercialApiaries ->
            "/panel/towarowe"

        Todo ->
            "/panel/todo"

        QueenRearing ->
            "/panel/hodowla"

        QueenRearingBatch batchId ->
            "/panel/hodowla/serie/" ++ batchId

        QueenRearingResources ->
            "/panel/hodowla/zasoby"

        QueenResourceDetail kind id ->
            "/panel/hodowla/zasoby/" ++ kind ++ "/" ++ id

        HiveList apiaryId ->
            "/panel/pasieki/" ++ apiaryId ++ "/ule"

        HiveDetail apiaryId hiveId ->
            "/panel/pasieki/" ++ apiaryId ++ "/ule/" ++ hiveId

        UlikList apiaryId ->
            "/panel/pasieki/" ++ apiaryId ++ "/uliki"

        UlikDetail apiaryId ulikId ->
            "/panel/pasieki/" ++ apiaryId ++ "/uliki/" ++ ulikId

        Settings ->
            "/panel/ustawienia"

        Performance ->
            "/panel/statystyki"

        NotFound ->
            "/404"


routeForViewState : ViewState -> Route
routeForViewState viewState =
    case viewState of
        LoginView ->
            Login

        ApiariesView ->
            Apiaries

        MatingApiariesView ->
            MatingApiaries

        CommercialApiariesView ->
            CommercialApiaries

        TodoView ->
            Todo

        QueenRearingView ->
            QueenRearing

        QueenRearingBatchView batchId ->
            QueenRearingBatch batchId

        QueenRearingResourcesView ->
            QueenRearingResources

        QueenResourceDetailView info ->
            QueenResourceDetail info.kind info.id

        HiveListView info ->
            HiveList info.apiaryId

        HiveDetailView info ->
            HiveDetail info.apiaryId info.hiveId

        UlikListView info ->
            UlikList info.apiaryId

        UlikDetailView info ->
            UlikDetail info.apiaryId info.ulikId

        SettingsView ->
            Settings

        PerformanceView ->
            Performance

        PublicLandingView ->
            Landing

        PublicProfileView slug ->
            PublicProfile slug

        PublicDirectoryView ->
            PublicDirectory

        AccessDeniedView ->
            Login

        AccessConfigErrorView ->
            Login


viewStateForRoute : Route -> ViewState
viewStateForRoute route =
    case route of
        Landing ->
            PublicLandingView

        Login ->
            LoginView

        PublicDirectory ->
            PublicDirectoryView

        PublicProfile slug ->
            PublicProfileView slug

        Apiaries ->
            ApiariesView

        MatingApiaries ->
            MatingApiariesView

        CommercialApiaries ->
            CommercialApiariesView

        Todo ->
            TodoView

        QueenRearing ->
            QueenRearingView

        QueenRearingBatch batchId ->
            QueenRearingBatchView batchId

        QueenRearingResources ->
            QueenRearingResourcesView

        QueenResourceDetail kind id ->
            QueenResourceDetailView { kind = kind, id = id }

        HiveList apiaryId ->
            HiveListView { apiaryId = apiaryId, apiaryName = "" }

        HiveDetail apiaryId hiveId ->
            HiveDetailView { apiaryId = apiaryId, hiveId = hiveId, hiveName = "" }

        UlikList apiaryId ->
            UlikListView { apiaryId = apiaryId, apiaryName = "" }

        UlikDetail apiaryId ulikId ->
            UlikDetailView { apiaryId = apiaryId, ulikId = ulikId, ulikName = "" }

        Settings ->
            SettingsView

        Performance ->
            PerformanceView

        NotFound ->
            PublicLandingView


sameViewTarget : ViewState -> ViewState -> Bool
sameViewTarget first second =
    routeForViewState first == routeForViewState second
