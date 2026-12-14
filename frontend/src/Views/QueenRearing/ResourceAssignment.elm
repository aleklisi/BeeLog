module Views.QueenRearing.ResourceAssignment exposing (resourceAssignmentSectionView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Dates as Dates
import QueenRearing.Occupancy as Occupancy
import QueenRearing.Schedule as Schedule
import String
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Views.QueenRearing.Shared as Shared


resourceAssignmentSectionView : CommonTranslations -> Model -> QueenRearing.RepeatingBatch -> Html Msg
resourceAssignmentSectionView t model batch =
    let
        tr =
            Shared.tr t

        formValue =
            Shared.formValue model

        fieldStyles =
            Shared.fieldStyles model

        input =
            Shared.input model

        selectFieldWithDefault =
            Shared.selectFieldWithDefault model
        breedingFrameLabel = Shared.breedingFrameLabel t
    in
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
            if batch.status == Schedule.Planned then
                let
                    assignGraft =
                        formValue assignGraftedAtKey

                    formGraft =
                        formValue "graftedAt"
                in
                if Dates.isValidDateStr (String.left 10 (String.trim assignGraft)) then
                    String.left 10 (String.trim assignGraft)

                else if Dates.isValidDateStr (String.left 10 (String.trim formGraft)) then
                    String.left 10 (String.trim formGraft)

                else
                    String.left 10 (String.trim batch.graftedAt)

            else
                String.left 10 (String.trim batch.graftedAt)

        hasValidGraft =
            Dates.isValidDateStr effectiveGraftDate

        assignTransferDate =
            if hasValidGraft then
                Schedule.resolveMilestoneDate batch.starterTransferAt batch.starterDurationDays effectiveGraftDate

            else
                ""

        assignIsolationDate =
            if hasValidGraft then
                Schedule.resolveMilestoneDate batch.isolationAt batch.isolationDay effectiveGraftDate

            else
                ""

        assignStarterPeriod =
            { startDate = effectiveGraftDate, endDate = assignTransferDate }

        assignFinisherPeriod =
            { startDate = assignTransferDate, endDate = assignIsolationDate }

        starterCheck =
            if selectedStarterId /= "" && hasValidGraft then
                Occupancy.checkColonyAssignment selectedStarterId True (Just batch.id) assignStarterPeriod model.queenRearingData.rearingBatches

            else
                { conflicts = [], handovers = [] }

        finisherCheck =
            if selectedFinisherId /= "" && hasValidGraft then
                Occupancy.checkColonyAssignment selectedFinisherId False (Just batch.id) assignFinisherPeriod model.queenRearingData.rearingBatches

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
        , if batch.status == Schedule.Planned then
            label [ class "block text-xs mb-2" ]
                [ text (tr "Planned graft date" "Planowana data przekładania")
                , Html.input ([ type_ "date", value effectiveGraftDate, onInput (QueenRearingInput assignGraftedAtKey), attribute "data-testid" ("qr-assign-graftedAt-" ++ batch.id) ] ++ fieldStyles) []
                ]

          else
            text ""
        , label [ class "block text-xs mb-1" ]
            [ text (tr "Assigned starter" "Przypisany starter")
            , selectFieldWithDefault assignStarterKey
                (Maybe.withDefault "" batch.starterColonyId)
                ("qr-assign-starter-" ++ batch.id)
                (option [ value "" ] [ text (tr "None / Unassigned" "Brak / Nieprzypisany") ]
                    :: List.map (\colony -> option [ value colony.id ] [ text (colonyLabel colony) ]) model.queenRearingData.starterColonies
                )
            ]
        , label [ class "block text-xs mb-1" ]
            [ text (tr "Assigned finisher" "Przypisany finisher")
            , selectFieldWithDefault assignFinisherKey
                (Maybe.withDefault "" batch.finisherColonyId)
                ("qr-assign-finisher-" ++ batch.id)
                (option [ value "" ] [ text (tr "None / Unassigned" "Brak / Nieprzypisany") ]
                    :: List.map (\colony -> option [ value colony.id ] [ text (colonyLabel colony) ]) model.queenRearingData.finisherColonies
                )
            ]
        , label [ class "block text-xs mb-1" ]
            [ text (tr "Assigned breeding frame" "Przypisana ramka hodowlana")
            , selectFieldWithDefault assignBreedingFrameKey
                (Maybe.withDefault "" batch.breedingFrameId)
                ("qr-assign-frame-" ++ batch.id)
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
