module Views.QueenRearing exposing (queenRearingView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Ui.Components as Ui
import Views.QueenAvailability as QueenAvailability
import Views.QueenRearing.Analytics as AnalyticsView
import Views.QueenRearing.BatchDetail as BatchDetail
import Views.QueenRearing.BatchList as BatchList
import Views.QueenRearing.Calendar as Calendar
import Views.QueenRearing.Export as Export
import Views.QueenRearing.Shared as Shared
import QueenRearing.Batches as Batches
import QueenRearing.Schedule as Schedule
import String


queenRearingView : CommonTranslations -> User -> Model -> Html Msg
queenRearingView t _ model =
    let
        english =
            t.isEnglish

        tr en pl =
            if english then
                en

            else
                pl

        detailId =
            case model.shell.viewState of
                QueenRearingBatchView identifier ->
                    Just identifier

                _ ->
                    Nothing

        inputBorder =
            Shared.inputBorder model

        fieldStyles =
            Shared.fieldStyles model

        input =
            Shared.input model

        inputBg =
            Shared.inputBg model

        inputColor =
            Shared.inputColor model
    in
    div [ attribute "data-testid" "queen-rearing-view" ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center" ]
            [ h2 [ class "text-2xl font-bold" ]
                [ text
                    (if english then
                        "Queen Rearing"

                     else
                        "Hodowla matek"
                    )
                ]
            , Ui.actionButton Ui.Secondary [ onClick (NavigateTo QueenRearingResourcesView) ] [ text (tr "Resources" "Zasoby") ]
            ]
        , case detailId of
            Just identifier ->
                div []
                    [ Ui.backButton [] (NavigateBack QueenRearingView) (tr "← Batches" "← Lista serii")
                    , case List.filter (\batch -> batch.id == identifier) model.data.queenRearingData.rearingBatches |> List.head of
                        Just batch ->
                            BatchDetail.batchView t model batch

                        Nothing ->
                            p [] [ text (tr "Batch not found." "Nie znaleziono serii.") ]
                    ]

            Nothing ->
                div []
                    [ div [ attribute "data-testid" "qr-view-switcher", class "flex flex-wrap gap-2 mb-4" ]
                        [ Ui.tab (model.queenRearing.queenRearingSubView == QRSubViewList)
                            [ onClick (SetQueenRearingSubView QRSubViewList)
                            , attribute "data-testid" "qr-view-list"
                            ]
                            [ text (tr "Batch list" "Lista serii") ]
                        , Ui.tab (model.queenRearing.queenRearingSubView == QRSubViewCalendar)
                            [ onClick (SetQueenRearingSubView QRSubViewCalendar)
                            , attribute "data-testid" "qr-view-calendar"
                            ]
                            [ text (tr "Work calendar" "Kalendarz prac") ]
                        , Ui.tab (model.queenRearing.queenRearingSubView == QRSubViewAnalytics)
                            [ onClick (SetQueenRearingSubView QRSubViewAnalytics)
                            , attribute "data-testid" "qr-view-analytics"
                            ]
                            [ text (tr "Analytics" "Zestawienia") ]
                        , Ui.tab (model.queenRearing.queenRearingSubView == QRSubViewAvailability)
                            [ onClick (SetQueenRearingSubView QRSubViewAvailability)
                            , attribute "data-testid" "qr-view-availability"
                            ]
                            [ text (tr "Queen availability" "Dostępność matek") ]
                        , Ui.tab (model.queenRearing.queenRearingSubView == QRSubViewExport)
                            [ onClick (SetQueenRearingSubView QRSubViewExport)
                            , attribute "data-testid" "qr-view-export"
                            ]
                            [ text (tr "Export" "Eksport") ]
                        ]
                    , case model.queenRearing.queenRearingSubView of
                        QRSubViewCalendar ->
                            Calendar.calendarView t model

                        QRSubViewAnalytics ->
                            AnalyticsView.analyticsView t model

                        QRSubViewAvailability ->
                            QueenAvailability.queenAvailabilityView t model

                        QRSubViewExport ->
                            Export.exportView t model

                        QRSubViewList ->
                            BatchList.listView t model
                    ]
        , case model.queenRearing.combinePopup of
            Just popup ->
                case List.filter (\b -> b.id == popup.sourceBatchId) model.data.queenRearingData.rearingBatches |> List.head of
                    Just sourceBatch ->
                        let
                            targets =
                                Batches.eligibleCombineTargets sourceBatch model.data.queenRearingData.rearingBatches

                            batchStatusLabel status =
                                case status of
                                    Schedule.Planned ->
                                        tr "Planned" "Zaplanowana"

                                    Schedule.InStarter ->
                                        tr "In starter" "W starterze"

                                    Schedule.InFinisher ->
                                        tr "In finisher" "W finisherze"

                                    Schedule.InIncubator ->
                                        tr "In incubator" "W inkubatorze"

                                    Schedule.Completed ->
                                        tr "Completed" "Zakończona"

                            selectedTarget =
                                popup.selectedTargetId
                                    |> Maybe.andThen (\tid -> List.filter (\tBatch -> tBatch.id == tid) targets |> List.head)

                            parsedAcceptedCount =
                                String.toInt (String.trim popup.acceptedCountInput)

                            acceptedCountIsValid =
                                case parsedAcceptedCount of
                                    Just value ->
                                        Schedule.validAcceptedCount sourceBatch.graftCount value

                                    Nothing ->
                                        False

                            previewAcceptedCount =
                                case ( selectedTarget, parsedAcceptedCount ) of
                                    ( Just target, Just value ) ->
                                        Batches.calculateCombinedAcceptedCount target value

                                    ( Just target, Nothing ) ->
                                        Maybe.withDefault 0 target.acceptedCount

                                    _ ->
                                        0
                        in
                        Ui.modalView [ attribute "data-testid" "qr-combine-modal" ]
                            [ h3 [ style "margin-top" "0" ] [ text (tr "Combine queen cells" "Skomasuj mateczniki") ]
                            , p []
                                [ text
                                    (tr "Source series: " "Seria źródłowa: "
                                        ++ sourceBatch.number
                                        ++ " ("
                                        ++ String.fromInt sourceBatch.graftCount
                                        ++ tr " grafted larvae)" " przełożonych larw)"
                                    )
                                ]
                            , label [ style "display" "block", style "margin-bottom" "6px" ]
                                [ text (tr "Accepted cells in the source series" "Liczba przyjętych mateczników w serii źródłowej") ]
                            , Html.input
                                ([ type_ "number"
                                 , value popup.acceptedCountInput
                                 , onInput SetCombineAcceptedCount
                                 , attribute "data-testid" "qr-combine-accepted-count"
                                 ]
                                    ++ fieldStyles
                                )
                                []
                            , p [ style "font-weight" "600" ] [ text (tr "Select target series:" "Wybierz serię docelową:") ]
                            , div [ style "display" "flex", style "flex-direction" "column", style "gap" "8px", style "margin-bottom" "12px" ]
                                (List.map
                                    (\target ->
                                        let
                                            isSelected =
                                                popup.selectedTargetId == Just target.id
                                        in
                                        button
                                            [ type_ "button"
                                            , onClick (SelectCombineTarget target.id)
                                            , attribute "data-testid" ("qr-combine-target-" ++ target.id)
                                            , style "text-align" "left"
                                            , style "padding" "10px"
                                            , style "border-radius" "6px"
                                            , style "cursor" "pointer"
                                            , style "border"
                                                (if isSelected then
                                                    "2px solid #047857"

                                                 else
                                                    inputBorder
                                                )
                                            , style "background"
                                                (if isSelected then
                                                    if model.shell.darkMode then
                                                        "#064e3b"

                                                    else
                                                        "#ecfdf5"

                                                 else
                                                    inputBg
                                                )
                                            , style "color" inputColor
                                            ]
                                            [ text
                                                (target.number
                                                    ++ " · "
                                                    ++ batchStatusLabel target.status
                                                    ++ tr " · Grafted: " " · Przełożone: "
                                                    ++ String.fromInt target.graftCount
                                                    ++ (case target.acceptedCount of
                                                            Just accepted ->
                                                                tr " · Accepted: " " · Przyjęte: " ++ String.fromInt accepted

                                                            Nothing ->
                                                                ""
                                                       )
                                                )
                                            ]
                                    )
                                    targets
                                )
                            , case selectedTarget of
                                Just targetBatch ->
                                    div [ attribute "data-testid" "qr-combine-preview", style "padding" "10px", style "border-radius" "6px", style "border" inputBorder, style "margin-bottom" "12px" ]
                                        ([ p [ style "margin" "0 0 6px 0", style "font-weight" "600" ]
                                            [ text
                                                (tr "Target series: " "Seria docelowa: "
                                                    ++ targetBatch.number
                                                    ++ " → "
                                                    ++ tr "New accepted cells: " "Nowa liczba przyjętych mateczników: "
                                                    ++ String.fromInt previewAcceptedCount
                                                )
                                            ]
                                         , p [ style "margin" "0", style "font-size" "13px" ]
                                            [ text (tr "Target record: " "Zapis w serii docelowej: Skomasowano z serią ")
                                            , span [ style "font-weight" "600" ] [ text sourceBatch.number ]
                                            ]
                                         , p [ style "margin" "0", style "font-size" "13px" ]
                                            [ text (tr "Source record: " "Zapis w serii źródłowej: Skomasowano do serii ")
                                            , span [ style "font-weight" "600" ] [ text targetBatch.number ]
                                            ]
                                         ]
                                            ++ (if targetBatch.breedingFrameId == Nothing then
                                                    [ p [ style "margin" "6px 0 0 0", style "color" "#dc2626" ]
                                                        [ text (tr "Target series must have a breeding frame assigned." "Seria docelowa musi mieć przypisaną ramkę hodowlaną.") ]
                                                    ]

                                                else
                                                    []
                                               )
                                            ++ (if acceptedCountIsValid then
                                                    []

                                                else
                                                    [ p [ style "margin" "6px 0 0 0", style "color" "#dc2626" ]
                                                        [ text (tr "Enter an accepted cell count between 0 and the graft count." "Podaj liczbę przyjętych mateczników od 0 do liczby przełożonych larw.") ]
                                                    ]
                                               )
                                        )

                                Nothing ->
                                    text ""
                            , div [ style "display" "flex", style "justify-content" "flex-end", style "gap" "8px" ]
                                [ Ui.actionButton Ui.Secondary
                                    [ onClick HideCombinePopup
                                    , attribute "data-testid" "qr-combine-cancel"
                                    ]
                                    [ text (tr "Cancel" "Anuluj") ]
                                , case selectedTarget of
                                    Just targetBatch ->
                                        if acceptedCountIsValid && targetBatch.breedingFrameId /= Nothing then
                                            Ui.actionButton Ui.Primary
                                                [ onClick (CombineBatches sourceBatch.id targetBatch.id)
                                                , attribute "data-testid" "qr-combine-confirm"
                                                ]
                                                [ text (tr "Confirm combine" "Potwierdź komasowanie") ]

                                        else
                                            text ""

                                    Nothing ->
                                        text ""
                                ]
                            ]

                    Nothing ->
                        text ""

            Nothing ->
                text ""
        ]
