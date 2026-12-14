module Update.System exposing (updateSystem)

import Analytics exposing (..)
import Dict
import Navigation exposing (navigateToView, recordHistory)
import Performance
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Language exposing (..)


updateSystem : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateSystem msg model =
    case msg of
        OpenPerformance tab selectedApiary ->
            Just
                ( { model
                    | viewState = PerformanceView
                    , performanceTab =
                        if tab == "series" then
                            "series"

                        else
                            "apiaries"
                    , performancePeriod = "last90"
                    , performanceApiaryId = selectedApiary
                    , performanceCacheKey = ""
                    , menuExpanded = False
                    , viewHistory =
                        if model.viewState == PerformanceView then
                            model.viewHistory

                        else
                            recordHistory model
                  }
                , Cmd.batch
                    [ jsSetActiveView [ "apiaries-details" ]
                    , jsLoadApiariesDetails ()
                    ]
                )

        SetPerformanceTab tab ->
            Just
                ( { model
                    | performanceTab =
                        if tab == "series" then
                            "series"

                        else
                            "apiaries"
                    , performanceCacheKey = ""
                  }
                , Cmd.none
                )

        SetPerformancePeriod period ->
            Just
                ( { model | performancePeriod = period, performanceCacheKey = "" }, Cmd.none )

        ExportPerformanceCsv ->
            Just
                (let
                    period =
                        Performance.periodFromString model.performancePeriod

                    english =
                        model.language == EN

                    csvData =
                        if model.performanceTab == "series" then
                            Performance.exportSeries english model.currentDate period model.queenRearingData

                        else
                            Performance.exportApiaries english model.currentDate period model.apiaries (Dict.toList model.notesByHive) model.performanceApiaryId
                 in
                 if String.isEmpty csvData || model.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-performance-" ++ model.performanceTab ++ "-" ++ model.currentDate ++ ".csv", content = csvData } )
                )

        NavigateCard state ->
            if model.suppressCardClick then
                Just ( { model | suppressCardClick = False }, Cmd.none )

            else
                let
                    ( newModel, baseCmd ) =
                        navigateToView state model

                    sectionCmd =
                        if newModel.viewState /= model.viewState then
                            case viewSectionInfo newModel.viewState of
                                Just info ->
                                    trackSectionViewCmd info.section info.screenName

                                Nothing ->
                                    Cmd.none

                        else
                            Cmd.none

                    propsChanged =
                        newModel.language
                            /= model.language
                            || newModel.enableQueenRearing
                            /= model.enableQueenRearing
                            || newModel.enableTrutowiska
                            /= model.enableTrutowiska
                            || newModel.enablePasieczyskaTowarowe
                            /= model.enablePasieczyskaTowarowe

                    propsCmd =
                        if propsChanged then
                            analyticsUserPropertiesCmd newModel

                        else
                            Cmd.none
                in
                Just ( newModel, Cmd.batch [ baseCmd, sectionCmd, propsCmd ] )

        ResetCardClickSuppression ->
            Just
                ( { model | suppressCardClick = False }, Cmd.none )

        CopyText text ->
            Just
                ( model, jsCopyText text )

        _ ->
            Nothing
