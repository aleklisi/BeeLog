module Views.VarroaPanel exposing (varroaMonitoringPanel)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui
import Views.HiveNotes as HiveNotes
import Varroa.Measurement as VarroaMeasurement
import Varroa.Treatment as VarroaTreatment
import Varroa.TreatmentForm as VarroaTreatmentForm


varroaMonitoringPanel : HiveDetailTranslations -> Model -> Hive -> String -> String -> Html Msg
varroaMonitoringPanel t model hive apiaryId method =
    let
        powderDate =
            if String.trim model.commercialHive.varroaFormInsertionDate == "" then
                model.shell.currentDate

            else
                model.commercialHive.varroaFormInsertionDate

        normalizedMethod =
            if method == "na100pszczol" then
                "na100pszczol"

            else
                "osyp"

        methodSelector =
            label [ class "flex flex-col gap-1 text-sm font-semibold" ]
                [ text (t.localize "Metoda oceny porażenia warrozą rodziny")
                , select [ class Ui.selectClass, value normalizedMethod, onInput (SetApiaryVarroaMethod apiaryId), attribute "data-testid" "hive-varroa-method", attribute "aria-label" (t.localize "Metoda oceny porażenia warrozą rodziny") ]
                    [ option [ value "osyp", selected (normalizedMethod == "osyp") ] [ text (t.localize "Naturalny osyp (szt./dzień)") ]
                    , option [ value "na100pszczol", selected (normalizedMethod == "na100pszczol") ] [ text (t.localize "Test pudrowy (roztocze na 100 pszczół)") ]
                    ]
                , span [ style "font-size" "12px", style "font-weight" "400", style "opacity" "0.85" ] [ text (t.localize "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie.") ]
                ]

        miteCountField =
            label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Liczba roztoczy")
                , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "any", value model.commercialHive.varroaFormMiteCount, onInput UpdateVarroaFormMiteCount, attribute "data-testid" "varroa-mite-count" ] []
                ]

        fields =
            if normalizedMethod == "na100pszczol" then
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data pomiaru")
                    , input [ class Ui.inputClass, type_ "date", value powderDate, onInput UpdateVarroaFormInsertionDate, attribute "data-testid" "varroa-date" ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Liczba pszczół")
                    , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "1", Html.Attributes.step "1", value (String.fromInt model.commercialHive.varroaFormBeeCount), onInput (\value -> UpdateVarroaFormBeeCount (String.toInt value |> Maybe.withDefault 0)), attribute "data-testid" "varroa-bee-count" ] []
                    , span [ style "font-size" "12px", style "opacity" "0.85" ] [ text (t.localize "np. 300 (85 ml) albo 400 (100 ml)") ]
                    ]
                , miteCountField
                ]

            else
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data włożenia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value model.commercialHive.varroaFormInsertionDate, onInput UpdateVarroaFormInsertionDate, attribute "data-testid" "varroa-insertion-date" ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data wyjęcia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value model.commercialHive.varroaFormRemovalDate, onInput UpdateVarroaFormRemovalDate, attribute "data-testid" "varroa-removal-date" ] []
                    ]
                , miteCountField
                ]

        unitSuffix =
            if normalizedMethod == "na100pszczol" then
                " %"

            else
                t.localize " szt./dzień"

        measurements =
            List.filterMap VarroaMeasurement.parseNote model.data.notes

        treatments =
            List.filterMap VarroaTreatmentForm.parseNote model.data.notes

        summaryLine measurement =
            p [ style "margin" "0" ]
                [ text (measurement.date ++ " — " ++ String.fromFloat measurement.result ++ unitSuffix) ]

        treatmentRow treatment =
            let
                effectiveness =
                    VarroaTreatment.efficacyForTreatment { dateFrom = treatment.dateFrom, dateTo = treatment.dateTo } measurements

                dates =
                    case treatment.dateTo of
                        Just endDate ->
                            treatment.dateFrom ++ " – " ++ endDate

                        Nothing ->
                            treatment.dateFrom

                typeLabel =
                    VarroaTreatmentForm.treatmentTypeLabel t.isEnglish treatment.treatmentType

                missingBefore =
                    p [ style "margin" "0" ] [ text (t.localize "Brak pomiaru przed zabiegiem.") ]

                missingAfter =
                    p [ style "margin" "0" ] [ text (t.localize "Brak pomiaru po zabiegu.") ]

                beforeAfter =
                    case ( effectiveness.before, effectiveness.after ) of
                        ( Just before, Just after ) ->
                            [ summaryLine before
                            , summaryLine after
                            ]

                        ( Just before, Nothing ) ->
                            [ summaryLine before
                            , missingAfter
                            ]

                        ( Nothing, Just after ) ->
                            [ missingBefore
                            , summaryLine after
                            ]

                        _ ->
                            [ missingBefore
                            , missingAfter
                            ]

                efficacyLine =
                    case effectiveness.percent of
                        Just percent ->
                            p [ style "margin" "0", style "font-weight" "700", attribute "role" "status" ]
                                [ text (t.localize "Skuteczność: " ++ String.fromInt percent ++ "%") ]

                        Nothing ->
                            case ( effectiveness.before, effectiveness.after ) of
                                ( Just before, Just after ) ->
                                    if before.method /= after.method then
                                        p [ style "margin" "0", style "font-weight" "700", attribute "role" "status" ]
                                            [ text (t.localize "Brak pary pomiarów tej samej metody przed i po zabiegu.") ]

                                    else
                                        p [ style "margin" "0", style "font-weight" "700", attribute "role" "status" ]
                                            [ text (t.localize "Nie można wyliczyć redukcji, ponieważ pomiar przed zabiegiem wynosi 0.") ]

                                _ ->
                                    text ""
            in
            div [ class "flex flex-col gap-1", style "padding-top" "12px", style "border-top" "1px solid #e5e7eb" ]
                ( [ h4 [ style "margin" "0" ] [ text typeLabel ]
                  , p [ style "margin" "0", style "font-size" "13px", style "opacity" "0.85" ] [ text dates ]
                  ]
                  ++ beforeAfter
                  ++ [ efficacyLine ]
                )

        treatmentRows =
            List.map treatmentRow treatments

        weatherField =
            label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Pogoda (opcjonalnie)")
                , input
                    [ class Ui.inputClass
                    , type_ "text"
                    , value model.commercialHive.varroaWeatherLine
                    , onInput UpdateVarroaWeatherLine
                    , attribute "data-testid" "varroa-weather-line"
                    ]
                    []
                ]
    in
    div [ class "flex flex-col gap-3", attribute "data-testid" "varroa-monitoring-section" ]
        ([ methodSelector
         ]
            ++ fields
            ++ [ weatherField
               , HiveNotes.weatherControlsView t model "varroa" apiaryId
               , case model.commercialHive.varroaFormError of
                        Just message ->
                            p [ style "color" "#dc2626", style "margin" "0", style "font-size" "13px", attribute "role" "alert", attribute "data-testid" "varroa-form-error" ] [ text message ]

                        Nothing ->
                            text ""
                   , if String.trim model.commercialHive.varroaFormResultPreview /= "" then
                        p [ style "margin" "0", style "font-weight" "600", attribute "data-testid" "varroa-result-preview" ] [ text (t.localize "Wynik: " ++ model.commercialHive.varroaFormResultPreview) ]

                     else
                        text ""
                   , Ui.actionButton Ui.Primary
                        [ onClick (SaveVarroaMeasurement apiaryId hive.id)
                        , attribute "data-testid" "varroa-save-measurement"
                        ]
                        [ text (t.localize "Zapisz pomiar") ]
                   , p [ style "margin" "0", style "font-size" "12px", style "opacity" "0.85" ]
                        [ text (t.localize "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku.") ]
                   ]
            ++ treatmentRows
        )
