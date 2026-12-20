module Views.QueenRearing.BatchDetail exposing (batchView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Json.Decode as Decode
import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import String
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Views.QueenRearingResources exposing (markingColorLabel)
import Types.QueenRearing as QueenRearing
import Ui.Components as Ui
import Views.QueenRearing.BatchTimeline exposing (batchTimeline, remainingText)
import Views.QueenRearing.ResourceAssignment as ResourceAssignment
import Views.QueenRearing.Shared as Shared
import Views.QueenRearing.TrelloSection as TrelloSection


batchView : CommonTranslations -> Model -> QueenRearing.RepeatingBatch -> Html Msg
batchView t model batch =
    let
        english =
            t.isEnglish

        tr =
            Shared.tr t

        formValue =
            Shared.formValue model

        inputBorder =
            Shared.inputBorder model

        fieldStyles =
            Shared.fieldStyles model

        input =
            Shared.input model

        selectField =
            Shared.selectField model

        selectFieldWithDefault =
            Shared.selectFieldWithDefault model

        actionButton =
            Ui.actionButton

        section =
            Shared.section model

        activeQueens =
            Shared.activeQueens model

        detailId =
            Shared.detailId model
        breedingFrameLabel = Shared.breedingFrameLabel t
    in
    let
        graftDate =
            String.left 10 batch.graftedAt

        starterDate =
            Maybe.withDefault (Dates.addCalendarDays batch.starterDurationDays graftDate) batch.starterTransferAt

        finisherDate =
            Maybe.withDefault (Dates.addCalendarDays batch.isolationDay graftDate) batch.isolationAt

        emergenceDate =
            Maybe.withDefault (Dates.addCalendarDays batch.emergenceDay graftDate) batch.emergenceAt

        timeline =
            batchTimeline english model.shell.currentDate batch graftDate starterDate finisherDate emergenceDate

        statusText =
            case batch.status of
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

        maybeAlert =
            Batches.batchActionAlert model.shell.currentDate batch

        eligibleTargets =
            if batch.status == Schedule.InStarter then
                Batches.eligibleCombineTargets batch model.data.queenRearingData.rearingBatches

            else
                []

        combineButton =
            if List.isEmpty eligibleTargets then
                text ""

            else
                Ui.actionButton Ui.Secondary
                    [ onClick (ShowCombinePopup batch.id)
                    , attribute "data-testid" ("qr-combine-btn-" ++ batch.id)
                    ]
                    [ text (tr "Combine" "Skomasuj") ]

        combineRefLink testIdPrefix ref =
            button
                [ type_ "button"
                , onClick (NavigateTo (QueenRearingBatchView ref.batchId))
                , attribute "data-testid" (testIdPrefix ++ batch.id ++ "-" ++ ref.batchId)
                , style "background" "transparent"
                , style "border" "none"
                , style "cursor" "pointer"
                , style "padding" "0"
                , style "font-size" "inherit"
                , style "font-family" "inherit"
                , style "color" "#2563eb"
                , style "text-decoration" "underline"
                ]
                [ text ref.batchNumber ]

        combineLinksSection =
            if List.isEmpty batch.combinedFrom && batch.combinedInto == Nothing then
                text ""

            else
                div [ style "margin" "0 0 8px 0", attribute "data-testid" ("qr-combine-links-" ++ batch.id) ]
                    (List.map
                        (\ref ->
                            div []
                                [ text (tr "Combined with series " "Skomasowano z serią ")
                                , combineRefLink "qr-combined-from-" ref
                                ]
                        )
                        batch.combinedFrom
                        ++ (case batch.combinedInto of
                                Just ref ->
                                    [ div []
                                        [ text (tr "Combined into series " "Skomasowano do serii ")
                                        , combineRefLink "qr-combined-into-" ref
                                        ]
                                    ]

                                Nothing ->
                                    []
                           )
                    )

        batchHeaderTitle =
            case maybeAlert of
                Just alert ->
                    let
                        alertText =
                            Batches.formatActionAlert english alert
                    in
                    h4 [ style "display" "flex", style "align-items" "center", style "gap" "4px", style "margin" "0" ]
                        [ span [] [ text batch.number ]
                        , button
                            [ type_ "button"
                            , title alertText
                            , attribute "aria-label" alertText
                            , attribute "data-testid" ("qr-action-alert-" ++ batch.id)
                            , stopPropagationOn "click" (Decode.succeed ( NoOp, True ))
                            , style "color" "#e74c3c"
                            , style "background" "transparent"
                            , style "border" "none"
                            , style "font-size" "18px"
                            , style "font-weight" "bold"
                            , style "cursor" "help"
                            , style "padding" "0 4px"
                            ]
                            [ text "!" ]
                        , span [] [ text (" · " ++ statusText) ]
                        ]

                Nothing ->
                    h4 [ style "margin" "0" ] [ text (batch.number ++ " · " ++ statusText) ]

        batchHeader =
            div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "gap" "8px", style "margin-bottom" "8px" ]
                [ batchHeaderTitle ]

        scheduleDetails =
            [ batch.starterTransferAt |> Maybe.map (\date -> tr "Starter transfer: " "Przeniesienie do startera: " ++ date)
            , batch.isolationAt |> Maybe.map (\date -> tr "Isolation: " "Izolacja: " ++ date)
            , batch.emergenceAt |> Maybe.map (\date -> tr "Expected emergence: " "Przewidywane wygryzienie: " ++ date)
            ]
                |> List.filterMap identity
                |> String.join " · "

        nextActionField =
            case batch.status of
                Schedule.InStarter ->
                    batch.starterTransferAt

                Schedule.InFinisher ->
                    batch.isolationAt

                Schedule.InIncubator ->
                    batch.emergenceAt

                _ ->
                    Nothing

        urgency =
            Batches.classifyUrgency model.shell.currentEpoch batch.deadlineEpoch

        urgencyColor =
            case urgency of
                Batches.Overdue ->
                    "#e74c3c"

                Batches.DueWithin24Hours ->
                    "#f1c40f"

                Batches.Later ->
                    "#27ae60"

                Batches.NoDeadline ->
                    "#7f8c8d"

        deadlineText =
            case ( urgency, batch.deadlineEpoch ) of
                ( Batches.Overdue, Just due ) ->
                    tr "Overdue by " "Opóźnienie: " ++ remainingText (model.shell.currentEpoch - due)

                ( Batches.DueWithin24Hours, Just due ) ->
                    tr "Due in " "Termin za " ++ remainingText (due - model.shell.currentEpoch)

                ( Batches.Later, Just due ) ->
                    tr "Due in " "Termin za " ++ remainingText (due - model.shell.currentEpoch)

                _ ->
                    tr "No upcoming action" "Brak nadchodzących działań"

        candidateStarterPeriod =
            let
                rawGraft =
                    formValue "graftedAt"

                effectiveGraftDate =
                    if Dates.isValidDateStr rawGraft then
                        rawGraft

                    else if Dates.isValidDateStr batch.graftedAt then
                        String.left 10 (String.trim batch.graftedAt)

                    else
                        model.shell.currentDate
            in
            { startDate = effectiveGraftDate
            , endDate = Schedule.resolveMilestoneDate Nothing model.config.starterDurationDays effectiveGraftDate
            }

        candidateFinisherPeriod =
            let
                batchGraftDate =
                    String.left 10 (String.trim batch.graftedAt)
            in
            { startDate = Schedule.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays batchGraftDate
            , endDate = Schedule.resolveMilestoneDate batch.isolationAt batch.isolationDay batchGraftDate
            }


        transitionControls =
            case batch.status of
                Schedule.Planned ->
                    [ label []
                        [ text (tr "Active breeder queen" "Aktywna matka reprodukcyjna")
                        , selectField "breederQueenId"
                            ("qr-breeder-" ++ batch.id)
                            (option [ value "" ] [ text (tr "Choose a breeder queen" "Wybierz matkę reprodukcyjną") ] :: List.map (\queen -> option [ value queen.id ] [ text (String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line) ]) activeQueens)
                        ]
                    , label []
                        [ text (tr "Breeding frame" "Ramka hodowlana")
                        , selectFieldWithDefault "breedingFrameId"
                            (Maybe.withDefault "" batch.breedingFrameId)
                            ("qr-breeding-frame-" ++ batch.id)
                            (option [ value "" ] [ text (tr "Choose a breeding frame" "Wybierz ramkę hodowlaną") ] :: List.map (\frame -> option [ value frame.id ] [ text (breedingFrameLabel frame) ]) model.data.queenRearingData.breedingFrames)
                        ]
                    , input "graftCount" (tr "Grafts" "Liczba przełożonych larw") "number"
                    , label []
                        [ text (tr "Starter colony" "Starter")
                        , selectFieldWithDefault "starterId"
                            (Maybe.withDefault "" batch.starterColonyId)
                            ("qr-starter-" ++ batch.id)
                            (option [ value "" ] [ text (tr "Choose a free starter" "Wybierz wolny starter") ] :: List.map (\colony -> option [ value colony.id ] [ text (String.fromInt colony.hiveNumber) ]) model.data.queenRearingData.starterColonies)
                        ]
                    , div [ class "mb-3 rounded border border-slate-200 p-2 text-xs", attribute "data-testid" ("qr-starter-availability-" ++ batch.id) ]
                        [ strong [ class "block mb-1 text-slate-700" ] [ text (tr "Starter availability (" "Dostępność starterów (" ++ candidateStarterPeriod.startDate ++ " – " ++ candidateStarterPeriod.endDate ++ "):") ]
                        , div [ class "space-y-1" ]
                            (List.map
                                (\colony ->
                                    let
                                        isAvailable =
                                            Occupancy.isColonyAvailableForPeriod colony.id True (Just batch.id) candidateStarterPeriod model.data.queenRearingData.rearingBatches
                                                && (colony.activeBatchId == Nothing || colony.activeBatchId == Just batch.id)

                                        periods =
                                            Occupancy.colonyOccupancyPeriods colony.id True model.data.queenRearingData.rearingBatches

                                        colonyName =
                                            (if colony.name == "" then
                                                tr "Hive " "Ul "

                                             else
                                                colony.name ++ " · "
                                            )
                                                ++ String.fromInt colony.hiveNumber
                                    in
                                    div [ class "flex flex-wrap items-center justify-between gap-1 border-t border-slate-100 py-1" ]
                                        [ span [ class "font-medium" ] [ text colonyName ]
                                        , if isAvailable then
                                            span [ class "text-emerald-600 font-semibold" ] [ text (tr "Available" "Wolny") ]

                                          else
                                            span [ class "text-rose-600 font-semibold" ]
                                                [ text
                                                    (tr "Occupied" "Zajęty"
                                                        ++ (if List.isEmpty periods then
                                                                ""

                                                            else
                                                                " (" ++ String.join ", " (List.map (\p -> p.startDate ++ " – " ++ p.endDate ++ " [" ++ p.batchNumber ++ "]") periods) ++ ")"
                                                           )
                                                    )
                                                ]
                                        ]
                                )
                                model.data.queenRearingData.starterColonies
                            )
                        ]
                    , input "graftedAt" (tr "Graft date" "Data przekładania") "date"
                    , Ui.actionButton Ui.Primary [ onClick (StartRearingBatch batch.id) ] [ text (tr "Start batch" "Rozpocznij serię") ]
                    ]

                Schedule.InStarter ->
                    [ input "count" (tr "Accepted cells (0 to graft count)" "Przyjęte mateczniki (0 do liczby larw)") "number"
                    , label []
                        [ text (tr "Free finisher" "Wolny finisher")
                        , selectFieldWithDefault "finisherId"
                            (Maybe.withDefault "" batch.finisherColonyId)
                            "qr-finisher-select"
                            (option [ value "" ] [ text (tr "Choose a free finisher" "Wybierz wolny finisher") ] :: List.map (\colony -> option [ value colony.id ] [ text (String.fromInt colony.hiveNumber) ]) model.data.queenRearingData.finisherColonies)
                        ]
                    , div [ class "mb-3 rounded border border-slate-200 p-2 text-xs", attribute "data-testid" ("qr-finisher-availability-" ++ batch.id) ]
                        [ strong [ class "block mb-1 text-slate-700" ] [ text (tr "Finisher availability (" "Dostępność finisherów (" ++ candidateFinisherPeriod.startDate ++ " – " ++ candidateFinisherPeriod.endDate ++ "):") ]
                        , div [ class "space-y-1" ]
                            (List.map
                                (\colony ->
                                    let
                                        isAvailable =
                                            Occupancy.isColonyAvailableForPeriod colony.id False (Just batch.id) candidateFinisherPeriod model.data.queenRearingData.rearingBatches
                                                && (colony.activeBatchId == Nothing || colony.activeBatchId == Just batch.id)

                                        periods =
                                            Occupancy.colonyOccupancyPeriods colony.id False model.data.queenRearingData.rearingBatches

                                        colonyName =
                                            (if colony.name == "" then
                                                tr "Hive " "Ul "

                                             else
                                                colony.name ++ " · "
                                            )
                                                ++ String.fromInt colony.hiveNumber
                                    in
                                    div [ class "flex flex-wrap items-center justify-between gap-1 border-t border-slate-100 py-1" ]
                                        [ span [ class "font-medium" ] [ text colonyName ]
                                        , if isAvailable then
                                            span [ class "text-emerald-600 font-semibold" ] [ text (tr "Available" "Wolny") ]

                                          else
                                            span [ class "text-rose-600 font-semibold" ]
                                                [ text
                                                    (tr "Occupied" "Zajęty"
                                                        ++ (if List.isEmpty periods then
                                                                ""

                                                            else
                                                                " (" ++ String.join ", " (List.map (\p -> p.startDate ++ " – " ++ p.endDate ++ " [" ++ p.batchNumber ++ "]") periods) ++ ")"
                                                           )
                                                    )
                                                ]
                                        ]
                                )
                                model.data.queenRearingData.finisherColonies
                            )
                        ]
                    , Ui.actionButton Ui.Primary [ onClick (TransitionRearingBatch batch.id "toFinisher") ] [ text (tr "Move to finisher" "Przenieś do finishera") ]
                    , combineButton
                    , Ui.actionButton Ui.Destructive [ onClick (TransitionRearingBatch batch.id "zeroComplete") ] [ text (tr "Complete with zero accepted cells" "Zakończ bez przyjętych mateczników") ]
                    ]

                Schedule.InFinisher ->
                    [ input "incubatorBar" (tr "Incubator bar number" "Numer listwy inkubatorowej") "text"
                    , Ui.actionButton Ui.Primary [ onClick (TransitionRearingBatch batch.id "toIncubator") ] [ text (tr "Move to incubator" "Przenieś do inkubatora") ]
                    , input "count" (tr "Emerged queens (0 to accepted count)" "Wygryzione matki (0 do przyjętych)") "number"
                    , Ui.actionButton Ui.Primary [ onClick (TransitionRearingBatch batch.id "completeDirect") ] [ text (tr "Complete directly" "Zakończ bezpośrednio") ]
                    ]

                Schedule.InIncubator ->
                    [ input "count" (tr "Emerged queens (0 to accepted count)" "Wygryzione matki (0 do przyjętych)") "number"
                    , Ui.actionButton Ui.Primary [ onClick (TransitionRearingBatch batch.id "completeIncubator") ] [ text (tr "Complete batch" "Zakończ serię") ]
                    ]

                Schedule.Completed ->
                    []
    in
    div
        ([ attribute "data-testid" ("qr-batch-" ++ batch.id), style "padding" "12px", style "margin" "8px 0", style "border" "1px solid #ddd", style "border-radius" "6px" ]
            ++ (if detailId == Just batch.id then
                    []

                else
                    [ onClick (NavigateTo (QueenRearingBatchView batch.id)), style "cursor" "pointer" ]
               )
        )
        (if detailId == Just batch.id then
            [ batchHeader
            , p [] [ text (tr "Breeder queen: " "Matka reprodukcyjna: " ++ (model.data.queenRearingData.breederQueens |> List.filter (\queen -> queen.id == batch.breederQueenId) |> List.head |> Maybe.map (\queen -> String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line ++ " · " ++ markingColorLabel queen.markingColor ++ " " ++ queen.markingCode) |> Maybe.withDefault batch.breederQueenId)) ]
            , p [ attribute "data-testid" ("qr-batch-frame-" ++ batch.id) ] [ text (tr "Breeding frame: " "Ramka hodowlana: " ++ (batch.breedingFrameId |> Maybe.andThen (\identifier -> model.data.queenRearingData.breedingFrames |> List.filter (\frame -> frame.id == identifier) |> List.head) |> Maybe.map breedingFrameLabel |> Maybe.withDefault "—")) ]
            , p [] [ text (tr "Grafts: " "Przełożone larwy: " ++ String.fromInt batch.graftCount ++ tr " · Accepted: " " · Przyjęte: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.acceptedCount) ++ tr " · Emerged: " " · Wygryzione: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.emergedCount)) ]
            , p [] [ text (tr "Starter colony: " "Starter: " ++ (batch.starterColonyId |> Maybe.andThen (\identifier -> model.data.queenRearingData.starterColonies |> List.filter (\colony -> colony.id == identifier) |> List.head) |> Maybe.map (.hiveNumber >> String.fromInt) |> Maybe.withDefault "—") ++ tr " · Finisher colony: " " · Finisher: " ++ (batch.finisherColonyId |> Maybe.andThen (\identifier -> model.data.queenRearingData.finisherColonies |> List.filter (\colony -> colony.id == identifier) |> List.head) |> Maybe.map (.hiveNumber >> String.fromInt) |> Maybe.withDefault "—")) ]
            , p [] [ text (tr "Incubator bar: " "Listwa inkubatorowa: " ++ Maybe.withDefault "—" batch.incubatorBar) ]
            , p [] [ text (tr "Starter duration: " "Czas w starterze: " ++ String.fromInt batch.starterDurationDays ++ tr " days · Isolation day: " " dni · Dzień izolacji: " ++ String.fromInt batch.isolationDay ++ tr " · Emergence day: " " · Dzień wygryzienia: " ++ String.fromInt batch.emergenceDay) ]
            , p [] [ text scheduleDetails ]
            , timeline
            , case nextActionField of
                Just date ->
                    p [ attribute "data-testid" ("qr-next-action-" ++ batch.id), style "padding" "6px", style "border-radius" "4px", style "background" urgencyColor ]
                        [ text (tr "Next action: " "Następne działanie: " ++ date ++ " — " ++ deadlineText) ]

                Nothing ->
                    text ""
            ]
                ++ [ ResourceAssignment.resourceAssignmentSectionView t model batch ]
                ++ transitionControls
                ++ [ let
                        notesKey =
                            "notes." ++ batch.id

                        notesValue =
                            Dict.get notesKey model.queenRearing.queenRearingForm
                                |> Maybe.withDefault batch.notes
                     in
                     div [ attribute "data-testid" ("qr-batch-notes-" ++ batch.id), style "margin" "12px 0", style "padding" "10px", style "border" inputBorder, style "border-radius" "6px" ]
                        [ combineLinksSection
                        , label [ style "display" "block", style "font-weight" "600", style "margin-bottom" "6px" ]
                            [ text (tr "Notes" "Notatka") ]
                        , if batch.notes /= "" then
                            pre
                                [ attribute "data-testid" ("qr-batch-notes-display-" ++ batch.id)
                                , style "white-space" "pre-wrap"
                                , style "margin" "0 0 8px 0"
                                , style "font-family" "inherit"
                                ]
                                [ text batch.notes ]

                          else
                            text ""
                        , textarea
                            ([ value notesValue
                             , onInput (QueenRearingInput notesKey)
                             , rows 3
                             , placeholder (tr "Add notes for this series..." "Dodaj notatkę do serii...")
                             , attribute "data-testid" ("qr-input-notes-" ++ batch.id)
                             ]
                                ++ fieldStyles
                            )
                            []
                        , Ui.actionButton Ui.Secondary
                            [ onClick (SaveBatchNotes batch.id)
                            , attribute "data-testid" ("qr-save-notes-" ++ batch.id)
                            ]
                            [ text (tr "Save notes" "Zapisz notatkę") ]
                        ]
                   , TrelloSection.trelloSectionView t model batch
                   , Ui.compactButton Ui.Destructive [ stopPropagationOn "click" (Decode.succeed ( DeleteRearingBatch batch.id, True )), title (tr "Delete batch" "Usuń serię"), attribute "aria-label" (tr "Delete batch" "Usuń serię") ] [ text "🗑️" ]
                   ]

         else
            [ batchHeader
            , p [] [ text (tr "Grafted: " "Data przełożenia larw: " ++ graftDate ++ " · " ++ tr "Expected emergence: " "Planowane wygryzienie: " ++ emergenceDate) ]
            ]
        )
