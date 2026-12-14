module Views.HiveDetail exposing (hiveDetailView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Html.Keyed as Keyed
import Json.Decode as Decode
import I18n.HiveDetail exposing (HiveDetailTranslations)
import I18n.HiveActions exposing (HiveActionsTranslations)
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Ui.Components as Ui
import Views.BreedingEvaluationForm as BreedingEvaluationForm
import Views.HiveNotes exposing (noteItemView, noteTagFilterBar)
import Views.KorpusItem exposing (korpusItemView)
import Views.VarroaPanel as VarroaPanel
import Views.WorkFramePanel exposing (workFramePanel)


hiveDetailView : HiveDetailTranslations -> HiveActionsTranslations -> User -> { apiaryId : String, hiveId : String, hiveName : String } -> Model -> Html Msg
hiveDetailView t a user info model =
    let
        maybeHive =
            List.head (List.filter (\h -> h.id == info.hiveId) model.hives)

        actualApiaryId =
            case maybeHive of
                Just hive ->
                    if hive.apiaryId /= "" then
                        hive.apiaryId

                    else
                        info.apiaryId

                Nothing ->
                    info.apiaryId

        maybeApiary =
            List.head (List.filter (\apiary -> apiary.id == actualApiaryId) model.apiaries)

        apiaryName =
            case maybeApiary of
                Just apiary ->
                    apiary.name

                Nothing ->
                    "Pasieka"

        cardBg =
            if model.darkMode then
                "#17231b"

            else
                "#f0fdf4"

        textColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333"

        headingColor =
            if model.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        inputBg =
            if model.darkMode then
                "#2a2a2a"

            else
                "white"

        inputColor =
            if model.darkMode then
                "#e0e0e0"

            else
                "#333"

        inputBorder =
            if model.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        filteredNotes =
            NoteTags.filterNotes model.noteTagFilter model.notes
    in
    case maybeHive of
        Just hive ->
            Ui.card []
                [ Ui.pageHeader
                    [ Ui.backButton [] (NavigateBack (HiveListView { apiaryId = actualApiaryId, apiaryName = apiaryName })) t.back
                    , h2 [ style "margin" "0", style "color" headingColor ] [ text (t.localize "Karta Ula: " ++ hive.name) ]
                    ]
                    []
                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px" ]
                    [ Ui.collapsibleSection model.darkMode
                        "hive-section-settings"
                        (t.localize "Ustawienia")
                        (List.member "settings" model.expandedHiveSections)
                        (ToggleHiveSection "settings")
                        (List.concat
                            [ [ div []
                                    [ h3 [ style "color" headingColor ]
                                        [ text
                                            (if t.hive == "Hive" then
                                                "Technical data"

                                             else
                                                "Dane Techniczne"
                                            )
                                        ]
                                    , label [] [ text (t.localize "Nazwa Ula:") ]
                                    , input [ type_ "text", value hive.name, onInput (\val -> UpdateHiveField actualApiaryId hive.id "name" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                    , label [] [ text (t.localize "Typ ula:") ]
                                    , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "hiveType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                        [ option [ value "korpusowy", selected (hive.hiveType == "korpusowy") ] [ text (t.localize "Ul korpusowy") ]
                                        , option [ value "lezak", selected (hive.hiveType == "lezak") ] [ text (t.localize "Ul leżak") ]
                                        , option [ value "kombinowany", selected (hive.hiveType == "kombinowany") ] [ text (t.localize "Ul kombinowany") ]
                                        ]
                                    , if hive.hiveType == "korpusowy" then
                                        div []
                                            [ label [] [ text (t.localize "Typ Ramki:") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "frameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.frameType == ft) ] [ text ft ]) model.frameTypes)
                                            ]

                                      else if hive.hiveType == "lezak" then
                                        div []
                                            [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "broodFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.broodFrameType == ft) ] [ text ft ]) model.frameTypes)
                                            , label [] [ text (t.localize "Maksymalna liczba ramek w gnieździe:") ]
                                            , input [ type_ "number", value (String.fromInt hive.maxBroodFrames), onInput (\val -> UpdateHiveField actualApiaryId hive.id "maxBroodFrames" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                            , label [ style "margin-top" "5px", style "margin-bottom" "12px", style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-weight" "bold" ]
                                                [ input
                                                    [ type_ "checkbox"
                                                    , checked hive.hasSuper
                                                    , onCheck
                                                        (\b ->
                                                            UpdateHiveField actualApiaryId
                                                                hive.id
                                                                "hasSuper"
                                                                (if b then
                                                                    "true"

                                                                 else
                                                                    "false"
                                                                )
                                                        )
                                                    , id "detailHasSuperCheck"
                                                    ]
                                                    []
                                                , span [] [ text (t.localize "Czy jest nadstawka") ]
                                                ]
                                            , if hive.hasSuper then
                                                div [ style "padding-left" "10px", style "border-left" "3px solid #3498db", style "margin-bottom" "10px" ]
                                                    [ label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                                    , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "superFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                        (List.map (\ft -> option [ value ft, selected (hive.superFrameType == ft) ] [ text ft ]) model.frameTypes)
                                                    , label [] [ text (t.localize "Maksymalna liczba ramek w nadstawce:") ]
                                                    , input [ type_ "number", value (String.fromInt hive.maxSuperFrames), onInput (\val -> UpdateHiveField actualApiaryId hive.id "maxSuperFrames" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                                    ]

                                              else
                                                text (t.localize "")
                                            ]

                                      else
                                        div []
                                            [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "broodFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.broodFrameType == ft) ] [ text ft ]) model.frameTypes)
                                            , label [] [ text (t.localize "Liczba ramek gniazdowych:") ]
                                            , input [ type_ "number", value (String.fromInt hive.broodFrameCount), onInput (\val -> UpdateHiveField actualApiaryId hive.id "broodFrameCount" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                            , label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "superFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.superFrameType == ft) ] [ text ft ]) model.frameTypes)
                                            ]
                                    ]
                              ]
                            , [ label [ style "margin-top" "5px", style "margin-bottom" "12px", style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-weight" "bold" ]
                                    [ input [ type_ "checkbox", checked hive.usesWorkFrame, onCheck (\_ -> ToggleWorkFrame actualApiaryId hive.id), attribute "data-testid" "work-frame-toggle", id "detailUsesWorkFrameCheck" ] []
                                    , span [] [ text (t.localize "Używa ramki pracy") ]
                                    ]
                              ]
                            , [ div []
                                    [ h3 [ style "color" headingColor ] [ text (t.localize "Matka Pszczela") ]
                                    , label [] [ text (t.localize "Obecność Opalitka:") ]
                                    , select [ attribute "data-testid" "hive-queen-has-opalit", onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.hasOpalit" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                        [ option [ value "true", selected hive.queen.hasOpalit ] [ text (t.localize "Tak (Opalitka)") ]
                                        , option [ value "false", selected (not hive.queen.hasOpalit) ] [ text (t.localize "Nie / Czarny opalitek") ]
                                        ]
                                    , if hive.queen.hasOpalit then
                                        div []
                                            [ label [] [ text (t.localize "Kolor Opalitka:") ]
                                            , select [ attribute "data-testid" "hive-queen-color", onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.color" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                [ option [ value "Biały", selected (hive.queen.color == "Biały") ] [ text (t.localize "Biały") ]
                                                , option [ value "Żółty", selected (hive.queen.color == "Żółty") ] [ text (t.localize "Żółty") ]
                                                , option [ value "Czerwony", selected (hive.queen.color == "Czerwony") ] [ text (t.localize "Czerwony") ]
                                                , option [ value "Zielony", selected (hive.queen.color == "Zielony") ] [ text (t.localize "Zielony") ]
                                                , option [ value "Niebieski", selected (hive.queen.color == "Niebieski") ] [ text (t.localize "Niebieski") ]
                                                ]
                                            , label [] [ text (t.localize "Numer Opalitka:") ]
                                            , input [ attribute "data-testid" "hive-queen-number", type_ "text", value hive.queen.number, onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.number" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                            ]

                                      else
                                        text (t.localize "")
                                    ]
                              ]
                            , [ Ui.fieldLabel (t.localize "Link do NFC:")
                              , div [ class "ui-action-group", style "margin-bottom" "10px" ]
                                    [ input [ class Ui.inputClass, type_ "text", value hive.nfcLink, placeholder (t.localize "Brak linku"), readonly True, style "flex" "1", style "min-width" "200px" ] []
                                    , Ui.actionButton Ui.Nfc [ onClick (CopyText hive.nfcLink) ] [ text (t.localize "📋 Kopiuj link do NFC") ]
                                    ]
                              ]
                            , [ label [] [ text (t.localize "Poławiacz pyłku:") ]
                              , select [ onInput (\val -> UpdatePollenTrap actualApiaryId hive.id val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                    [ option [ value "brak", selected (hive.pollenTrap == "brak") ] [ text (t.localize "Brak") ]
                                    , option [ value "powałkowy", selected (hive.pollenTrap == "powałkowy") ] [ text (t.localize "Powałkowy") ]
                                    , option [ value "dennicowy", selected (hive.pollenTrap == "dennicowy") ] [ text (t.localize "Dennicowy") ]
                                    ]
                              ]
                            , if model.enableBreedingEvaluation then
                                [ label [ class "flex min-h-11 items-center gap-3 font-semibold" ]
                                    [ input
                                        [ type_ "checkbox"
                                        , checked hive.breedingEvaluationEnabled
                                        , onCheck
                                            (\enabled ->
                                                UpdateHiveField actualApiaryId
                                                    hive.id
                                                    "breedingEvaluationEnabled"
                                                    (if enabled then
                                                        "true"

                                                     else
                                                        "false"
                                                    )
                                            )
                                        , attribute "data-testid" "hive-breeding-evaluation-toggle"
                                        ]
                                        []
                                    , text (t.localize "Ul w ocenie")
                                    ]
                                ]

                              else
                                []
                            , if model.enableVarroaMonitoring then
                                [ label [ class "flex min-h-11 items-center gap-3 font-semibold" ]
                                    [ input
                                        [ type_ "checkbox"
                                        , checked hive.varroaMonitoringEnabled
                                        , onCheck
                                            (\enabled ->
                                                UpdateHiveField actualApiaryId
                                                    hive.id
                                                    "varroaMonitoringEnabled"
                                                    (if enabled then
                                                        "true"

                                                     else
                                                        "false"
                                                    )
                                            )
                                        , attribute "data-testid" "hive-varroa-monitoring-toggle"
                                        ]
                                        []
                                    , text (t.localize "Monitorowanie warrozy")
                                    ]
                                ]

                              else
                                []
                            ]
                        )
                    ]
                , if model.enableBreedingEvaluation && hive.breedingEvaluationEnabled then
                    div [ attribute "data-testid" "hive-evaluation-section" ]
                        [ Ui.collapsibleSection model.darkMode
                            "hive-section-evaluation"
                            (t.localize "Przegląd do oceny")
                            (List.member "evaluation" model.expandedHiveSections)
                            (ToggleHiveSection "evaluation")
                            [ BreedingEvaluationForm.breedingEvaluationFormView t model actualApiaryId hive user ]
                        ]

                  else
                    text ""
                , if model.enableVarroaMonitoring && hive.varroaMonitoringEnabled then
                    VarroaPanel.varroaMonitoringPanel t model hive actualApiaryId (maybeApiary |> Maybe.map .varroaMonitoringMethod |> Maybe.withDefault "osyp")

                  else
                    text ""
                , if hive.usesWorkFrame then
                    workFramePanel t model hive actualApiaryId

                  else
                    text ""
                , hr [] []
                , if hive.hiveType == "korpusowy" then
                    div []
                        [ h3 [ style "color" headingColor ]
                            [ text (t.localize "Edytor Korpusów")
                            , span
                                [ title
                                    (t.localize "Zarządzaj korpusami ula, obecnością matki w poszczególnych korpusach oraz kratami odgrodowymi."
                                        ++ " "
                                        ++ t.localize "Przeciągnij korpus i upuść w górnej strefie, aby przenieść go nad inny, lub w dolnej strefie, aby umieścić go pod nim."
                                    )
                                , attribute "aria-label" (t.localize "Informacje o edytorze korpusów")
                                , style "display" "inline-flex"
                                , style "align-items" "center"
                                , style "justify-content" "center"
                                , style "width" "18px"
                                , style "height" "18px"
                                , style "margin-left" "8px"
                                , style "border" "1px solid currentColor"
                                , style "border-radius" "50%"
                                , style "font-size" "12px"
                                , style "cursor" "help"
                                ]
                                [ text "i" ]
                            ]
                        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "10px", style "margin-bottom" "15px", style "margin-top" "10px" ]
                            [ Keyed.node "div"
                                []
                                (List.map
                                    (\korpus -> ( korpus.id, korpusItemView t actualApiaryId hive.id (List.length hive.korpusy) model korpus ))
                                    hive.korpusy
                                )
                            ]
                        ]

                  else if hive.hiveType == "lezak" then
                    div []
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Konfiguracja Gniazda i Nadstawek") ]
                        , div
                            [ style "background"
                                (if model.darkMode then
                                    "#242424"

                                 else
                                    "#fdfefe"
                                )
                            , style "border"
                                ("1px solid "
                                    ++ (if model.darkMode then
                                            "#444"

                                        else
                                            "#dcdde1"
                                       )
                                )
                            , style "padding" "14px"
                            , style "border-radius" "6px"
                            , style "margin-bottom" "10px"
                            , style "color" textColor
                            ]
                            [ p [ style "font-weight" "bold", style "margin-top" "0" ] [ text (t.localize "Gniazdo:") ]
                            , p [] [ text (t.localize "Ramka: " ++ hive.broodFrameType ++ t.localize " | Maks. pojemność: " ++ String.fromInt hive.maxBroodFrames ++ t.localize " ramek") ]
                            , div [ style "display" "flex", style "flex-wrap" "wrap", style "align-items" "center", style "gap" "10px", style "margin-top" "10px" ]
                                [ text (t.localize "Liczba ramek:")
                                , Ui.compactButton Ui.Neutral
                                    [ onClick (UpdateHiveField actualApiaryId hive.id "broodFrameCount" (String.fromInt (Basics.max 1 (hive.broodFrameCount - 1))))
                                    , attribute "aria-label" (t.localize "Zmniejsz liczbę ramek")
                                    ]
                                    [ text (t.localize "➖") ]
                                , span [ style "font-weight" "bold", style "font-size" "18px" ] [ text (String.fromInt hive.broodFrameCount ++ " / " ++ String.fromInt hive.maxBroodFrames) ]
                                , Ui.compactButton Ui.Neutral
                                    [ onClick (UpdateHiveField actualApiaryId hive.id "broodFrameCount" (String.fromInt (Basics.min hive.maxBroodFrames (hive.broodFrameCount + 1))))
                                    , attribute "aria-label" (t.localize "Zwiększ liczbę ramek")
                                    ]
                                    [ text (t.localize "➕") ]
                                ]
                            ]
                        , if hive.hasSuper then
                            div
                                [ style "background"
                                    (if model.darkMode then
                                        "#242424"

                                     else
                                        "#fdfefe"
                                    )
                                , style "border"
                                    ("1px solid "
                                        ++ (if model.darkMode then
                                                "#444"

                                            else
                                                "#dcdde1"
                                           )
                                    )
                                , style "padding" "14px"
                                , style "border-radius" "6px"
                                , style "margin-bottom" "15px"
                                , style "color" textColor
                                ]
                                [ p [ style "font-weight" "bold", style "margin-top" "0" ] [ text (t.localize "Nadstawka:") ]
                                , p [] [ text (t.localize "Ramka nadstawki: " ++ hive.superFrameType ++ t.localize " | Maks. pojemność: " ++ String.fromInt hive.maxSuperFrames ++ t.localize " ramek") ]
                                , div [ style "display" "flex", style "flex-wrap" "wrap", style "align-items" "center", style "gap" "10px", style "margin-top" "10px" ]
                                    [ text (t.localize "Liczba ramek w nadstawce:")
                                    , Ui.compactButton Ui.Neutral
                                        [ onClick (UpdateHiveField actualApiaryId hive.id "superFrameCount" (String.fromInt (Basics.max 1 (hive.superFrameCount - 1))))
                                        , attribute "aria-label" (t.localize "Zmniejsz liczbę ramek w nadstawce")
                                        ]
                                        [ text (t.localize "➖") ]
                                    , span [ style "font-weight" "bold", style "font-size" "18px" ] [ text (String.fromInt hive.superFrameCount ++ " / " ++ String.fromInt hive.maxSuperFrames) ]
                                    , Ui.compactButton Ui.Neutral
                                        [ onClick (UpdateHiveField actualApiaryId hive.id "superFrameCount" (String.fromInt (Basics.min hive.maxSuperFrames (hive.superFrameCount + 1))))
                                        , attribute "aria-label" (t.localize "Zwiększ liczbę ramek w nadstawce")
                                        ]
                                        [ text (t.localize "➕") ]
                                    ]
                                ]

                          else
                            div
                                [ style "background"
                                    (if model.darkMode then
                                        "#242424"

                                     else
                                        "#fdfefe"
                                    )
                                , style "border"
                                    ("1px solid "
                                        ++ (if model.darkMode then
                                                "#444"

                                            else
                                                "#dcdde1"
                                           )
                                    )
                                , style "padding" "14px"
                                , style "border-radius" "6px"
                                , style "margin-bottom" "15px"
                                , style "color"
                                    (if model.darkMode then
                                        "#aaa"

                                     else
                                        "#777"
                                    )
                                ]
                                [ p [ style "margin" "0", style "font-style" "italic" ] [ text (t.localize "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).") ] ]
                        ]

                  else
                    div []
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Konfiguracja Gniazda i Nadstawek") ]
                        , div
                            [ style "background"
                                (if model.darkMode then
                                    "#242424"

                                 else
                                    "#fdfefe"
                                )
                            , style "border"
                                ("1px solid "
                                    ++ (if model.darkMode then
                                            "#444"

                                        else
                                            "#dcdde1"
                                       )
                                )
                            , style "padding" "14px"
                            , style "border-radius" "6px"
                            , style "margin-bottom" "10px"
                            , style "color" textColor
                            ]
                            [ p [ style "font-weight" "bold", style "margin-top" "0" ] [ text (t.localize "Gniazdo:") ]
                            , p [] [ text (t.localize "Ramka: " ++ hive.broodFrameType ++ t.localize " | Liczba ramek: " ++ String.fromInt hive.broodFrameCount) ]
                            ]
                        , div
                            [ style "background"
                                (if model.darkMode then
                                    "#242424"

                                 else
                                    "#fdfefe"
                                )
                            , style "border"
                                ("1px solid "
                                    ++ (if model.darkMode then
                                            "#444"

                                        else
                                            "#dcdde1"
                                       )
                                )
                            , style "padding" "14px"
                            , style "border-radius" "6px"
                            , style "margin-bottom" "15px"
                            , style "color" textColor
                            ]
                            [ p [ style "font-weight" "bold", style "margin-top" "0" ] [ text (t.localize "Nadstawki:") ]
                            , p [] [ text (t.localize "Ramka nadstawki: " ++ hive.superFrameType ++ t.localize " | Liczba nadstawek: " ++ String.fromInt hive.superCount) ]
                            , div [ class "ui-action-group", style "margin-top" "10px" ]
                                [ Ui.actionButton Ui.Primary
                                    [ onClick (UpdateHiveField actualApiaryId hive.id "superCount" (String.fromInt (hive.superCount + 1)))
                                    ]
                                    [ text (t.localize "➕ Dodaj nadstawkę") ]
                                , Ui.actionButton Ui.Destructive
                                    [ onClick (UpdateHiveField actualApiaryId hive.id "superCount" (String.fromInt (Basics.max 0 (hive.superCount - 1))))
                                    , disabled (hive.superCount <= 0)
                                    ]
                                    [ text (t.localize "➖ Zabierz nadstawkę") ]
                                ]
                            ]
                        ]
                , hiveActionsSection t a hive actualApiaryId user model
                , actionPopupView t a hive actualApiaryId user model
                , hr [] []
                , h3 [ style "color" headingColor ] [ text (t.localize "Notatki") ]
                , div [ style "margin-bottom" "15px" ]
                    [ textarea [ class Ui.textareaClass, value model.newNoteText, onInput UpdateNewNoteText, placeholder (t.localize "Wpisz notatkę lub użyj dyktowania głosowego...") ] []
                    , div [ class "ui-action-group", style "margin-top" "10px" ]
                        [ Ui.actionButton Ui.Voice
                            [ onClick (StartSpeechDictation actualApiaryId info.hiveId user.uid user.email) ]
                            [ text
                                (if model.isDictating then
                                    t.localize "⏹ Zakończ"

                                 else
                                    t.localize "🎤 Dyktuj"
                                )
                            ]
                        , Ui.actionButton Ui.Save [ onClick (SubmitSaveNote actualApiaryId info.hiveId model.newNoteText user.uid user.email) ] [ text (t.localize "Zapisz Notatkę") ]
                        , Ui.actionButton Ui.Secondary [ onClick (SubmitHiveSnapshot actualApiaryId info.hiveId user), title (t.localize "Zapisz pełny stan ula jako notatkę") ] [ text (t.localize "📸 Zrzut Ula") ]
                        ]
                    ]
                , noteTagFilterBar t model
                , div []
                    (if List.isEmpty filteredNotes && model.noteTagFilter /= Nothing then
                        [ div [ class "note-tag-empty", attribute "data-testid" "note-tag-empty", attribute "role" "status" ]
                            [ text (t.localize "Brak notatek z tym tagiem")
                            , button [ type_ "button", class "note-tag-chip", attribute "data-testid" "note-tag-filter-clear", onClick (SetNoteTagFilter Nothing) ] [ text (t.localize "Wszystkie") ]
                            ]
                        ]

                     else
                        List.map (noteItemView t actualApiaryId info.hiveId model) filteredNotes
                    )
                , if model.notesHasMore then
                    div [ class "ui-action-group", style "margin-top" "10px" ]
                        [ Ui.actionButton Ui.Secondary [ onClick LoadMoreNotes, attribute "data-testid" "load-more-notes" ] [ text (t.localize "Pokaż więcej") ] ]

                  else
                    text ""
                ]

        _ ->
            div []
                [ text
                    (if t.hive == "Hive" then
                        "Loading hive..."

                     else
                        "Ładowanie ula..."
                    )
                ]


hiveActionsSection : HiveDetailTranslations -> HiveActionsTranslations -> Hive -> String -> User -> Model -> Html Msg
hiveActionsSection t a hive apiaryId user model =
    let
        headingColor =
            if model.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        actions =
            [ ( OdkladBezMatki, "hive-action-odklad-bez-matki" )
            , ( OdkladZMatka, "hive-action-odklad-z-matka" )
            , ( Zsyaniec, "hive-action-zsyaniec" )
            , ( ScinanieMatecznikow, "hive-action-scinanie-matecznikow" )
            , ( Miodobranie, "hive-action-miodobranie" )
            ]
    in
    div [ style "margin-top" "20px", style "margin-bottom" "20px" ]
        [ h3 [ style "color" headingColor ] [ text (a.localize "Akcje") ]
        , div [ class "ui-action-group", style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px" ]
            (List.map
                (\( action, testId ) ->
                    let
                        label =
                            hiveActionLabel model.language action
                    in
                    if isFrameAction action then
                        Ui.actionButton Ui.Primary
                            [ onClick (OpenActionPopup action (Just testId))
                            , attribute "data-testid" testId
                            , style "min-width" "140px"
                            , style "padding" "10px 16px"
                            , style "font-size" "15px"
                            ]
                            [ text label ]
                    else
                        Ui.actionButton Ui.Primary
                            [ onClick (SaveAction apiaryId hive.id action "")
                            , attribute "data-testid" testId
                            , style "min-width" "140px"
                            , style "padding" "10px 16px"
                            , style "font-size" "15px"
                            ]
                            [ text label ]
                )
                actions
            )
        ]


actionPopupView : HiveDetailTranslations -> HiveActionsTranslations -> Hive -> String -> User -> Model -> Html Msg
actionPopupView t a hive apiaryId user model =
    case model.actionPopup of
        Nothing ->
            text ""

        Just ( action, frameCount ) ->
            let
                title =
                    hiveActionLabel model.language action ++ " – " ++ a.localize "Liczba ramek"

                errorHtml =
                    case model.actionError of
                        Just msg ->
                            [ div [ class "ui-field-error", attribute "data-testid" "hive-action-frame-error", style "color" "#dc2626", style "font-size" "14px", style "margin-top" "6px" ]
                                [ text msg ]
                            ]

                        Nothing ->
                            []
            in
            Ui.modalView
                [ attribute "data-testid" "hive-action-popup"
                , attribute "aria-label" title
                , on "keydown"
                    (Decode.field "key" Decode.string
                        |> Decode.andThen
                            (\key ->
                                if key == "Escape" then
                                    Decode.succeed CloseActionPopup

                                else
                                    Decode.fail "Not Escape"
                            )
                    )
                ]
                ( [ div [ style "padding" "20px", style "min-width" "300px", style "max-width" "90vw" ]
                    [ h3 [ style "margin-top" "0" ] [ text title ]
                    , label [ class "ui-label" ] [ text (a.localize "Liczba ramek:") ]
                    , input
                        [ type_ "text"
                        , value frameCount
                        , onInput UpdateFrameCount
                        , placeholder (a.localize "np. 5")
                        , class Ui.inputClass
                        , attribute "data-testid" "hive-action-frame-count"
                        , style "width" "100%"
                        , style "padding" "8px"
                        , style "font-size" "15px"
                        ]
                        []
                    , div [ class "ui-form-actions", style "margin-top" "14px", style "display" "flex", style "gap" "10px", style "justify-content" "flex-end" ]
                        [ Ui.actionButton Ui.Secondary
                            [ onClick CloseActionPopup
                            , attribute "data-testid" "hive-action-cancel"
                            ]
                            [ text (a.localize "Anuluj") ]
                        , Ui.actionButton Ui.Primary
                            [ onClick (SaveAction apiaryId hive.id action frameCount)
                            , attribute "data-testid" "hive-action-save"
                            ]
                            [ text (a.localize "Zapisz") ]
                        ]
                    ]
                    ]
                    ++ errorHtml
                )
