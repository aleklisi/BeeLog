module Analytics exposing (viewSectionInfo, trackSectionViewCmd, trackFeatureUsedCmd, analyticsUserPropertiesCmd)

import Ports exposing (..)
import Json.Encode as Encode
import Types.Core exposing (..)
import Types.Language exposing (..)

viewSectionInfo : ViewState -> Maybe { section : String, screenName : String }
viewSectionInfo vs =
    case vs of
        QueenRearingView ->
            Just { section = "queen_rearing", screenName = "queen_rearing" }

        QueenRearingBatchView _ ->
            Just { section = "queen_rearing", screenName = "queen_rearing_batch_detail" }

        QueenRearingResourcesView ->
            Just { section = "queen_rearing", screenName = "queen_rearing_resources" }

        QueenResourceDetailView _ ->
            Just { section = "queen_rearing", screenName = "queen_rearing_resource_detail" }

        MatingApiariesView ->
            Just { section = "mating_hives", screenName = "mating_apiaries" }

        UlikListView _ ->
            Just { section = "mating_hives", screenName = "mating_hive_list" }

        UlikDetailView _ ->
            Just { section = "mating_hives", screenName = "mating_hive_detail" }

        CommercialApiariesView ->
            Just { section = "commercial_hives", screenName = "commercial_apiaries" }

        HiveListView _ ->
            Just { section = "commercial_hives", screenName = "commercial_hive_list" }

        HiveDetailView _ ->
            Just { section = "commercial_hives", screenName = "commercial_hive_detail" }

        SettingsView ->
            Just { section = "settings", screenName = "settings" }

        PerformanceView ->
            Nothing

        TodoView ->
            Just { section = "todo", screenName = "todo" }

        PublicProfileView _ ->
            Nothing

        PublicDirectoryView ->
            Nothing

        PublicLandingView ->
            Nothing


        ApiariesView ->
            Just { section = "commercial_hives", screenName = "apiaries" }

        LoginView ->
            Nothing

        AccessDeniedView ->
            Nothing

        AccessConfigErrorView ->
            Nothing


trackSectionViewCmd : String -> String -> Cmd Msg
trackSectionViewCmd section screenName =
    jsTrackAnalyticsEvent
        { eventName = "app_section_view"
        , params =
            Encode.object
                [ ( "section", Encode.string section )
                , ( "screen_name", Encode.string screenName )
                ]
        }


trackFeatureUsedCmd : String -> String -> Cmd Msg
trackFeatureUsedCmd section action =
    jsTrackAnalyticsEvent
        { eventName = "feature_used"
        , params =
            Encode.object
                [ ( "section", Encode.string section )
                , ( "action", Encode.string action )
                ]
        }


analyticsUserPropertiesCmd : Model -> Cmd Msg
analyticsUserPropertiesCmd m =
    let
        boolStr b =
            if b then
                "true"

            else
                "false"

        langStr =
            case m.shell.language of
                EN ->
                    "en"

                PL ->
                    "pl"
    in
    jsSetAnalyticsUserProperties
        { appLanguage = langStr
        , usesQueenRearing = boolStr m.config.enableQueenRearing
        , usesMatingHives = boolStr m.config.enableTrutowiska
        , usesCommercialHives = boolStr m.config.enablePasieczyskaTowarowe
        }
