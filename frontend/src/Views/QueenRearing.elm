module Views.QueenRearing exposing (queenRearingView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import QueenRearing.Domain as Domain
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Views.QueenAvailability as QueenAvailability
import I18n exposing (Translations)
import Ui.Components as Ui


queenRearingView : Translations -> User -> Model -> Html Msg
queenRearingView t _ model =
    let
        english = t.isEnglish
        tr en pl =
            if english then
                en

            else
                pl
        formValue key = Dict.get key model.queenRearingForm |> Maybe.withDefault ""
        inputBg = if model.darkMode then "#2a2a2a" else "white"
        inputColor = if model.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.darkMode then "1px solid #444" else "1px solid #ccc"
        fieldStyles = [ style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
        input key labelText inputType =
            label []
                [ text labelText
                , Html.input ([ type_ inputType, value (formValue key), onInput (QueenRearingInput key), attribute "data-testid" ("qr-input-" ++ key) ] ++ fieldStyles) []
                ]
        selectField key testId options =
            select ([ value (formValue key), onInput (QueenRearingInput key), attribute "data-testid" testId ] ++ fieldStyles) options
        selectFieldWithDefault key defaultVal testId options =
            let
                currentVal =
                    Dict.get key model.queenRearingForm |> Maybe.withDefault defaultVal
            in
            select ([ value currentVal, onInput (QueenRearingInput key), attribute "data-testid" testId ] ++ fieldStyles) options
        actionButton label msg = button [ onClick msg, style "padding" "8px 12px", style "margin" "4px", style "cursor" "pointer" ] [ text label ]
        section title children =
            div [ class ("mb-4 rounded-xl border p-4 shadow-sm " ++ (if model.darkMode then "border-slate-700 bg-slate-900 text-slate-100" else "border-slate-200 bg-white text-slate-900")) ]
                (h3 [ class "mb-4 mt-0 text-lg font-semibold" ] [ text title ] :: children)
        availableStarters = List.filter (\colony -> colony.availability == Domain.Available) model.queenRearingData.starterColonies
        availableFinishers = List.filter (\colony -> colony.availability == Domain.Available) model.queenRearingData.finisherColonies
        activeQueens = List.filter .active model.queenRearingData.breederQueens
        sortedBatches =
            let
                sortedNumbers =
                    model.queenRearingData.rearingBatches
                        |> List.map (\batch -> { number = batch.number, status = batch.status, nextActionAt = batch.deadlineEpoch })
                        |> Domain.sortBatches model.currentEpoch
                        |> List.map .number
            in
            List.filterMap (\number -> List.filter (\batch -> batch.number == number) model.queenRearingData.rearingBatches |> List.head) sortedNumbers
        filteredBatches =
            Domain.filterBatches
                model.queenRearingBatchSearch
                (Domain.batchStatusFromFilterString model.queenRearingBatchStatusFilter)
                model.queenRearingData.breederQueens
                sortedBatches
        detailId =
            case model.viewState of
                QueenRearingBatchView identifier -> Just identifier
                _ -> Nothing
        batchView batch =
            let
                trelloSection =
                    let
                        trelloConfigured =
                            String.trim model.trelloApiKey /= ""
                                && String.trim model.trelloToken /= ""
                                && String.trim model.trelloBoardId /= ""
                                && String.trim model.trelloListId /= ""

                        isExporting =
                            model.trelloExportingBatchId == Just batch.id

                        buttonLabel =
                            if isExporting then
                                tr "Exporting to Trello…" "Eksportowanie do Trello…"

                            else
                                tr "Export to Trello" "Exportuj do Trello"
                    in
                    div [ class "my-3 flex flex-wrap items-center gap-2", attribute "data-testid" ("qr-trello-section-" ++ batch.id) ]
                        ([ button
                            [ type_ "button"
                            , onClick (ExportBatchToTrello batch.id)
                            , disabled isExporting
                            , attribute "data-testid" ("qr-export-trello-" ++ batch.id)
                            , class "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md bg-blue-600 hover:bg-blue-700 text-white cursor-pointer disabled:opacity-50"
                            , style "background-color" "#2563eb"
                            , style "color" "#ffffff"
                            ]
                            [ text buttonLabel ]
                         ]
                            ++ (if not trelloConfigured then
                                    [ button
                                        [ type_ "button"
                                        , onClick (NavigateTo SettingsView)
                                        , attribute "data-testid" "qr-trello-unconfigured"
                                        , class "qr-custom-btn px-3 py-1.5 text-xs font-medium rounded-md border border-slate-300 dark:border-slate-600 text-slate-700 dark:text-slate-300 cursor-pointer"
                                        ]
                                        [ text (tr "Configure Trello in Settings" "Skonfiguruj Trello w Ustawieniach") ]
                                    ]

                                else
                                    []
                               )
                            ++ [ case batch.trelloCardUrl of
                                    Just url ->
                                        if String.trim url /= "" then
                                            a
                                                [ href url
                                                , target "_blank"
                                                , rel "noopener noreferrer"
                                                , attribute "data-testid" ("qr-trello-card-link-" ++ batch.id)
                                                , class "text-sm underline text-blue-600 dark:text-blue-400"
                                                ]
                                                [ text (tr "Open card in Trello ↗" "Otwórz kartę w Trello ↗") ]

                                        else
                                            text ""

                                    Nothing ->
                                        text ""
                               ]
                        )

                graftDate = String.left 10 batch.graftedAt
                starterDate = Maybe.withDefault (Domain.addCalendarDays batch.starterDurationDays graftDate) batch.starterTransferAt
                finisherDate = Maybe.withDefault (Domain.addCalendarDays batch.isolationDay graftDate) batch.isolationAt
                emergenceDate = Maybe.withDefault (Domain.addCalendarDays batch.emergenceDay graftDate) batch.emergenceAt
                timeline = batchTimeline english model.currentDate batch graftDate starterDate finisherDate emergenceDate
                statusText =
                    case batch.status of
                        Domain.Planned -> tr "Planned" "Zaplanowana"
                        Domain.InStarter -> tr "In starter" "W starterze"
                        Domain.InFinisher -> tr "In finisher" "W finisherze"
                        Domain.InIncubator -> tr "In incubator" "W inkubatorze"
                        Domain.Completed -> tr "Completed" "Zakończona"
                maybeAlert =
                    Domain.batchActionAlert model.currentDate batch
                eligibleTargets =
                    if batch.status == Domain.InStarter then
                        Domain.eligibleCombineTargets batch model.queenRearingData.rearingBatches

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
                                    Domain.formatActionAlert english alert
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
                        Domain.InStarter -> batch.starterTransferAt
                        Domain.InFinisher -> batch.isolationAt
                        Domain.InIncubator -> batch.emergenceAt
                        _ -> Nothing
                urgency = Domain.classifyUrgency model.currentEpoch batch.deadlineEpoch
                urgencyColor =
                    case urgency of
                        Domain.Overdue -> "#e74c3c"
                        Domain.DueWithin24Hours -> "#f1c40f"
                        Domain.Later -> "#27ae60"
                        Domain.NoDeadline -> "#7f8c8d"
                deadlineText =
                    case ( urgency, batch.deadlineEpoch ) of
                        ( Domain.Overdue, Just due ) -> tr "Overdue by " "Opóźnienie: " ++ remainingText (model.currentEpoch - due)
                        ( Domain.DueWithin24Hours, Just due ) -> tr "Due in " "Termin za " ++ remainingText (due - model.currentEpoch)
                        ( Domain.Later, Just due ) -> tr "Due in " "Termin za " ++ remainingText (due - model.currentEpoch)
                        _ -> tr "No upcoming action" "Brak nadchodzących działań"
                candidateStarterPeriod =
                    let
                        rawGraft =
                            formValue "graftedAt"

                        effectiveGraftDate =
                            if Domain.isValidDateStr rawGraft then
                                rawGraft

                            else if Domain.isValidDateStr batch.graftedAt then
                                String.left 10 (String.trim batch.graftedAt)

                            else
                                model.currentDate
                    in
                    { startDate = effectiveGraftDate
                    , endDate = Domain.resolveMilestoneDate Nothing model.starterDurationDays effectiveGraftDate
                    }

                candidateFinisherPeriod =
                    let
                        batchGraftDate =
                            String.left 10 (String.trim batch.graftedAt)
                    in
                    { startDate = Domain.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays batchGraftDate
                    , endDate = Domain.resolveMilestoneDate batch.isolationAt batch.isolationDay batchGraftDate
                    }

                breedingFrameLabel frame =
                    frame.number ++ " (" ++ String.fromInt frame.larvaeCount ++ " " ++ tr "larvae" "larw" ++ " · NFC: " ++ frame.nfcTagId ++ ")"

                transitionControls =
                    case batch.status of
                        Domain.Planned ->
                            [ label [] [ text (tr "Active breeder queen" "Aktywna matka reprodukcyjna")
                              , selectField "breederQueenId" ("qr-breeder-" ++ batch.id)
                                    (option [ value "" ] [ text (tr "Choose a breeder queen" "Wybierz matkę reprodukcyjną") ] :: List.map (\queen -> option [ value queen.id ] [ text (String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line) ]) activeQueens)
                              ]
                            , label [] [ text (tr "Breeding frame" "Ramka hodowlana")
                              , selectFieldWithDefault "breedingFrameId" (Maybe.withDefault "" batch.breedingFrameId) ("qr-breeding-frame-" ++ batch.id)
                                    (option [ value "" ] [ text (tr "Choose a breeding frame" "Wybierz ramkę hodowlaną") ] :: List.map (\frame -> option [ value frame.id ] [ text (breedingFrameLabel frame) ]) model.queenRearingData.breedingFrames)
                              ]
                            , input "graftCount" (tr "Grafts" "Liczba przełożonych larw") "number"
                            , label [] [ text (tr "Starter colony" "Starter")
                              , selectFieldWithDefault "starterId" (Maybe.withDefault "" batch.starterColonyId) ("qr-starter-" ++ batch.id)
                                    (option [ value "" ] [ text (tr "Choose a free starter" "Wybierz wolny starter") ] :: List.map (\colony -> option [ value colony.id ] [ text (String.fromInt colony.hiveNumber) ]) model.queenRearingData.starterColonies)
                              ]
                            , div [ class "mb-3 rounded border border-slate-200 p-2 text-xs", attribute "data-testid" ("qr-starter-availability-" ++ batch.id) ]
                                [ strong [ class "block mb-1 text-slate-700" ] [ text (tr "Starter availability (" "Dostępność starterów (" ++ candidateStarterPeriod.startDate ++ " – " ++ candidateStarterPeriod.endDate ++ "):") ]
                                , div [ class "space-y-1" ]
                                    (List.map
                                        (\colony ->
                                            let
                                                isAvailable =
                                                    Domain.isColonyAvailableForPeriod colony.id True (Just batch.id) candidateStarterPeriod model.queenRearingData.rearingBatches
                                                        && (colony.activeBatchId == Nothing || colony.activeBatchId == Just batch.id)

                                                periods =
                                                    Domain.colonyOccupancyPeriods colony.id True model.queenRearingData.rearingBatches

                                                colonyName =
                                                    (if colony.name == "" then tr "Hive " "Ul " else colony.name ++ " · ") ++ String.fromInt colony.hiveNumber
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
                                        model.queenRearingData.starterColonies
                                    )
                                ]
                            , input "graftedAt" (tr "Graft date" "Data przekładania") "date"
                            , actionButton (tr "Start batch" "Rozpocznij serię") (StartRearingBatch batch.id)
                            ]

                        Domain.InStarter ->
                            [ input "count" (tr "Accepted cells (0 to graft count)" "Przyjęte mateczniki (0 do liczby larw)") "number"
                            , label [] [ text (tr "Free finisher" "Wolny finisher")
                              , selectFieldWithDefault "finisherId" (Maybe.withDefault "" batch.finisherColonyId) "qr-finisher-select"
                                    (option [ value "" ] [ text (tr "Choose a free finisher" "Wybierz wolny finisher") ] :: List.map (\colony -> option [ value colony.id ] [ text (String.fromInt colony.hiveNumber) ]) model.queenRearingData.finisherColonies)
                              ]
                            , div [ class "mb-3 rounded border border-slate-200 p-2 text-xs", attribute "data-testid" ("qr-finisher-availability-" ++ batch.id) ]
                                [ strong [ class "block mb-1 text-slate-700" ] [ text (tr "Finisher availability (" "Dostępność finisherów (" ++ candidateFinisherPeriod.startDate ++ " – " ++ candidateFinisherPeriod.endDate ++ "):") ]
                                , div [ class "space-y-1" ]
                                    (List.map
                                        (\colony ->
                                            let
                                                isAvailable =
                                                    Domain.isColonyAvailableForPeriod colony.id False (Just batch.id) candidateFinisherPeriod model.queenRearingData.rearingBatches
                                                        && (colony.activeBatchId == Nothing || colony.activeBatchId == Just batch.id)

                                                periods =
                                                    Domain.colonyOccupancyPeriods colony.id False model.queenRearingData.rearingBatches

                                                colonyName =
                                                    (if colony.name == "" then tr "Hive " "Ul " else colony.name ++ " · ") ++ String.fromInt colony.hiveNumber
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
                                        model.queenRearingData.finisherColonies
                                    )
                                ]
                            , actionButton (tr "Move to finisher" "Przenieś do finishera") (TransitionRearingBatch batch.id "toFinisher")
                            , combineButton
                            , actionButton (tr "Complete with zero accepted cells" "Zakończ bez przyjętych mateczników") (TransitionRearingBatch batch.id "zeroComplete")
                            ]

                        Domain.InFinisher ->
                            [ input "incubatorBar" (tr "Incubator bar number" "Numer listwy inkubatorowej") "text"
                            , actionButton (tr "Move to incubator" "Przenieś do inkubatora") (TransitionRearingBatch batch.id "toIncubator")
                            , input "count" (tr "Emerged queens (0 to accepted count)" "Wygryzione matki (0 do przyjętych)") "number"
                            , actionButton (tr "Complete directly" "Zakończ bezpośrednio") (TransitionRearingBatch batch.id "completeDirect")
                            ]

                        Domain.InIncubator ->
                            [ input "count" (tr "Emerged queens (0 to accepted count)" "Wygryzione matki (0 do przyjętych)") "number"
                            , actionButton (tr "Complete batch" "Zakończ serię") (TransitionRearingBatch batch.id "completeIncubator")
                            ]

                        Domain.Completed ->
                            []

                resourceAssignmentSection =
                    let
                        assignStarterKey =
                            "assignStarterId." ++ batch.id

                        assignFinisherKey =
                            "assignFinisherId." ++ batch.id

                        assignGraftedAtKey =
                            "assignGraftedAt." ++ batch.id

                        assignBreedingFrameKey =
                            "assignBreedingFrameId." ++ batch.id

                        selectedStarterId =
                            Dict.get assignStarterKey model.queenRearingForm
                                |> Maybe.withDefault (Maybe.withDefault "" batch.starterColonyId)

                        selectedFinisherId =
                            Dict.get assignFinisherKey model.queenRearingForm
                                |> Maybe.withDefault (Maybe.withDefault "" batch.finisherColonyId)

                        effectiveGraftDate =
                            if batch.status == Domain.Planned then
                                let
                                    assignGraft =
                                        formValue assignGraftedAtKey

                                    formGraft =
                                        formValue "graftedAt"
                                in
                                if Domain.isValidDateStr (String.left 10 (String.trim assignGraft)) then
                                    String.left 10 (String.trim assignGraft)

                                else if Domain.isValidDateStr (String.left 10 (String.trim formGraft)) then
                                    String.left 10 (String.trim formGraft)

                                else
                                    String.left 10 (String.trim batch.graftedAt)

                            else
                                String.left 10 (String.trim batch.graftedAt)

                        hasValidGraft =
                            Domain.isValidDateStr effectiveGraftDate

                        assignTransferDate =
                            if hasValidGraft then
                                Domain.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays effectiveGraftDate

                            else
                                ""

                        assignIsolationDate =
                            if hasValidGraft then
                                Domain.resolveMilestoneDate batch.isolationAt batch.isolationDay effectiveGraftDate

                            else
                                ""

                        assignStarterPeriod =
                            { startDate = effectiveGraftDate, endDate = assignTransferDate }

                        assignFinisherPeriod =
                            { startDate = assignTransferDate, endDate = assignIsolationDate }

                        starterCheck =
                            if selectedStarterId /= "" && hasValidGraft then
                                Domain.checkColonyAssignment selectedStarterId True (Just batch.id) assignStarterPeriod model.queenRearingData.rearingBatches

                            else
                                { conflicts = [], handovers = [] }

                        finisherCheck =
                            if selectedFinisherId /= "" && hasValidGraft then
                                Domain.checkColonyAssignment selectedFinisherId False (Just batch.id) assignFinisherPeriod model.queenRearingData.rearingBatches

                            else
                                { conflicts = [], handovers = [] }

                        colonyLabel colony =
                            (if String.trim colony.name == "" then
                                ""

                             else
                                colony.name ++ " · "
                            )
                                ++ String.fromInt colony.hiveNumber

                        conflictMessages =
                            List.map
                                (\p ->
                                    tr "Starter conflict: overlaps with batch " "Konflikt startera: nakłada się z serią "
                                        ++ p.batchNumber
                                        ++ " ("
                                        ++ p.startDate
                                        ++ " – "
                                        ++ p.endDate
                                        ++ ")"
                                )
                                starterCheck.conflicts
                                ++ List.map
                                    (\p ->
                                        tr "Finisher conflict: overlaps with batch " "Konflikt finishera: nakłada się z serią "
                                            ++ p.batchNumber
                                            ++ " ("
                                            ++ p.startDate
                                            ++ " – "
                                            ++ p.endDate
                                            ++ ")"
                                    )
                                    finisherCheck.conflicts

                        handoverMessages =
                            List.map
                                (\p ->
                                    tr "Starter handover on " "Ciągłość startera (handover) w dniu "
                                        ++ p.endDate
                                        ++ tr " with batch " " z serią "
                                        ++ p.batchNumber
                                )
                                starterCheck.handovers
                                ++ List.map
                                    (\p ->
                                        tr "Finisher handover on " "Ciągłość finishera (handover) w dniu "
                                            ++ p.endDate
                                            ++ tr " with batch " " z serią "
                                            ++ p.batchNumber
                                    )
                                    finisherCheck.handovers
                    in
                    div [ class "my-3 rounded border border-slate-200 p-3", attribute "data-testid" ("qr-resource-assignment-" ++ batch.id) ]
                        [ h5 [ class "mt-0 mb-2 font-semibold text-sm" ] [ text (tr "Resource assignment (without changing status)" "Przypisanie zasobów (bez zmiany stanu)") ]
                        , if batch.status == Domain.Planned then
                            label [ class "block text-xs mb-2" ]
                                [ text (tr "Planned graft date" "Planowana data przekładania")
                                , Html.input ([ type_ "date", value effectiveGraftDate, onInput (QueenRearingInput assignGraftedAtKey), attribute "data-testid" ("qr-assign-graftedAt-" ++ batch.id) ] ++ fieldStyles) []
                                ]

                          else
                            text ""
                        , label [ class "block text-xs mb-1" ]
                            [ text (tr "Assigned starter" "Przypisany starter")
                            , selectFieldWithDefault assignStarterKey (Maybe.withDefault "" batch.starterColonyId) ("qr-assign-starter-" ++ batch.id)
                                (option [ value "" ] [ text (tr "None / Unassigned" "Brak / Nieprzypisany") ]
                                    :: List.map (\colony -> option [ value colony.id ] [ text (colonyLabel colony) ]) model.queenRearingData.starterColonies
                                )
                            ]
                        , label [ class "block text-xs mb-1" ]
                            [ text (tr "Assigned finisher" "Przypisany finisher")
                            , selectFieldWithDefault assignFinisherKey (Maybe.withDefault "" batch.finisherColonyId) ("qr-assign-finisher-" ++ batch.id)
                                (option [ value "" ] [ text (tr "None / Unassigned" "Brak / Nieprzypisany") ]
                                    :: List.map (\colony -> option [ value colony.id ] [ text (colonyLabel colony) ]) model.queenRearingData.finisherColonies
                                )
                            ]
                        , label [ class "block text-xs mb-1" ]
                            [ text (tr "Assigned breeding frame" "Przypisana ramka hodowlana")
                            , selectFieldWithDefault assignBreedingFrameKey (Maybe.withDefault "" batch.breedingFrameId) ("qr-assign-frame-" ++ batch.id)
                                (option [ value "" ] [ text (tr "None / Unassigned" "Brak / Nieprzypisana") ]
                                    :: List.map (\frame -> option [ value frame.id ] [ text (breedingFrameLabel frame) ]) model.queenRearingData.breedingFrames
                                )
                            ]
                        , if not (List.isEmpty conflictMessages) then
                            div
                                [ class "mb-2 rounded border border-rose-300 bg-rose-50 p-2 text-xs text-rose-800"
                                , attribute "role" "alert"
                                , attribute "data-testid" "qr-assignment-conflict-warning"
                                ]
                                (List.map (\msg -> div [] [ text ("⚠️ " ++ msg) ]) conflictMessages)

                          else if not (List.isEmpty handoverMessages) then
                            div
                                [ class "mb-2 rounded border border-emerald-300 bg-emerald-50 p-2 text-xs text-emerald-800"
                                , attribute "data-testid" "qr-assignment-handover-info"
                                ]
                                (List.map (\msg -> div [] [ text ("✓ " ++ msg) ]) handoverMessages)

                          else
                            text ""
                        , button
                            [ type_ "button"
                            , onClick (AssignRearingBatchResources batch.id)
                            , attribute "data-testid" ("qr-save-resources-" ++ batch.id)
                            , style "padding" "8px 12px"
                            , style "margin" "4px 0"
                            , style "cursor" "pointer"
                            ]
                            [ text (tr "Save resource assignment" "Zapisz przypisanie zasobów") ]
                        ]
            in
            div
                ([ attribute "data-testid" ("qr-batch-" ++ batch.id), style "padding" "12px", style "margin" "8px 0", style "border" "1px solid #ddd", style "border-radius" "6px" ]
                    ++ (if detailId == Just batch.id then [] else [ onClick (NavigateTo (QueenRearingBatchView batch.id)), style "cursor" "pointer" ])
                )
                (if detailId == Just batch.id then
                ([ batchHeader
                 , p [] [ text (tr "Breeder queen: " "Matka reprodukcyjna: " ++ (model.queenRearingData.breederQueens |> List.filter (\queen -> queen.id == batch.breederQueenId) |> List.head |> Maybe.map (\queen -> String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line ++ " · " ++ queen.markingColor ++ " " ++ queen.markingCode) |> Maybe.withDefault batch.breederQueenId)) ]
                 , p [ attribute "data-testid" ("qr-batch-frame-" ++ batch.id) ] [ text (tr "Breeding frame: " "Ramka hodowlana: " ++ (batch.breedingFrameId |> Maybe.andThen (\identifier -> model.queenRearingData.breedingFrames |> List.filter (\frame -> frame.id == identifier) |> List.head) |> Maybe.map breedingFrameLabel |> Maybe.withDefault "—")) ]
                 , p [] [ text (tr "Grafts: " "Przełożone larwy: " ++ String.fromInt batch.graftCount ++ tr " · Accepted: " " · Przyjęte: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.acceptedCount) ++ tr " · Emerged: " " · Wygryzione: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.emergedCount)) ]
                 , p [] [ text (tr "Starter colony: " "Starter: " ++ (batch.starterColonyId |> Maybe.andThen (\identifier -> model.queenRearingData.starterColonies |> List.filter (\colony -> colony.id == identifier) |> List.head) |> Maybe.map (.hiveNumber >> String.fromInt) |> Maybe.withDefault "—") ++ tr " · Finisher colony: " " · Finisher: " ++ (batch.finisherColonyId |> Maybe.andThen (\identifier -> model.queenRearingData.finisherColonies |> List.filter (\colony -> colony.id == identifier) |> List.head) |> Maybe.map (.hiveNumber >> String.fromInt) |> Maybe.withDefault "—")) ]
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
                    ++ [ resourceAssignmentSection ]
                    ++ transitionControls
                    ++ [ let
                            notesKey =
                                "notes." ++ batch.id

                            notesValue =
                                Dict.get notesKey model.queenRearingForm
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
                       , trelloSection
                       , Ui.compactButton Ui.Destructive [ stopPropagationOn "click" (Decode.succeed (DeleteRearingBatch batch.id, True)), title (tr "Delete batch" "Usuń serię"), attribute "aria-label" (tr "Delete batch" "Usuń serię") ] [ text "🗑️" ]
                       ]
                )
                else
                    [ batchHeader
                    , p [] [ text (tr "Grafted: " "Data przełożenia larw: " ++ graftDate ++ " · " ++ tr "Expected emergence: " "Planowane wygryzienie: " ++ emergenceDate) ]
                    ]
                )
        calendarSection =
            let
                allEvents =
                    Domain.calculateCalendarEvents model.queenRearingData.rearingBatches

                calendarWeek =
                    Domain.getCalendarWeek model.currentDate model.queenRearingCalendarWeekOffset allEvents

                totalWeekEvents =
                    List.sum (List.map (List.length << .events) calendarWeek.days)

                dayShort dayOfWeek =
                    case dayOfWeek of
                        1 ->
                            tr "Mon" "Pn"

                        2 ->
                            tr "Tue" "Wt"

                        3 ->
                            tr "Wed" "Śr"

                        4 ->
                            tr "Thu" "Cz"

                        5 ->
                            tr "Fri" "Pt"

                        6 ->
                            tr "Sat" "Sb"

                        7 ->
                            tr "Sun" "Nd"

                        _ ->
                            ""

                navBtnStyle =
                    "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md transition-colors cursor-pointer "
                        ++ (if model.darkMode then
                                "bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-600"

                            else
                                "bg-white hover:bg-slate-100 text-slate-800 border border-slate-300 shadow-xs"
                           )

                todayBtnStyle =
                    "qr-custom-btn px-3 py-1.5 text-sm font-medium rounded-md transition-colors cursor-pointer bg-emerald-700 hover:bg-emerald-800 text-white shadow-xs"

                renderEvent event =
                    let
                        timing =
                            Domain.classifyEventTiming model.currentDate event.date

                        styleConfig =
                            case timing of
                                Domain.EventOverdue ->
                                    { cardBg =
                                        if model.darkMode then
                                            "bg-red-950/40"

                                        else
                                            "bg-red-50"
                                    , cardBorder =
                                        if model.darkMode then
                                            "border-red-800/80"

                                        else
                                            "border-red-300"
                                    , textCol =
                                        if model.darkMode then
                                            "text-red-200"

                                        else
                                            "text-red-900"
                                    , badgeBg = "bg-red-600 text-white"
                                    , badgeLabel = tr "Overdue" "Zaległe"
                                    , timingTestId = "qr-event-overdue"
                                    }

                                Domain.EventToday ->
                                    { cardBg =
                                        if model.darkMode then
                                            "bg-amber-950/40"

                                        else
                                            "bg-amber-50"
                                    , cardBorder =
                                        if model.darkMode then
                                            "border-amber-800/80"

                                        else
                                            "border-amber-300"
                                    , textCol =
                                        if model.darkMode then
                                            "text-amber-200"

                                        else
                                            "text-amber-900"
                                    , badgeBg = "bg-amber-600 text-white"
                                    , badgeLabel = tr "Today" "Dziś"
                                    , timingTestId = "qr-event-today"
                                    }

                                Domain.EventFuture ->
                                    { cardBg =
                                        if model.darkMode then
                                            "bg-slate-800/80"

                                        else
                                            "bg-slate-50"
                                    , cardBorder =
                                        if model.darkMode then
                                            "border-slate-700"

                                        else
                                            "border-slate-200"
                                    , textCol =
                                        if model.darkMode then
                                            "text-slate-100"

                                        else
                                            "text-slate-900"
                                    , badgeBg =
                                        if model.darkMode then
                                            "bg-slate-700 text-slate-200"

                                        else
                                            "bg-slate-200 text-slate-700"
                                    , badgeLabel = tr "Upcoming" "Planowane"
                                    , timingTestId = "qr-event-future"
                                    }

                        stage =
                            Domain.stageLabel english event.stage
                    in
                    button
                        [ onClick (NavigateTo (QueenRearingBatchView event.batchId))
                        , type_ "button"
                        , attribute "data-testid" ("qr-calendar-event-" ++ event.batchId)
                        , attribute "data-timing" styleConfig.timingTestId
                        , class
                            ("qr-custom-btn w-full text-left p-2.5 rounded-lg border text-sm cursor-pointer block hover:brightness-95 dark:hover:brightness-110 "
                                ++ styleConfig.cardBg
                                ++ " "
                                ++ styleConfig.cardBorder
                            )
                        ]
                        [ div [ class "flex items-center justify-between gap-1 mb-1" ]
                            [ span [ class ("text-[10px] uppercase tracking-wider font-bold px-1.5 py-0.5 rounded " ++ styleConfig.badgeBg), attribute "data-testid" styleConfig.timingTestId ]
                                [ text styleConfig.badgeLabel ]
                            , span [ class "text-xs font-mono font-bold opacity-80" ]
                                [ text event.batchNumber ]
                            ]
                        , div [ class ("font-semibold text-sm " ++ styleConfig.textCol) ]
                            [ text stage ]
                        , div [ class "text-xs opacity-70 mt-0.5" ]
                            [ text (tr "Series: " "Seria: " ++ event.batchNumber) ]
                        ]

                renderDay day =
                    let
                        isToday =
                            day.isToday

                        dayBg =
                            if model.darkMode then
                                if isToday then
                                    "bg-slate-900 border-blue-500 ring-2 ring-blue-500/30"

                                else
                                    "bg-slate-900/60 border-slate-700/80"

                            else if isToday then
                                "bg-white border-blue-500 ring-2 ring-blue-400/30 shadow-sm"

                            else
                                "bg-white border-slate-200 shadow-xs"
                    in
                    div
                        [ class ("rounded-xl border p-3 flex flex-col " ++ dayBg)
                        , attribute "data-testid" ("qr-calendar-day-" ++ day.date)
                        ]
                        [ div [ class "flex items-center justify-between border-b pb-2 mb-2 border-slate-200 dark:border-slate-700" ]
                            [ div [ class "flex items-baseline gap-2" ]
                                [ span [ class "font-bold text-sm" ] [ text (dayShort day.dayOfWeek) ]
                                , span [ class "text-xs text-slate-500 dark:text-slate-400 font-mono" ] [ text day.date ]
                                ]
                            , if isToday then
                                span
                                    [ class "text-xs font-bold px-2 py-0.5 rounded-full bg-blue-600 text-white"
                                    , attribute "data-testid" "qr-calendar-day-today"
                                    ]
                                    [ text (tr "Today" "Dziś") ]

                              else
                                text ""
                            ]
                        , if List.isEmpty day.events then
                            div [ class "flex items-center text-xs text-slate-400 dark:text-slate-500 italic py-2" ]
                                [ text (tr "No tasks" "Brak zadań") ]

                          else
                            div [ class "flex flex-col gap-1.5" ]
                                (List.map renderEvent day.events)
                        ]
            in
            section (tr "Queen Rearing Calendar" "Kalendarz prac w hodowli matek")
                [ div [ class "flex flex-wrap items-center justify-between gap-3 mb-4" ]
                    [ div [ class "flex items-center gap-2" ]
                        [ button
                            [ onClick (ChangeQueenRearingCalendarWeek -1)
                            , attribute "data-testid" "qr-calendar-prev-week"
                            , class navBtnStyle
                            ]
                            [ text (tr "← Previous week" "← Poprzedni tydzień") ]
                        , button
                            [ onClick ResetQueenRearingCalendarWeek
                            , attribute "data-testid" "qr-calendar-current-week"
                            , class todayBtnStyle
                            ]
                            [ text (tr "Current week" "Bieżący tydzień") ]
                        , button
                            [ onClick (ChangeQueenRearingCalendarWeek 1)
                            , attribute "data-testid" "qr-calendar-next-week"
                            , class navBtnStyle
                            ]
                            [ text (tr "Next week →" "Następny tydzień →") ]
                        ]
                    , div [ class "text-sm font-semibold text-slate-700 dark:text-slate-300 font-mono" ]
                        [ text (calendarWeek.startDate ++ "  —  " ++ calendarWeek.endDate) ]
                    ]
                , if totalWeekEvents == 0 then
                    div
                        [ attribute "data-testid" "qr-calendar-empty"
                        , class "p-8 text-center rounded-xl border border-dashed border-slate-300 dark:border-slate-700 my-4 bg-slate-50/50 dark:bg-slate-800/30"
                        ]
                        [ p [ class "text-base font-medium text-slate-600 dark:text-slate-400 m-0" ]
                            [ text (tr "No scheduled tasks this week." "Brak zaplanowanych prac w tym tygodniu.") ]
                        , p [ class "text-xs text-slate-400 dark:text-slate-500 mt-1 m-0" ]
                            [ text (tr "Batches with active or planned milestones will appear in their scheduled weeks." "Serie z zaplanowanymi etapami pojawią się w odpowiednich tygodniach.") ]
                        ]

                  else
                    text ""
                , div
                    [ class "flex flex-col gap-3 mt-4"
                    , attribute "data-testid" "qr-calendar-week-grid"
                    ]
                    (List.map renderDay calendarWeek.days)
                ]

        analyticsSection =
            let
                analyticsFilter =
                    { startDate = model.queenRearingAnalyticsStartDate
                    , endDate = model.queenRearingAnalyticsEndDate
                    , breederQueenId = model.queenRearingAnalyticsBreederId
                    }

                summary =
                    Domain.calculateOutcomeSummary analyticsFilter sortedBatches

                cardStyle =
                    if model.darkMode then
                        "rounded-xl border border-slate-700 bg-slate-800/70 p-4 text-slate-100"

                    else
                        "rounded-xl border border-slate-200 bg-slate-50 p-4 text-slate-900"

                mutedTextStyle =
                    if model.darkMode then
                        "text-xs text-slate-400"

                    else
                        "text-xs text-slate-600"

                breederLabel breederId =
                    model.queenRearingData.breederQueens
                        |> List.filter (\q -> q.id == breederId)
                        |> List.head
                        |> Maybe.map (\q -> String.fromInt q.hiveNumber ++ " · " ++ q.breed ++ " " ++ q.line)
                        |> Maybe.withDefault breederId

                renderRateCard testId ratioTestId titleText rate ratioDesc =
                    let
                        rateValueText =
                            case rate.percentage of
                                Just pct ->
                                    Domain.formatPercentage pct

                                Nothing ->
                                    tr "no data" "brak danych"
                    in
                    div [ class cardStyle, attribute "data-testid" testId ]
                        [ div [ class ("text-sm font-medium mb-1 " ++ (if model.darkMode then "text-slate-300" else "text-slate-600")) ]
                            [ text titleText ]
                        , div [ class "text-2xl font-bold mb-1" ]
                            [ text rateValueText ]
                        , div [ class ("text-sm font-mono mb-1 " ++ (if model.darkMode then "text-emerald-400" else "text-emerald-700")), attribute "data-testid" ratioTestId ]
                            [ text (String.fromInt rate.numerator ++ " / " ++ String.fromInt rate.denominator) ]
                        , div [ class mutedTextStyle ]
                            [ text ratioDesc ]
                        ]

                renderAnalyticsBatch batch =
                    let
                        graftDate =
                            String.left 10 (String.trim batch.graftedAt)
                    in
                    button
                        [ type_ "button"
                        , onClick (NavigateTo (QueenRearingBatchView batch.id))
                        , attribute "data-testid" ("qr-analytics-batch-" ++ batch.id)
                        , class
                            ("qr-custom-btn w-full text-left rounded-lg border p-3 transition-colors cursor-pointer flex flex-wrap items-center justify-between gap-2 "
                                ++ (if model.darkMode then
                                        "border-slate-700 bg-slate-800/60 hover:bg-slate-800 text-slate-100"

                                    else
                                        "border-slate-200 bg-white hover:bg-slate-50 text-slate-900"
                                   )
                            )
                        ]
                        [ div []
                            [ div [ class "font-semibold text-sm" ]
                                [ text (batch.number ++ " · " ++ breederLabel batch.breederQueenId) ]
                            , div [ class mutedTextStyle ]
                                [ text (tr "Grafted: " "Data przełożenia: " ++ (if graftDate == "" then "—" else graftDate)) ]
                            ]
                        , div [ class "flex flex-wrap items-center gap-3 text-xs font-mono" ]
                            [ span [] [ text (tr "Grafts: " "Larwy: " ++ String.fromInt batch.graftCount) ]
                            , span [] [ text (tr "Accepted: " "Przyjęte: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.acceptedCount)) ]
                            , span [] [ text (tr "Emerged: " "Wygryzione: " ++ Maybe.withDefault "—" (Maybe.map String.fromInt batch.emergedCount)) ]
                            , span [ class (if model.darkMode then "text-emerald-400 font-sans font-semibold" else "text-emerald-700 font-sans font-semibold") ]
                                [ text (tr "Details →" "Szczegóły →") ]
                            ]
                        ]

                filterInputStyle =
                    [ style "padding" "8px 12px"
                    , style "font-size" "14px"
                    , style "background" inputBg
                    , style "color" inputColor
                    , style "border" inputBorder
                    , style "border-radius" "6px"
                    , style "box-sizing" "border-box"
                    ]
            in
            section (tr "Queen Rearing Outcome Analytics" "Zestawienia skuteczności hodowli matek")
                [ div
                    [ class "flex flex-wrap items-end gap-3 mb-4"
                    , attribute "data-testid" "qr-analytics-filter-bar"
                    ]
                    [ div [ class "flex flex-col gap-1" ]
                        [ label [ class "text-sm font-medium", style "color" inputColor ]
                            [ text (tr "From (graft date)" "Od (data przełożenia)") ]
                        , Html.input
                            ([ type_ "date"
                             , value model.queenRearingAnalyticsStartDate
                             , onInput SetQueenRearingAnalyticsStartDate
                             , attribute "aria-label" (tr "From graft date" "Od daty przełożenia")
                             , attribute "data-testid" "qr-analytics-start-date"
                             ]
                                ++ filterInputStyle
                            )
                            []
                        ]
                    , div [ class "flex flex-col gap-1" ]
                        [ label [ class "text-sm font-medium", style "color" inputColor ]
                            [ text (tr "To (graft date)" "Do (data przełożenia)") ]
                        , Html.input
                            ([ type_ "date"
                             , value model.queenRearingAnalyticsEndDate
                             , onInput SetQueenRearingAnalyticsEndDate
                             , attribute "aria-label" (tr "To graft date" "Do daty przełożenia")
                             , attribute "data-testid" "qr-analytics-end-date"
                             ]
                                ++ filterInputStyle
                            )
                            []
                        ]
                    , div [ class "flex flex-col gap-1 min-w-[200px] flex-1" ]
                        [ label [ class "text-sm font-medium", style "color" inputColor ]
                            [ text (tr "Breeder queen" "Matka reproduktorka") ]
                        , select
                            ([ value model.queenRearingAnalyticsBreederId
                             , onInput SetQueenRearingAnalyticsBreederId
                             , attribute "aria-label" (tr "Filter by breeder queen" "Filtruj według matki reproduktorki")
                             , attribute "data-testid" "qr-analytics-breeder-filter"
                             ]
                                ++ filterInputStyle
                            )
                            (option [ value "all" ] [ text (tr "All breeder queens" "Wszystkie reproduktorki") ]
                                :: List.map
                                    (\queen ->
                                        let
                                            inactiveSuffix =
                                                if queen.active then
                                                    ""

                                                else
                                                    tr " (inactive)" " (nieaktywna)"
                                        in
                                        option [ value queen.id ]
                                            [ text (String.fromInt queen.hiveNumber ++ " · " ++ queen.breed ++ " " ++ queen.line ++ inactiveSuffix) ]
                                    )
                                    model.queenRearingData.breederQueens
                            )
                        ]
                    , button
                        [ type_ "button"
                        , onClick ResetQueenRearingAnalyticsFilters
                        , attribute "data-testid" "qr-analytics-reset-btn"
                        , class "qr-custom-btn px-3 py-2 text-sm font-medium rounded-md transition-colors cursor-pointer"
                        , style "background" (if model.darkMode then "#334155" else "#f1f5f9")
                        , style "color" (if model.darkMode then "#e2e8f0" else "#334155")
                        , style "border" (if model.darkMode then "1px solid #475569" else "1px solid #cbd5e1")
                        ]
                        [ text (tr "Reset filters" "Resetuj filtry") ]
                    ]
                , if summary.batchCount == 0 then
                    div
                        [ attribute "data-testid" "qr-analytics-empty"
                        , class "p-8 text-center rounded-xl border border-dashed my-4"
                        , style "border-color" (if model.darkMode then "#475569" else "#cbd5e1")
                        , style "background" (if model.darkMode then "rgba(30, 41, 59, 0.4)" else "#f8fafc")
                        ]
                        [ p
                            [ class "text-base font-medium mb-2"
                            , style "color" (if model.darkMode then "#cbd5e1" else "#475569")
                            ]
                            [ text (tr "No data for the selected range." "Brak danych dla wybranego zakresu.") ]
                        , p [ class mutedTextStyle ]
                            [ text (tr "Analytics include only completed batches matching the selected date range and breeder queen." "Zestawienia obejmują wyłącznie ukończone serie spełniające wybrany zakres dat i filtr reproduktorki.") ]
                        ]

                  else
                    div [ class "space-y-4" ]
                        [ div
                            [ class "grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3"
                            , attribute "data-testid" "qr-analytics-summary"
                            ]
                            [ div [ class cardStyle, attribute "data-testid" "qr-analytics-batch-count" ]
                                [ div [ class mutedTextStyle ] [ text (tr "Completed batches" "Ukończone serie") ]
                                , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.batchCount) ]
                                ]
                            , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-grafted" ]
                                [ div [ class mutedTextStyle ] [ text (tr "Grafted larvae" "Przełożone larwy") ]
                                , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalGrafted) ]
                                ]
                            , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-accepted" ]
                                [ div [ class mutedTextStyle ] [ text (tr "Accepted cells" "Przyjęte mateczniki") ]
                                , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalAccepted) ]
                                ]
                            , div [ class cardStyle, attribute "data-testid" "qr-analytics-total-emerged" ]
                                [ div [ class mutedTextStyle ] [ text (tr "Emerged queens" "Wygryzione matki") ]
                                , div [ class "text-2xl font-bold mt-1" ] [ text (String.fromInt summary.totalEmerged) ]
                                ]
                            ]
                        , div
                            [ class "grid grid-cols-1 md:grid-cols-2 gap-3"
                            , attribute "data-testid" "qr-analytics-rates"
                            ]
                            [ renderRateCard
                                "qr-analytics-acceptance-rate"
                                "qr-analytics-acceptance-ratio"
                                (tr "Acceptance rate" "Wskaźnik przyjęcia")
                                summary.acceptanceRate
                                (tr "Accepted cells / Grafted larvae (batches with both values)" "Przyjęte mateczniki / Przełożone larwy (z serii z obydwoma danymi)")
                            , renderRateCard
                                "qr-analytics-emergence-rate"
                                "qr-analytics-emergence-ratio"
                                (tr "Emergence rate" "Wskaźnik wygryzień")
                                summary.emergenceRate
                                (tr "Emerged queens / Accepted cells (batches with both values)" "Wygryzione matki / Przyjęte mateczniki (z serii z obydwoma danymi)")
                            ]
                        , div [ attribute "data-testid" "qr-analytics-batches", class "space-y-2" ]
                            (h4 [ class "text-sm font-semibold mb-2 mt-4" ]
                                [ text (tr "Included batches" "Uwzględnione serie") ]
                                :: List.map renderAnalyticsBatch summary.batches
                            )
                        ]
                ]
    in
    div [ attribute "data-testid" "queen-rearing-view" ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center" ]
            [ h2 [] [ text (if english then "Queen Rearing" else "Hodowla matek") ]
            , actionButton (tr "Resources" "Zasoby") (NavigateTo QueenRearingResourcesView)
            ]
        , case detailId of
            Just identifier ->
                div []
                    [ actionButton (tr "← Batches" "← Lista serii") (NavigateTo (Maybe.withDefault QueenRearingView model.todoReturnView))
                    , case List.filter (\batch -> batch.id == identifier) model.queenRearingData.rearingBatches |> List.head of
                        Just batch ->
                            batchView batch

                        Nothing ->
                            p [] [ text (tr "Batch not found." "Nie znaleziono serii.") ]
                    ]

            Nothing ->
                div []
                    [ div [ attribute "data-testid" "qr-view-switcher", class "flex flex-wrap gap-2 mb-4" ]
                        [ button
                            [ onClick (SetQueenRearingSubView QRSubViewList)
                            , attribute "data-testid" "qr-view-list"
                            , class
                                ("qr-custom-btn px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer "
                                    ++ (if model.queenRearingSubView == QRSubViewList then
                                            "bg-emerald-700 text-white shadow-sm"

                                        else if model.darkMode then
                                            "bg-slate-800 text-slate-300 hover:bg-slate-700 border border-slate-700"

                                        else
                                            "bg-slate-100 text-slate-700 hover:bg-slate-200 border border-slate-300"
                                       )
                                )
                            ]
                            [ text (tr "Batch list" "Lista serii") ]
                        , button
                            [ onClick (SetQueenRearingSubView QRSubViewCalendar)
                            , attribute "data-testid" "qr-view-calendar"
                            , class
                                ("qr-custom-btn px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer "
                                    ++ (if model.queenRearingSubView == QRSubViewCalendar then
                                            "bg-emerald-700 text-white shadow-sm"

                                        else if model.darkMode then
                                            "bg-slate-800 text-slate-300 hover:bg-slate-700 border border-slate-700"

                                        else
                                            "bg-slate-100 text-slate-700 hover:bg-slate-200 border border-slate-300"
                                       )
                                )
                            ]
                            [ text (tr "Work calendar" "Kalendarz prac") ]
                        , button
                            [ onClick (SetQueenRearingSubView QRSubViewAnalytics)
                            , attribute "data-testid" "qr-view-analytics"
                            , class
                                ("qr-custom-btn px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer "
                                    ++ (if model.queenRearingSubView == QRSubViewAnalytics then
                                            "bg-emerald-700 text-white shadow-sm"

                                        else if model.darkMode then
                                            "bg-slate-800 text-slate-300 hover:bg-slate-700 border border-slate-700"

                                        else
                                            "bg-slate-100 text-slate-700 hover:bg-slate-200 border border-slate-300"
                                       )
                                )
                            ]
                            [ text (tr "Analytics" "Zestawienia") ]
                        , button
                            [ onClick (SetQueenRearingSubView QRSubViewAvailability)
                            , attribute "data-testid" "qr-view-availability"
                            , class
                                ("qr-custom-btn px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer "
                                    ++ (if model.queenRearingSubView == QRSubViewAvailability then
                                            "bg-emerald-700 text-white shadow-sm"

                                        else if model.darkMode then
                                            "bg-slate-800 text-slate-300 hover:bg-slate-700 border border-slate-700"

                                        else
                                            "bg-slate-100 text-slate-700 hover:bg-slate-200 border border-slate-300"
                                       )
                                )
                            ]
                            [ text (tr "Queen availability" "Dostępność matek") ]
                        , button
                            [ onClick (SetQueenRearingSubView QRSubViewExport)
                            , attribute "data-testid" "qr-view-export"
                            , class
                                ("qr-custom-btn px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer "
                                    ++ (if model.queenRearingSubView == QRSubViewExport then
                                            "bg-emerald-700 text-white shadow-sm"

                                        else if model.darkMode then
                                            "bg-slate-800 text-slate-300 hover:bg-slate-700 border border-slate-700"

                                        else
                                            "bg-slate-100 text-slate-700 hover:bg-slate-200 border border-slate-300"
                                       )
                                )
                            ]
                            [ text (tr "Export" "Eksport") ]
                        ]
                    , case model.queenRearingSubView of
                        QRSubViewCalendar ->
                            calendarSection

                        QRSubViewAnalytics ->
                            analyticsSection

                        QRSubViewAvailability ->
                            QueenAvailability.queenAvailabilityView t model

                        QRSubViewExport ->
                            section (tr "Export" "Eksport")
                                [ p [ class "mb-3 text-sm text-slate-600 dark:text-slate-300" ] [ text (tr "Download all queen rearing batches or breeding resources as CSV." "Pobierz wszystkie serie hodowlane lub zasoby hodowlane jako CSV.") ]
                                , div [ class "flex flex-wrap gap-3" ]
                                    [ let
                                        empty = List.isEmpty model.queenRearingData.rearingBatches || model.currentDate == ""
                                        reason = if model.currentDate == "" then tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę." else tr "No batches available to export." "Brak serii do eksportu."
                                      in
                                      button
                                        [ type_ "button", onClick ExportQueenRearingSeries, disabled empty
                                        , attribute "aria-disabled" (if empty then "true" else "false"), attribute "aria-describedby" "qr-export-series-help", title (if empty then reason else tr "Export all batches" "Eksportuj wszystkie serie")
                                        , attribute "data-testid" "qr-export-series", class ("qr-custom-btn min-h-11 rounded-md border px-4 py-2 font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-60 " ++ (if model.darkMode then "border-slate-600 bg-slate-800 text-slate-100 hover:bg-slate-700" else "border-slate-300 bg-white text-slate-800 hover:bg-slate-50"))
                                        ] [ text (tr "Queen series CSV" "Serie matek CSV") ]
                                    , let
                                        data = model.queenRearingData
                                        empty = (List.isEmpty data.breederQueens && List.isEmpty data.starterColonies && List.isEmpty data.finisherColonies && List.isEmpty data.breedingFrames) || model.currentDate == ""
                                        reason = if model.currentDate == "" then tr "Waiting for today's date." "Oczekiwanie na dzisiejszą datę." else tr "No breeding resources available to export." "Brak zasobów hodowlanych do eksportu."
                                      in
                                      button
                                        [ type_ "button", onClick ExportQueenRearingResources, disabled empty
                                        , attribute "aria-disabled" (if empty then "true" else "false"), attribute "aria-describedby" "qr-export-resources-help", title (if empty then reason else tr "Export all breeding resources" "Eksportuj wszystkie zasoby hodowlane")
                                        , attribute "aria-label" (tr "Download breeding resources CSV" "Pobierz CSV z zasobami hodowlanymi")
                                        , attribute "data-testid" "qr-export-resources", class ("qr-custom-btn min-h-11 rounded-md border px-4 py-2 font-medium focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 disabled:cursor-not-allowed disabled:opacity-60 " ++ (if model.darkMode then "border-slate-600 bg-slate-800 text-slate-100 hover:bg-slate-700" else "border-slate-300 bg-white text-slate-800 hover:bg-slate-50"))
                                        ] [ text (tr "Breeding resources CSV" "Zasoby hodowlane CSV") ]
                                    ]
                                ]

                        QRSubViewList ->
                            div []
                            [ section (tr "New batch" "Nowa seria")
                                [ actionButton (tr "Create planned batch" "Utwórz zaplanowaną serię") CreatePlannedRearingBatch ]
                            , section (tr "Batches" "Serie hodowlane")
                                [ if List.isEmpty model.queenRearingData.rearingBatches then
                                    p [ attribute "data-testid" "qr-batches-empty" ] [ text (tr "No batches yet." "Brak serii.") ]

                                  else
                                    div []
                                        [ div
                                            [ class "flex flex-wrap items-center gap-3 mb-4"
                                            , attribute "data-testid" "qr-batches-filter-bar"
                                            ]
                                            [ div [ class "flex-1 min-w-[200px]" ]
                                                [ Html.input
                                                    [ type_ "text"
                                                    , value model.queenRearingBatchSearch
                                                    , onInput SetQueenRearingBatchSearch
                                                    , placeholder (tr "Search series or hive number…" "Szukaj po numerze serii lub ula…")
                                                    , attribute "aria-label" (tr "Search series by number or breeder queen hive" "Szukaj serii po numerze lub ulu matki")
                                                    , attribute "data-testid" "qr-batches-search-input"
                                                    , style "width" "100%"
                                                    , style "padding" "8px 12px"
                                                    , style "font-size" "14px"
                                                    , style "background" inputBg
                                                    , style "color" inputColor
                                                    , style "border" inputBorder
                                                    , style "border-radius" "6px"
                                                    , style "box-sizing" "border-box"
                                                    ]
                                                    []
                                                ]
                                            , div [ class "flex items-center gap-2" ]
                                                [ label
                                                    [ class "text-sm font-medium"
                                                    , style "color" inputColor
                                                    ]
                                                    [ text (tr "Status:" "Status:") ]
                                                , select
                                                    [ value model.queenRearingBatchStatusFilter
                                                    , onInput SetQueenRearingBatchStatusFilter
                                                    , attribute "aria-label" (tr "Filter by status" "Filtruj według statusu")
                                                    , attribute "data-testid" "qr-batches-status-filter"
                                                    , style "padding" "8px 12px"
                                                    , style "font-size" "14px"
                                                    , style "background" inputBg
                                                    , style "color" inputColor
                                                    , style "border" inputBorder
                                                    , style "border-radius" "6px"
                                                    , style "cursor" "pointer"
                                                    ]
                                                    [ option [ value "all" ] [ text (tr "All" "Wszystkie") ]
                                                    , option [ value "ZAPLANOWANA" ] [ text (tr "Planned" "Zaplanowana") ]
                                                    , option [ value "W_STARTERZE" ] [ text (tr "In starter" "W starterze") ]
                                                    , option [ value "W_FINISHERZE" ] [ text (tr "In finisher" "W finisherze") ]
                                                    , option [ value "W_CIEPLARCE" ] [ text (tr "In incubator" "W inkubatorze") ]
                                                    , option [ value "ZAKONCZONA" ] [ text (tr "Completed" "Zakończona") ]
                                                    ]
                                                , button
                                                    [ type_ "button"
                                                    , onClick ResetQueenRearingBatchFilters
                                                    , attribute "aria-label" (tr "Reset filters" "Resetuj filtry")
                                                    , attribute "data-testid" "qr-batches-reset-btn"
                                                    , class "qr-custom-btn px-3 py-2 text-sm font-medium rounded-md transition-colors cursor-pointer"
                                                    , style "background" (if model.darkMode then "#334155" else "#f1f5f9")
                                                    , style "color" (if model.darkMode then "#e2e8f0" else "#334155")
                                                    , style "border" (if model.darkMode then "1px solid #475569" else "1px solid #cbd5e1")
                                                    ]
                                                    [ text (tr "Reset filters" "Resetuj filtry") ]
                                                ]
                                            ]
                                        , if List.isEmpty filteredBatches then
                                            div
                                                [ attribute "data-testid" "qr-batches-no-results"
                                                , class "p-8 text-center rounded-xl border border-dashed my-4"
                                                , style "border-color" (if model.darkMode then "#475569" else "#cbd5e1")
                                                , style "background" (if model.darkMode then "rgba(30, 41, 59, 0.4)" else "#f8fafc")
                                                ]
                                                [ p
                                                    [ class "text-base font-medium mb-3"
                                                    , style "color" (if model.darkMode then "#cbd5e1" else "#475569")
                                                    ]
                                                    [ text (tr "No batches match the search criteria." "Brak serii spełniających kryteria.") ]
                                                , button
                                                    [ type_ "button"
                                                    , onClick ResetQueenRearingBatchFilters
                                                    , attribute "data-testid" "qr-batches-no-results-reset"
                                                    , class "qr-custom-btn px-4 py-2 text-sm font-medium rounded-md transition-colors cursor-pointer bg-blue-600 hover:bg-blue-700 text-white"
                                                    ]
                                                    [ text (tr "Clear filters" "Wyczyść filtry") ]
                                                ]

                                          else
                                            div [] (List.map batchView filteredBatches)
                                        ]
                                ]
                            ]
                    ]
        , case model.combinePopup of
            Just popup ->
                case List.filter (\b -> b.id == popup.sourceBatchId) model.queenRearingData.rearingBatches |> List.head of
                    Just sourceBatch ->
                        let
                            targets =
                                Domain.eligibleCombineTargets sourceBatch model.queenRearingData.rearingBatches

                            batchStatusLabel status =
                                case status of
                                    Domain.Planned -> tr "Planned" "Zaplanowana"
                                    Domain.InStarter -> tr "In starter" "W starterze"
                                    Domain.InFinisher -> tr "In finisher" "W finisherze"
                                    Domain.InIncubator -> tr "In incubator" "W inkubatorze"
                                    Domain.Completed -> tr "Completed" "Zakończona"

                            selectedTarget =
                                popup.selectedTargetId
                                    |> Maybe.andThen (\tid -> List.filter (\tBatch -> tBatch.id == tid) targets |> List.head)

                            parsedAcceptedCount =
                                String.toInt (String.trim popup.acceptedCountInput)

                            acceptedCountIsValid =
                                case parsedAcceptedCount of
                                    Just value ->
                                        Domain.validAcceptedCount sourceBatch.graftCount value

                                    Nothing ->
                                        False

                            previewAcceptedCount =
                                case ( selectedTarget, parsedAcceptedCount ) of
                                    ( Just target, Just value ) ->
                                        Domain.calculateCombinedAcceptedCount target value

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
                                            , style "border" (if isSelected then "2px solid #047857" else inputBorder)
                                            , style "background" (if isSelected then (if model.darkMode then "#064e3b" else "#ecfdf5") else inputBg)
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


batchTimeline : Bool -> String -> QueenRearing.RepeatingBatch -> String -> String -> String -> String -> Html Msg
batchTimeline english today batch graftDate starterDate finisherDate emergenceDate =
    let
        tr en pl = if english then en else pl
        graftDay = dateOrdinal graftDate
        starterDay = dateOrdinal starterDate
        finisherDay = dateOrdinal finisherDate
        emergenceDay = dateOrdinal emergenceDate
        todayDay = dateOrdinal today
        valid = graftDay >= 0 && starterDay >= graftDay && finisherDay >= starterDay && emergenceDay >= finisherDay
        spanDays = Basics.max 1 (emergenceDay - graftDay + 2)
        pct day = clamp 0 100 (toFloat (day - graftDay) / toFloat spanDays * 100)
        graftPct = pct graftDay
        starterPct = pct starterDay
        finisherPct = pct finisherDay
        emergencePct = pct emergenceDay
        usesIncubator = batch.status == Domain.InIncubator || (batch.status == Domain.Completed && batch.incubatorBar /= Nothing)
        segment left width color label =
            div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat left ++ "%"), style "width" (String.fromFloat (Basics.max 0 width) ++ "%"), style "height" "100%", style "background" color, title label ] []
    in
    if not valid then
        text ""
    else
        div [ attribute "data-testid" ("qr-timeline-" ++ batch.id), style "margin" "10px 0", style "font-size" "12px" ]
            [ div [ style "font-weight" "bold", style "margin-bottom" "4px" ] [ text (tr "Batch timeline" "Oś czasu serii") ]
            , div [ style "position" "relative", style "height" "16px", style "background" "#e0e0e0", style "border-radius" "8px", style "overflow" "hidden" ]
                ([ segment graftPct (starterPct - graftPct) "#f7dc6f" (tr "Starter" "Starter")
                 , segment starterPct (finisherPct - starterPct) "#d4ac0d" (tr "Finisher" "Finisher")
                 , segment finisherPct (emergencePct - finisherPct) (if usesIncubator then "#27ae60" else "#82c8a5") (if usesIncubator then tr "Incubation" "Inkubacja" else tr "Finisher" "Finisher")
                 , if batch.status == Domain.Completed && Maybe.withDefault 0 batch.emergedCount > 0 || (todayDay >= emergenceDay && todayDay >= 0) then segment emergencePct (100 - emergencePct) "#e74c3c" (tr "Emerged" "Wygryzione") else text ""
                 ] ++ (if todayDay >= graftDay && todayDay <= emergenceDay then
                    [ div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat (pct todayDay) ++ "%"), style "width" "3px", style "height" "100%", style "background" "#3498db", style "z-index" "2", title (tr "Today" "Dzisiaj") ] [] ]
                    else []))
            , div [ style "display" "flex", style "justify-content" "space-between", style "font-size" "10px" ]
                [ span [] [ text (tr "Grafting " "Przekładanie " ++ graftDate) ]
                , span [] [ text (tr "Starter " "Starter " ++ starterDate) ]
                , span [] [ text ((if usesIncubator then tr "Incubator " "Inkubator " else tr "Finisher " "Finisher ") ++ finisherDate) ]
                , span [] [ text (tr "Emergence " "Wygryzienie " ++ emergenceDate) ]
                ]
            ]


dateOrdinal : String -> Int
dateOrdinal date =
    case String.split "-" (String.left 10 date) |> List.filterMap String.toInt of
        [ year, month, day ] ->
            let
                years = year - 1
                leapYears = years // 4 - years // 100 + years // 400
                monthDays = List.take (Basics.max 0 (month - 1)) [ 31, if modBy 400 year == 0 || (modBy 4 year == 0 && modBy 100 year /= 0) then 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ] |> List.sum
            in
            years * 365 + leapYears + monthDays + day - 1
        _ ->
            -1


remainingText : Int -> String
remainingText milliseconds =
    let
        hour = 60 * 60 * 1000
        day = 24 * hour
    in
    if milliseconds < day then
        String.fromInt ((milliseconds + hour - 1) // hour) ++ " h"

    else
        String.fromInt ((milliseconds + day - 1) // day) ++ " d"
