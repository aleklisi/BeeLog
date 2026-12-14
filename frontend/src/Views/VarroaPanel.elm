module Views.VarroaPanel exposing (varroaMonitoringPanel)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Ui.Components as Ui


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
                , span [ style "font-size" "12px", style "font-weight" "400", style "opacity" "0.85" ] [ text (t.localize "Wspólna dla wszystkich uli tej pasieki. Zmiana metody ukryje na wykresie pomiary zapisane poprzednią metodą (wrócą po jej przywróceniu).") ]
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
                   ]
            )
        ]
