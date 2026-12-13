module Update.System exposing (updateSystem)

import Types.Core exposing (Model, Msg(..), ViewState(..))
import Ports exposing (..)
import Analytics exposing (..)


updateSystem : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateSystem msg model =
    case msg of
        OpenPerformance apiaryId maybePeriod ->
            Just
                ( { model
                    | viewState = PerformanceView
                    , performanceApiaryId = Just apiaryId
                    , performancePeriod = Maybe.withDefault "last90" maybePeriod
                    }
                , Cmd.none
                )

        SetPerformanceTab tab ->
            Just
                ( { model | performanceTab = tab }, Cmd.none )

        SetPerformancePeriod period ->
            Just
                ( { model | performancePeriod = period }, Cmd.none )

        ExportPerformanceCsv ->
            Just
                ( model, jsDownloadCsv { fileName = "performance-" ++ model.performanceTab ++ "-" ++ model.performancePeriod ++ ".csv", content = "" } )

        NavigateCard viewState ->
            Just
                ( { model | viewState = viewState }, Cmd.none )

        ResetCardClickSuppression ->
            Just
                ( { model | suppressCardClick = False }, Cmd.none )

        CopyText text ->
            Just
                ( model, jsCopyText text )

        _ ->
            Nothing