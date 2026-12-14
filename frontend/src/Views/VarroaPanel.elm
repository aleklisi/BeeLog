module Views.VarroaPanel exposing (varroaMonitoringPanel)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui
import Varroa.Treatment as VarroaTreatment


varroaMonitoringPanel : HiveDetailTranslations -> Model -> Hive -> String -> String -> Html Msg
varroaMonitoringPanel t model hive apiaryId method =
    let
        powderDate =
            if String.trim model.varroaFormInsertionDate == "" then
                model.currentDate

            else
                model.varroaFormInsertionDate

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
                , span [ style "font-size" "12px", style "font-weight" "400", style "opacity" "0.85" ] [ text (t.localize "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — wykres pokaże je razem z pomiarami bieżącej metody (albo osobno po wybraniu metody w selektorze podglądu na wykresie).") ]
                ]

        miteCountField =
            label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Liczba roztoczy")
                , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "any", value model.varroaFormMiteCount, onInput UpdateVarroaFormMiteCount, attribute "data-testid" "varroa-mite-count" ] []
                ]

        fields =
            if normalizedMethod == "na100pszczol" then
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data pomiaru")
                    , input [ class Ui.inputClass, type_ "date", value powderDate, onInput UpdateVarroaFormInsertionDate, attribute "data-testid" "varroa-date" ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Liczba pszczół")
                    , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "1", Html.Attributes.step "1", value (String.fromInt model.varroaFormBeeCount), onInput (\value -> UpdateVarroaFormBeeCount (String.toInt value |> Maybe.withDefault 0)), attribute "data-testid" "varroa-bee-count" ] []
                    , span [ style "font-size" "12px", style "opacity" "0.85" ] [ text (t.localize "np. 300 (85 ml) albo 400 (100 ml)") ]
                    ]
                , miteCountField
                ]

            else
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data włożenia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value model.varroaFormInsertionDate, onInput UpdateVarroaFormInsertionDate, attribute "data-testid" "varroa-insertion-date" ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data wyjęcia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value model.varroaFormRemovalDate, onInput UpdateVarroaFormRemovalDate, attribute "data-testid" "varroa-removal-date" ] []
                    ]
                , miteCountField
                ]

        treatmentMeasurements =
            VarroaTreatment.measurementsFromNotes model.notes

        hasBeforeMeasurement =
            List.any (\m -> VarroaTreatment.stageKey m.stage == "przed") treatmentMeasurements

        treatmentPair =
            VarroaTreatment.latestPair treatmentMeasurements

        latestBefore =
            VarroaTreatment.latestBefore treatmentMeasurements

        unitSuffix =
            if normalizedMethod == "na100pszczol" then
                " %"

            else
                t.localize " szt./dzień"

        summaryLine testId labelKey measurement =
            p [ style "margin" "0", attribute "data-testid" testId ]
                [ text (t.localize labelKey ++ measurement.date ++ " — " ++ String.fromFloat measurement.result ++ unitSuffix) ]

        efficacySummary =
            case treatmentPair of
                Just pair ->
                    div [ class "flex flex-col gap-1" ]
                        [ summaryLine "varroa-treatment-before-summary" "Pomiar przed zabiegiem: " pair.before
                        , summaryLine "varroa-treatment-after-summary" "Pomiar po zabiegu: " pair.after
                        , case VarroaTreatment.efficacyForPair pair of
                            Just percent ->
                                p [ style "margin" "0", style "font-weight" "700", attribute "role" "status", attribute "data-testid" "varroa-treatment-efficacy-result" ]
                                    [ text (t.localize "Skuteczność leczenia: " ++ String.fromInt percent ++ "%") ]

                            Nothing ->
                                p [ style "margin" "0", style "font-weight" "700", attribute "role" "status", attribute "data-testid" "varroa-treatment-efficacy-result" ]
                                    [ text (t.localize "Nie można wyliczyć skuteczności, ponieważ pomiar przed zabiegiem wynosi 0.") ]
                        ]

                Nothing ->
                    case latestBefore of
                        Just before ->
                            div [ class "flex flex-col gap-1" ]
                                [ summaryLine "varroa-treatment-before-summary" "Pomiar przed zabiegiem: " before
                                , p [ style "margin" "0", attribute "data-testid" "varroa-treatment-after-summary" ]
                                    [ text (t.localize "Brak pomiaru po zabiegu.") ]
                                ]

                        Nothing ->
                            p [ style "margin" "0", attribute "role" "status", attribute "data-testid" "varroa-treatment-before-summary" ]
                                [ text (t.localize "Brak pomiaru przed zabiegiem.") ]

        stageMiteField stage miteCount =
            label [ class "flex flex-col gap-1 text-sm" ]
                [ text (t.localize "Liczba roztoczy")
                , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "0", Html.Attributes.step "any", value miteCount, onInput (\value -> UpdateVarroaTreatmentField stage "miteCount" value), attribute "data-testid" ("varroa-treatment-" ++ stage ++ "-mite-count") ] []
                ]

        stageFields stage insertionDate removalDate miteCount beeCount =
            let
                prefix =
                    "varroa-treatment-" ++ stage
            in
            if normalizedMethod == "na100pszczol" then
                let
                    stagePowderDate =
                        if String.trim insertionDate == "" then
                            model.currentDate

                        else
                            insertionDate
                in
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data pomiaru")
                    , input [ class Ui.inputClass, type_ "date", value stagePowderDate, onInput (\value -> UpdateVarroaTreatmentField stage "insertionDate" value), attribute "data-testid" (prefix ++ "-date") ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Liczba pszczół")
                    , input [ class Ui.inputClass, type_ "number", Html.Attributes.min "1", Html.Attributes.step "1", value (String.fromInt beeCount), onInput (\value -> UpdateVarroaTreatmentField stage "beeCount" value), attribute "data-testid" (prefix ++ "-bee-count") ] []
                    , span [ style "font-size" "12px", style "opacity" "0.85" ] [ text (t.localize "np. 300 (85 ml) albo 400 (100 ml)") ]
                    ]
                , stageMiteField stage miteCount
                ]

            else
                [ label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data włożenia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value insertionDate, onInput (\value -> UpdateVarroaTreatmentField stage "insertionDate" value), attribute "data-testid" (prefix ++ "-insertion-date") ] []
                    ]
                , label [ class "flex flex-col gap-1 text-sm" ]
                    [ text (t.localize "Data wyjęcia wkładki")
                    , input [ class Ui.inputClass, type_ "date", value removalDate, onInput (\value -> UpdateVarroaTreatmentField stage "removalDate" value), attribute "data-testid" (prefix ++ "-removal-date") ] []
                    ]
                , stageMiteField stage miteCount
                ]

        beforeForm =
            div [ class "flex flex-col gap-2" ]
                ([ h4 [ style "margin" "0" ] [ text (t.localize "Pomiar przed zabiegiem") ] ]
                    ++ stageFields "przed" model.varroaTreatmentBeforeInsertionDate model.varroaTreatmentBeforeRemovalDate model.varroaTreatmentBeforeMiteCount model.varroaTreatmentBeforeBeeCount
                    ++ [ Ui.actionButton Ui.Primary
                            [ onClick (SaveVarroaTreatmentMeasurement apiaryId hive.id "przed")
                            , attribute "data-testid" "varroa-treatment-before-save"
                            ]
                            [ text (t.localize "Zapisz pomiar przed zabiegiem") ]
                       ]
                )

        afterForm =
            div [ class "flex flex-col gap-2" ]
                ([ h4 [ style "margin" "0" ] [ text (t.localize "Pomiar po zabiegu") ] ]
                    ++ stageFields "po" model.varroaTreatmentAfterInsertionDate model.varroaTreatmentAfterRemovalDate model.varroaTreatmentAfterMiteCount model.varroaTreatmentAfterBeeCount
                    ++ (if hasBeforeMeasurement then
                            []

                        else
                            [ p [ style "margin" "0", style "font-size" "13px", attribute "data-testid" "varroa-treatment-after-hint" ]
                                [ text (t.localize "Najpierw zarejestruj pomiar przed zabiegiem.") ]
                            ]
                       )
                    ++ [ Ui.actionButton Ui.Primary
                            [ onClick (SaveVarroaTreatmentMeasurement apiaryId hive.id "po")
                            , attribute "data-testid" "varroa-treatment-after-save"
                            , disabled (not hasBeforeMeasurement)
                            ]
                            [ text (t.localize "Zapisz pomiar po zabiegu") ]
                       ]
                )

        treatmentSection =
            div [ class "flex flex-col gap-3", style "padding-top" "12px", attribute "data-testid" "varroa-treatment-section" ]
                [ h3 [ style "margin" "0" ] [ text (t.localize "Skuteczność leczenia") ]
                , p [ style "margin" "0", style "font-size" "13px", style "opacity" "0.85" ]
                    [ text (t.localize "Zarejestruj pomiar przed zabiegiem, przeprowadź zabieg, a następnie zarejestruj pomiar po zabiegu. Aplikacja wyliczy procentową redukcję liczby roztoczy.") ]
                , case model.varroaTreatmentError of
                    Just message ->
                        p [ style "color" "#dc2626", style "margin" "0", style "font-size" "13px", attribute "role" "alert", attribute "data-testid" "varroa-treatment-error" ] [ text message ]

                    Nothing ->
                        text ""
                , case model.varroaTreatmentNotice of
                    Just message ->
                        p [ style "color" "#15803d", style "margin" "0", style "font-size" "13px", attribute "role" "status", attribute "data-testid" "varroa-treatment-notice" ] [ text message ]

                    Nothing ->
                        text ""
                , efficacySummary
                , beforeForm
                , afterForm
                ]
    in
    Ui.collapsibleSection
        model.darkMode
        "hive-section-varroa"
        (t.localize "Monitorowanie warrozy")
        (List.member "varroa" model.expandedHiveSections)
        (ToggleHiveSection "varroa")
        [ div [ class "flex flex-col gap-3", attribute "data-testid" "varroa-monitoring-section" ]
            ([ methodSelector
             ]
                ++ fields
                ++ [ case model.varroaFormError of
                        Just message ->
                            p [ style "color" "#dc2626", style "margin" "0", style "font-size" "13px", attribute "role" "alert", attribute "data-testid" "varroa-form-error" ] [ text message ]

                        Nothing ->
                            text ""
                   , if String.trim model.varroaFormResultPreview /= "" then
                        p [ style "margin" "0", style "font-weight" "600", attribute "data-testid" "varroa-result-preview" ] [ text (t.localize "Wynik: " ++ model.varroaFormResultPreview) ]

                     else
                        text ""
                   , Ui.actionButton Ui.Primary
                        [ onClick (SaveVarroaMeasurement apiaryId hive.id)
                        , attribute "data-testid" "varroa-save-measurement"
                        ]
                        [ text (t.localize "Zapisz pomiar") ]
                   , p [ style "margin" "0", style "font-size" "12px", style "opacity" "0.85" ]
                        [ text (t.localize "Pomiar zapisuje się jako notatka tego ula i pojawi się na wykresie warrozy na pasieczysku.") ]
                   , treatmentSection
                   ]
            )
        ]
