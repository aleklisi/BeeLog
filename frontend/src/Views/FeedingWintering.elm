module Views.FeedingWintering exposing (feedingWinteringTabView)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Feeding.Record as Feeding
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui


feedingWinteringTabView : HiveDetailTranslations -> Model -> Hive -> String -> String -> Html Msg
feedingWinteringTabView t model hive actualApiaryId headingColor =
    let
        hiveNotes =
            Dict.get hive.id model.data.notesByHive |> Maybe.withDefault []

        feedingNotes =
            hiveNotes |> List.filterMap (\note -> Feeding.parseFeedingNote note.text)

        winteringNotes =
            hiveNotes |> List.filterMap (\note -> Feeding.parseWinteringNote note.text)

        feedingTotal =
            Feeding.feedingTotals
                (Feeding.effectiveFeedingSeason model.commercialHive.feedingSeason model.shell.currentDate)
                ""
                ""
                feedingNotes

        latestWintering =
            winteringNotes |> List.sortBy .date |> List.reverse |> List.head

        feedingInput =
            Feeding.FeedingFormInput model.commercialHive.feedingFormDate
                model.commercialHive.feedingFormType
                model.commercialHive.feedingFormAmount
                model.commercialHive.feedingFormUnit
                model.commercialHive.feedingFormNote

        winteringInput =
            Feeding.WinteringFormInput model.commercialHive.feedingWinteringFormDate
                ""
                model.commercialHive.feedingWinteringStatus
                model.commercialHive.feedingWinteringStrength
                model.commercialHive.feedingWinteringCleansingFlightDate
                model.commercialHive.feedingWinteringLossReason
                model.commercialHive.feedingWinteringNote

        feedingFormError =
            model.commercialHive.feedingFormError

        winteringFormError =
            model.commercialHive.feedingWinteringFormError

        inputBg =
            if model.shell.darkMode then
                "#2d2d2d"

            else
                "#ffffff"

        inputColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333333"

        inputBorder =
            if model.shell.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        field labelText =
            label [ class "ui-label", style "display" "block", style "margin-bottom" "4px" ] [ text labelText ]

        inputAttributes extra =
            [ class Ui.inputClass
            , style "width" "100%"
            , style "box-sizing" "border-box"
            , style "padding" "8px"
            , style "margin-bottom" "8px"
            , style "background" inputBg
            , style "color" inputColor
            , style "border" inputBorder
            , style "border-radius" "6px"
            ] ++ extra

        feedingOptions =
            [ "Syrop 3:2", "Syrop 1:1", "Inwert", "Ciasto", "Inny" ]

        winteringStatusOptions =
            [ ( "przygotowanie", "Przygotowanie" ), ( "obserwowana", "Obserwowana" ), ( "przezimowala", "Przezimowała" ), ( "strata_zimowa", "Strata zimowa" ) ]

        lossOptions =
            [ ( "", "—" ), ( "głód", "Głód" ), ( "mróz", "Mróz" ), ( "chore pszczoły", "Chore pszczoły" ), ( "inny", "Inny" ) ]

        feedingHistory =
            feedingNotes |> List.sortBy .date |> List.reverse

        winteringHistory =
            winteringNotes |> List.sortBy .date |> List.reverse

        lossHint =
            latestWintering
                |> Maybe.map .status
                |> Maybe.withDefault ""
                |> (\status -> status == "strata_zimowa")
    in
    div [ attribute "data-testid" "hive-feeding-wintering-tab", style "display" "flex", style "flex-direction" "column", style "gap" "18px" ]
        [ h3 [ style "color" headingColor, style "margin" "0" ] [ text (if t.isEnglish then "Feeding & wintering" else "Karmienie i zimowla") ]
        , p [ style "margin" "0", style "font-size" "14px" ]
            [ text
                (if t.isEnglish then
                    "Record feeding and wintering entries for this hive. Feedings are tagged with “karmienie” and appear in the hive history; wintering entries are stored as structured notes."
                 else
                    "Zapisz karmienia i zimowla dla tego ula. Karmienia dostają tag „karmienie” i pojawiają się w historii ula; zimowla zapisywane jest jako strukturalna notatka."
                )
            ]

        , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "12px" ]
            [ div [ style "flex" "1 1 170px" ]
                [ field (if t.isEnglish then "Date" else "Data")
                , input (inputAttributes [ type_ "date", value model.commercialHive.feedingFormDate, onInput UpdateFeedingFormDate, attribute "max" model.shell.currentDate, attribute "data-testid" "feeding-form-date" ]) []
                ]
            , div [ style "flex" "1 1 170px" ]
                [ field (if t.isEnglish then "Feeding type" else "Rodzaj karmienia")
                , select (inputAttributes [ value model.commercialHive.feedingFormType, onInput UpdateFeedingFormType, attribute "data-testid" "feeding-form-type" ])
    (List.map (\ val -> option [ Html.Attributes.value val ] [ text val ]) feedingOptions)
                ]
            , div [ style "flex" "1 1 120px" ]
                [ field (if t.isEnglish then "Amount" else "Ilość")
                , input (inputAttributes [ type_ "number", step "0.1", Html.Attributes.min "0", value model.commercialHive.feedingFormAmount, onInput UpdateFeedingFormAmount, attribute "data-testid" "feeding-form-amount" ]) []
                ]
            , div [ style "flex" "0 0 110px" ]
                [ field (if t.isEnglish then "Unit" else "Jednostka")
                , select (inputAttributes [ value model.commercialHive.feedingFormUnit, onInput UpdateFeedingFormUnit, attribute "data-testid" "feeding-form-unit" ])
    [ option [ Html.Attributes.value "l", selected (model.commercialHive.feedingFormUnit == "l") ] [ text (if t.isEnglish then "liters (l)" else "l") ]
    , option [ Html.Attributes.value "kg", selected (model.commercialHive.feedingFormUnit == "kg") ] [ text (if t.isEnglish then "kg" else "kg") ]
    ]
                ]
            , div [ style "flex" "1 1 260px" ]
                [ field (if t.isEnglish then "Note" else "Uwagi")
                , textarea (inputAttributes [ value model.commercialHive.feedingFormNote, onInput UpdateFeedingFormNote, rows 2, attribute "data-testid" "feeding-form-note" ]) []
                ]
            , div [ style "display" "flex", style "align-items" "flex-end", style "gap" "8px", style "flex-wrap" "wrap" ]
                [ Ui.actionButton Ui.Save
                    [ onClick (SubmitFeedingEntry actualApiaryId hive.id feedingInput)
                    , attribute "data-testid" "feeding-form-save"
                    , style "margin-bottom" "8px"
                    ]
                    [ text (if t.isEnglish then "Save feeding" else "Zapisz karmienie") ]
                ]
            ]
        , case feedingFormError of
            Just err ->
                div [ attribute "data-testid" "feeding-form-error", style "color" "#dc2626", style "font-size" "14px", attribute "role" "alert" ] [ text err ]

            Nothing ->
                text ""

        , div [ style "max-width" "180px" ]
            [ field (if t.isEnglish then "Feeding season" else "Sezon karmienia")
            , input (inputAttributes
                [ type_ "number"
                , value (Feeding.effectiveFeedingSeason model.commercialHive.feedingSeason model.shell.currentDate)
                , onInput SetFeedingSeason
                , attribute "data-testid" "hive-feeding-season"
                ]
              ) []
            ]

        , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px" ]
            [ div [ attribute "data-testid" "feeding-total-liters" ] [ statBlock (if t.isEnglish then "Feeding (l)" else "Karmienie (l)") (Feeding.formatNumber feedingTotal.totalLiters) ]
            , statBlock (if t.isEnglish then "Feeding (kg)" else "Karmienie (kg)") (Feeding.formatNumber feedingTotal.totalKg)
            , statBlock (if t.isEnglish then "Feeding events" else "Liczba karmień") (String.fromInt feedingTotal.count)
            ]

        , h4 [ style "color" headingColor, style "margin" "0" ] [ text (if t.isEnglish then "Feeding history" else "Historia karmień") ]
        , if List.isEmpty feedingHistory then
            p [ style "margin" "0", style "font-size" "14px" ] [ text (if t.isEnglish then "No feeding entries yet." else "Brak zapisanych karmień.") ]

          else
            ul [ style "margin" "0", style "padding-left" "18px", style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
                (List.map
                    (\record ->
                        li []
                            [ text (record.date ++ " — " ++ record.feedType ++ ": " ++ Feeding.formatNumber record.amount ++ " " ++ record.unit)
                            , if String.isEmpty record.note then text "" else text (" — " ++ record.note)
                            ]
                    )
                    feedingHistory
                )

        , h4 [ style "color" headingColor, style "margin" "0" ] [ text (if t.isEnglish then "Wintering" else "Zimowla") ]
        , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "12px" ]
            [ div [ style "flex" "1 1 170px" ]
                [ field (if t.isEnglish then "Date" else "Data")
                , input (inputAttributes [ type_ "date", value model.commercialHive.feedingWinteringFormDate, onInput UpdateWinteringFormDate, attribute "max" model.shell.currentDate, attribute "data-testid" "wintering-form-date" ]) []
                ]
            , div [ style "flex" "1 1 190px" ]
                [ field (if t.isEnglish then "Status" else "Status")
                , select (inputAttributes [ value model.commercialHive.feedingWinteringStatus, onInput UpdateWinteringFormStatus, attribute "data-testid" "wintering-form-status" ])
    (List.map (\ ( val, lbl ) -> option [ Html.Attributes.value val, selected (model.commercialHive.feedingWinteringStatus == val) ] [ text lbl ]) winteringStatusOptions)
                ]
            , div [ style "flex" "0 0 110px" ]
                [ field (if t.isEnglish then "Strength 1-5" else "Siła 1-5")
                , input (inputAttributes [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "5", value model.commercialHive.feedingWinteringStrength, onInput UpdateWinteringFormStrength, attribute "data-testid" "wintering-form-strength" ]) []
                ]
            , div [ style "flex" "1 1 170px" ]
                [ field (if t.isEnglish then "Cleansing flight date" else "Data oblotu")
                , input (inputAttributes [ type_ "date", value model.commercialHive.feedingWinteringCleansingFlightDate, onInput UpdateWinteringFormCleansingFlightDate, attribute "data-testid" "wintering-form-oblot" ]) []
                ]
            , div [ style "flex" "1 1 190px" ]
                [ field (if t.isEnglish then "Loss reason" else "Przyczyna straty")
                , select (inputAttributes [ value model.commercialHive.feedingWinteringLossReason, onInput UpdateWinteringFormLossReason, attribute "data-testid" "wintering-form-przyczyna" ])
    (List.map (\ ( val, lbl ) -> option [ Html.Attributes.value val, selected (model.commercialHive.feedingWinteringLossReason == val) ] [ text lbl ]) lossOptions)
                ]
            , div [ style "flex" "1 1 260px" ]
                [ field (if t.isEnglish then "Note" else "Uwagi")
                , textarea (inputAttributes [ value model.commercialHive.feedingWinteringNote, onInput UpdateWinteringFormNote, rows 2, attribute "data-testid" "wintering-form-note" ]) []
                ]
            , div [ style "display" "flex", style "align-items" "flex-end" ]
                [ Ui.actionButton Ui.Save
                    [ onClick (SubmitWinteringEntry actualApiaryId hive.id winteringInput)
                    , attribute "data-testid" "wintering-form-save"
                    , style "margin-bottom" "8px"
                    ]
                    [ text (if t.isEnglish then "Save wintering" else "Zapisz zimowla") ]
                ]
            ]
        , case winteringFormError of
            Just err ->
                div [ attribute "data-testid" "wintering-form-error", style "color" "#dc2626", style "font-size" "14px", attribute "role" "alert" ] [ text err ]

            Nothing ->
                text ""

        , if lossHint then
            div [ attribute "data-testid" "wintering-loss-hint", style "padding" "10px 12px", style "border-radius" "6px", style "background" (if model.shell.darkMode then "#3b2f14" else "#fef3c7"), style "color" (if model.shell.darkMode then "#fde68a" else "#78350f"), style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "align-items" "center" ]
                [ text (if t.isEnglish then "Latest wintering status is winter loss. You can mark this hive as inactive." else "Ostatni status zimowli to strata zimowa. Możesz oznaczyć ul jako nieaktywny.")
                , Ui.actionButton Ui.Secondary
                    [ onClick (MarkHiveInactive actualApiaryId hive.id)
                    , attribute "data-testid" "mark-hive-inactive"
                    ]
                    [ text (if t.isEnglish then "Mark hive inactive" else "Oznacz ul jako nieaktywny") ]
                ]

          else
            text ""

        , h4 [ style "color" headingColor, style "margin" "0" ] [ text (if t.isEnglish then "Wintering history" else "Historia zimowań") ]
        , if List.isEmpty winteringHistory then
            p [ style "margin" "0", style "font-size" "14px" ] [ text (if t.isEnglish then "No wintering entries yet." else "Brak zapisanych zimowań.") ]

          else
            ul [ style "margin" "0", style "padding-left" "18px", style "display" "flex", style "flex-direction" "column", style "gap" "4px" ]
                (List.map
                    (\record ->
                        li []
                            [ text (record.date ++ " — " ++ Feeding.statusLabel t.isEnglish record.status)
                            , if record.strength /= Nothing then text (" (siła " ++ String.fromInt (Maybe.withDefault 0 record.strength) ++ ")") else text ""
                            , if record.cleansingFlightDate /= Nothing then text (" — oblot: " ++ Maybe.withDefault "" record.cleansingFlightDate) else text ""
                            , if record.lossReason /= Nothing then text (" — przyczyna: " ++ Maybe.withDefault "" record.lossReason) else text ""
                            , if String.isEmpty record.note then text "" else text (" — " ++ record.note)
                            ]
                    )
                    winteringHistory
                )
        ]


statBlock : String -> String -> Html msg
statBlock labelText value =
    div [ style "flex" "1 1 140px", style "padding" "10px 12px", style "border-radius" "6px", style "border" "1px solid #ccc", style "background" "#f8fafc" ]
        [ div [ style "font-size" "12px", style "color" "#555" ] [ text labelText ]
        , div [ style "font-size" "20px", style "font-weight" "700" ] [ text value ]
        ]
