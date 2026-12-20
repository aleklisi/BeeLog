module Views.BreedingEvaluationForm exposing (breedingEvaluationFormView)

import Dict
import Hive.BreedingEvaluation as Breeding
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Ui.Components as Ui


breedingEvaluationFormView : HiveDetailTranslations -> Model -> String -> Hive -> User -> Html Msg
breedingEvaluationFormView t model apiaryId hive user =
    let
        formValue key =
            Dict.get key model.hiveDetail.breedingEvaluationForm |> Maybe.withDefault ""

        errorView key =
            case Dict.get key model.hiveDetail.breedingEvaluationErrors of
                Just message ->
                    p [ style "color" "#dc2626", style "margin" "2px 0 0 0", style "font-size" "13px", attribute "role" "alert", attribute "data-testid" ("breeding-evaluation-error-" ++ key) ] [ text (t.localize message) ]

                Nothing ->
                    text ""

        scaleHint lowPl lowEn highPl highEn =
            p [ style "margin" "2px 0 0 0", style "font-size" "12px", style "opacity" "0.85" ]
                [ text
                    (if t.isEnglish then
                        "1 = " ++ lowEn ++ ", 10 = " ++ highEn

                     else
                        "1 = " ++ lowPl ++ ", 10 = " ++ highPl
                    )
                ]

        optionView current option =
            Html.option
                [ value option.value
                , selected (current == option.value)
                ]
                [ text
                    (if t.isEnglish then
                        option.labelEn

                     else
                        option.labelPl
                    )
                ]

        controlFor question =
            let
                current =
                    formValue question.key

                testId =
                    "breeding-evaluation-" ++ question.key
            in
            case question.kind of
                Breeding.IntKind ->
                    input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "1", value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ] []

                Breeding.PercentKind ->
                    input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.max "100", Html.Attributes.step "1", value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ] []

                Breeding.DecimalKind ->
                    input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "any", value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ] []

                Breeding.ScaleKind ->
                    div []
                        [ select [ class Ui.selectClass, value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ]
                            (List.map (\n -> Html.option [ value (String.fromInt n), selected (current == String.fromInt n) ] [ text (String.fromInt n) ]) (List.range 1 10))
                        , scaleHint question.scaleLowPl question.scaleLowEn question.scaleHighPl question.scaleHighEn
                        ]

                Breeding.ChoiceKind ->
                    select [ class Ui.selectClass, value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ]
                        (List.map (optionView current) question.options)

                Breeding.YesNoKind ->
                    select [ class Ui.selectClass, value current, onInput (BreedingEvaluationInput question.key), attribute "data-testid" testId ]
                        (List.map (optionView current) question.options)

                Breeding.HoneyKind ->
                    text ""

                Breeding.DiseasesKind ->
                    text ""

        honeyRowView index flow =
            div [ class "flex flex-wrap items-end gap-2", attribute "data-testid" ("breeding-evaluation-Q17-row-" ++ String.fromInt index) ]
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Pożytek")
                    , input [ class Ui.inputClass, type_ "text", value flow.name, onInput (UpdateBreedingHoneyFlow index "name"), attribute "data-testid" ("breeding-evaluation-Q17-name-" ++ String.fromInt index) ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Masa (kg)")
                    , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "any", value flow.kg, onInput (UpdateBreedingHoneyFlow index "kg"), attribute "data-testid" ("breeding-evaluation-Q17-kg-" ++ String.fromInt index) ] []
                    ]
                , Ui.compactButton Ui.Destructive
                    [ onClick (RemoveBreedingHoneyFlow index)
                    , attribute "data-testid" ("breeding-evaluation-Q17-remove-" ++ String.fromInt index)
                    , attribute "aria-label" (t.localize "Usuń pożytek")
                    ]
                    [ text (t.localize "Usuń") ]
                ]

        honeyView question =
            div [ class "flex flex-col gap-2" ]
                [ span [ class "text-sm font-semibold" ]
                    [ text
                        (if t.isEnglish then
                            question.labelEn

                         else
                            question.labelPl
                        )
                    ]
                , div [ class "flex flex-col gap-2" ]
                    (List.indexedMap honeyRowView model.hiveDetail.breedingEvaluationHoneyFlows)
                , div [ class "flex flex-wrap items-center gap-2" ]
                    [ Ui.compactButton Ui.Secondary
                        [ onClick AddBreedingHoneyFlow, attribute "data-testid" "breeding-evaluation-Q17-add" ]
                        [ text (t.localize "Dodaj pożytek") ]
                    , span [ attribute "data-testid" "breeding-evaluation-Q17-total" ]
                        [ text (t.localize "Łącznie:" ++ " " ++ Breeding.formatNumber (Breeding.honeyTotal model.hiveDetail.breedingEvaluationHoneyFlows) ++ " kg") ]
                    ]
                , errorView "Q17"
                ]

        selectedDiseases =
            formValue "Q20"
                |> String.split ","
                |> List.map String.trim
                |> List.filter (\value -> value /= "")

        diseasesView question =
            div [ class "flex flex-col gap-2" ]
                ([ span [ class "text-sm font-semibold" ]
                    [ text
                        (if t.isEnglish then
                            question.labelEn

                         else
                            question.labelPl
                        )
                    ]
                 ]
                    ++ (Breeding.diseaseOptions
                            |> List.indexedMap
                                (\index option ->
                                    label [ class "flex min-h-11 items-center gap-2 text-sm" ]
                                        [ input
                                            [ type_ "checkbox"
                                            , checked (List.member option.value selectedDiseases)
                                            , onCheck (ToggleBreedingDisease option.value)
                                            , attribute "data-testid" ("breeding-evaluation-Q20-" ++ String.fromInt (index + 1))
                                            ]
                                            []
                                        , text
                                            (if t.isEnglish then
                                                option.labelEn

                                             else
                                                option.labelPl
                                            )
                                        ]
                                )
                       )
                    ++ (if List.member "Inne" selectedDiseases then
                            [ label [ class "flex flex-col gap-1 text-sm" ]
                                [ text (t.localize "Inne objawy")
                                , input [ class Ui.inputClass, type_ "text", value (formValue "Q20I"), onInput (BreedingEvaluationInput "Q20I"), attribute "data-testid" "breeding-evaluation-Q20I" ] []
                                ]
                            ]

                        else
                            []
                       )
                    ++ [ errorView "Q20" ]
                )

        fieldView question =
            if question.kind == Breeding.HoneyKind then
                honeyView question

            else if question.kind == Breeding.DiseasesKind then
                diseasesView question

            else
                label [ class "flex flex-col gap-1 text-sm" ]
                    ([ text
                        (if t.isEnglish then
                            question.labelEn

                         else
                            question.labelPl
                        )
                     , controlFor question
                     ]
                        ++ [ errorView question.key ]
                    )

        sectionView section =
            div [ class "flex flex-col gap-3" ]
                [ h4 [ style "margin" "6px 0 0 0" ]
                    [ text
                        (String.fromInt section.index
                            ++ ". "
                            ++ (if t.isEnglish then
                                    section.labelEn

                                else
                                    section.labelPl
                               )
                        )
                    ]
                , div [ class "grid gap-3" ]
                    (Breeding.questions
                        |> List.filter (\question -> question.sectionIndex == section.index)
                        |> List.map fieldView
                    )
                ]

        overallCurrent =
            formValue "OCENA"
    in
    div [ class "flex flex-col gap-4", attribute "data-testid" "breeding-evaluation-form" ]
        [ div [ class "grid gap-3" ]
            [ label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Data przeglądu")
                , input
                    [ class Ui.inputClass
                    , type_ "date"
                    , value
                        (if formValue "DATA" == "" then
                            model.shell.currentDate

                         else
                            formValue "DATA"
                        )
                    , onInput (BreedingEvaluationInput "DATA")
                    , attribute "data-testid" "breeding-evaluation-date"
                    ]
                    []
                , errorView "DATA"
                ]
            , label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Ocena ogólna (1–10)")
                , select [ class Ui.selectClass, value overallCurrent, onInput (BreedingEvaluationInput "OCENA"), attribute "data-testid" "breeding-evaluation-score" ]
                    (List.map (\n -> Html.option [ value (String.fromInt n), selected (overallCurrent == String.fromInt n) ] [ text (String.fromInt n) ]) (List.range 1 10))
                , scaleHint "bardzo słaba" "very poor" "bardzo dobra" "very good"
                , errorView "OCENA"
                ]
            , label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Rekomendacja")
                , select [ class Ui.selectClass, value (formValue "REKOMENDACJA"), onInput (BreedingEvaluationInput "REKOMENDACJA"), attribute "data-testid" "breeding-evaluation-recommendation" ]
                    (List.map (optionView (formValue "REKOMENDACJA")) Breeding.recommendationOptions)
                ]
            ]
        , div [ class "flex flex-col gap-4" ] (List.map sectionView Breeding.sections)
        , label [ class "flex flex-col gap-1 text-sm" ]
            [ text (t.localize "Dodatkowe uwagi")
            , textarea [ class Ui.textareaClass, rows 3, value (formValue "UWAGI"), onInput (BreedingEvaluationInput "UWAGI"), attribute "data-testid" "breeding-evaluation-notes" ] []
            ]
        , div [ class "ui-action-group" ]
            [ Ui.actionButton Ui.Save
                [ onClick (SaveBreedingEvaluation apiaryId hive.id user.uid user.email)
                , disabled model.hiveDetail.breedingEvaluationSaving
                , attribute "data-testid" "breeding-evaluation-save"
                ]
                [ text (t.localize "Zapisz przegląd") ]
            , Ui.actionButton Ui.Secondary
                [ onClick (OpenBreedingExport "hive" apiaryId hive.id hive.name "hive-evaluation-export")
                , attribute "data-testid" "hive-evaluation-export"
                ]
                [ text (t.localize "Eksportuj dane z oceny") ]
            ]
        ]
