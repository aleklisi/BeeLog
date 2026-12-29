module Update.System exposing (updateSystem)

import ModelUpdate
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
                ( (ModelUpdate.updateShell (\sliceShellUpdate234 -> { sliceShellUpdate234 | viewState = PerformanceView, menuExpanded = False, viewHistory = if model.shell.viewState == PerformanceView then
                            model.shell.viewHistory

                        else
                            recordHistory model }) ((ModelUpdate.updatePerformance (\slicePerformanceUpdate13 -> { slicePerformanceUpdate13 | performanceTab = if tab == "series" then
                            "series"

                        else
                            "apiaries", performancePeriod = "last90", performanceApiaryId = selectedApiary, performanceCacheKey = "" }) (model))))
                , Cmd.batch
                    [ jsSetActiveView [ "apiaries-details" ]
                    , jsLoadApiariesDetails ()
                    ]
                )

        SetPerformanceTab tab ->
            Just
                ( (ModelUpdate.updatePerformance (\slicePerformanceUpdate12 -> { slicePerformanceUpdate12 | performanceTab = if tab == "series" then
                            "series"

                        else
                            "apiaries", performanceCacheKey = "" }) (model))
                , Cmd.none
                )

        SetPerformancePeriod period ->
            Just
                ( (ModelUpdate.updatePerformance (\slicePerformanceUpdate10 -> { slicePerformanceUpdate10 | performancePeriod = period, performanceCacheKey = "" }) (model)), Cmd.none )

        SetTodoGroupByApiary enabled ->
            Just (ModelUpdate.updateTodo (\todo -> { todo | todoGroupByApiary = enabled }) model, Cmd.none)

        ExportPerformanceCsv ->
            Just
                (let
                    period =
                        Performance.periodFromString model.performance.performancePeriod

                    english =
                        model.shell.language == EN

                    csvData =
                        if model.performance.performanceTab == "series" then
                            Performance.exportSeries english model.shell.currentDate period model.data.queenRearingData

                        else
                            Performance.exportApiaries english model.shell.currentDate period model.data.apiaries (Dict.toList model.data.notesByHive) model.performance.performanceApiaryId
                 in
                 if String.isEmpty csvData || model.shell.currentDate == "" then
                    ( model, Cmd.none )

                 else
                    ( model, jsDownloadCsv { fileName = "beelog-performance-" ++ model.performance.performanceTab ++ "-" ++ model.shell.currentDate ++ ".csv", content = csvData } )
                )

        NavigateCard state ->
            if model.shell.suppressCardClick then
                Just ( (ModelUpdate.updateShell (\sliceShellUpdate233 -> { sliceShellUpdate233 | suppressCardClick = False }) (model)), Cmd.none )

            else
                let
                    ( newModel, baseCmd ) =
                        navigateToView state model

                    sectionCmd =
                        if newModel.shell.viewState /= model.shell.viewState then
                            case viewSectionInfo newModel.shell.viewState of
                                Just info ->
                                    trackSectionViewCmd info.section info.screenName

                                Nothing ->
                                    Cmd.none

                        else
                            Cmd.none

                    propsChanged =
                        newModel.shell.language
                            /= model.shell.language
                            || newModel.config.enableQueenRearing
                            /= model.config.enableQueenRearing
                            || newModel.config.enableTrutowiska
                            /= model.config.enableTrutowiska
                            || newModel.config.enablePasieczyskaTowarowe
                            /= model.config.enablePasieczyskaTowarowe

                    propsCmd =
                        if propsChanged then
                            analyticsUserPropertiesCmd newModel

                        else
                            Cmd.none
                in
                Just ( newModel, Cmd.batch [ baseCmd, sectionCmd, propsCmd ] )

        ResetCardClickSuppression ->
            Just
                ( (ModelUpdate.updateShell (\sliceShellUpdate231 -> { sliceShellUpdate231 | suppressCardClick = False }) (model)), Cmd.none )

        CopyText text ->
            Just
                ( model, jsCopyText text )

        OnlineStatusChanged isOffline ->
            Just
                ( ModelUpdate.updateShell (\s -> { s | isOffline = isOffline }) model
                , Cmd.none
                )

        PendingWritesChanged hasPending ->
            Just
                ( ModelUpdate.updateShell (\s -> { s | hasPendingWrites = hasPending }) model
                , Cmd.none
                )

        SwUpdateAvailable ->
            Just
                ( ModelUpdate.updateShell (\s -> { s | swUpdateAvailable = True }) model
                , Cmd.none
                )

        ApplySwUpdate ->
            Just
                ( model
                , jsApplySwUpdate ()
                )

        DismissSwUpdate ->
            Just
                ( ModelUpdate.updateShell (\s -> { s | swUpdateAvailable = False }) model
                , Cmd.none
                )

        _ ->
            Nothing
