module Views.HiveDetail exposing (hiveDetailView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Html.Keyed as Keyed
import Json.Decode as Decode
import Hive.DetailTabs as DetailTabs
import I18n.HiveDetail exposing (HiveDetailTranslations)
import I18n.HiveActions exposing (HiveActionsTranslations)
import Notes.Tags as NoteTags
import Pollen.Alert as PollenAlert
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Note exposing (Note)
import Types.User exposing (..)
import Ui.Components as Ui
import Varroa.TreatmentForm as VarroaTreatmentForm
import Views.BreedingEvaluationForm as BreedingEvaluationForm
import Views.FeedingWintering as FeedingWintering
import Views.HiveNotes exposing (noteItemView, noteTagFilterBar, weatherControlsView)
import Views.KorpusItem exposing (korpusItemView)
import Views.VarroaPanel as VarroaPanel
import Views.WorkFramePanel exposing (workFramePanel)


hiveDetailView : HiveDetailTranslations -> HiveActionsTranslations -> User -> { apiaryId : String, hiveId : String, hiveName : String } -> Model -> Html Msg
hiveDetailView t a user info model =
    let
        maybeHive =
            List.head (List.filter (\h -> h.id == info.hiveId) model.data.hives)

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
            List.head (List.filter (\apiary -> apiary.id == actualApiaryId) model.data.apiaries)

        apiaryName =
            case maybeApiary of
                Just apiary ->
                    apiary.name

                Nothing ->
                    "Pasieka"

        cardBg =
            if model.shell.darkMode then
                "#17231b"

            else
                "#f0fdf4"

        textColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333"

        headingColor =
            if model.shell.darkMode then
                "#ffffff"

            else
                "#2c3e50"

        inputBg =
            if model.shell.darkMode then
                "#2a2a2a"

            else
                "white"

        inputColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333"

        inputBorder =
            if model.shell.darkMode then
                "1px solid #444"

            else
                "1px solid #ccc"

        filteredNotes =
            NoteTags.filterNotes model.hiveDetail.noteTagFilter model.data.notes
    in
    case maybeHive of
        Just hive ->
            let
                availableTabs =
                    DetailTabs.availableHiveDetailTabs model hive

                activeTab =
                    DetailTabs.effectiveHiveDetailTab model hive

                apiaryMethod =
                    maybeApiary
                        |> Maybe.map .varroaMonitoringMethod
                        |> Maybe.withDefault "osyp"
            in
            Ui.card []
                [ Ui.pageHeader
                    [ Ui.backButton [] (NavigateBack (HiveListView { apiaryId = actualApiaryId, apiaryName = apiaryName })) t.back
                    , h2 [ class "text-2xl font-bold", style "margin" "0", style "color" headingColor ] [ text (t.localize "Karta ula: " ++ apiaryName ++ "/" ++ hive.name) ]
                    ]
                    []
                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px" ]
                    [ hiveDetailTabsBar t model availableTabs activeTab
                    , case activeTab of
                        StateTab ->
                            div []
                                [
                                hiveStateByTypeView t model hive actualApiaryId headingColor textColor
                                , hiveActionsSection t a hive actualApiaryId user model
                                , actionPopupView t a hive actualApiaryId user model
                                , hr [] []
                                , notesSectionView t model actualApiaryId info.hiveId user headingColor filteredNotes
                                ]

                        QueenTab ->
                            queenView t model hive actualApiaryId headingColor inputBg inputColor inputBorder

                        WorkFrameTab ->
                            div []
                                [ workFramePanel t model hive actualApiaryId
                                , specialNotesView t model hive actualApiaryId WorkFrameTab
                                ]

                        VarroaTab ->
                            div []
                                [ VarroaPanel.varroaMonitoringPanel t model hive actualApiaryId apiaryMethod
                                , specialNotesView t model hive actualApiaryId VarroaTab
                                ]

                        VarroaTreatmentTab ->
                            varroaTreatmentTabView t model hive actualApiaryId headingColor

                        EvaluationTab ->
                            div [ attribute "data-testid" "hive-evaluation-section" ]
                                [ h3 [ style "color" headingColor ] [ text (t.localize "Przegląd do oceny") ]
                                , BreedingEvaluationForm.breedingEvaluationFormView t model actualApiaryId hive user
                                , specialNotesView t model hive actualApiaryId EvaluationTab
                                ]

                        PollenTab ->
                            pollenTabView t model hive actualApiaryId headingColor

                        FeedingWinteringTab ->
                            FeedingWintering.feedingWinteringTabView t model hive actualApiaryId headingColor

                        SettingsTab ->
                            settingsView t model hive actualApiaryId headingColor inputBg inputColor inputBorder
                    ]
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


hiveDetailTabsBar : HiveDetailTranslations -> Model -> List HiveDetailTab -> HiveDetailTab -> Html Msg
hiveDetailTabsBar t model availableTabs activeTab =
    div [ attribute "data-testid" "hive-detail-tabs", class "flex flex-wrap gap-2" ]
        (List.map (hiveDetailTabButton t model activeTab) availableTabs)


hiveDetailTabButton : HiveDetailTranslations -> Model -> HiveDetailTab -> HiveDetailTab -> Html Msg
hiveDetailTabButton t model activeTab tab =
    let
        ( testId, labelKey ) =
            case tab of
                StateTab ->
                    ( "hive-detail-tab-state", "Stan ula i notatki" )

                QueenTab ->
                    ( "hive-detail-tab-queen", "Matka" )

                WorkFrameTab ->
                    ( "hive-detail-tab-work-frame", "Ramka pracy" )

                VarroaTab ->
                    ( "hive-detail-tab-varroa", "Monitorowanie warrozy" )

                VarroaTreatmentTab ->
                    ( "hive-detail-tab-varroa-treatment", "Zwalczanie Warrozy" )

                EvaluationTab ->
                    ( "hive-detail-tab-evaluation", "Ocena" )

                PollenTab ->
                    ( "hive-detail-tab-pollen", "Poławianie pyłku" )

                FeedingWinteringTab ->
                    ( "hive-detail-tab-feeding-wintering", if t.isEnglish then "Feeding & wintering" else "Karmienie i zimowla" )

                SettingsTab ->
                    ( "hive-detail-tab-settings", "Ustawienia" )

        isActive =
            tab == activeTab
    in
    button
        [ onClick (SetHiveDetailTab tab)
        , attribute "data-testid" testId
        , attribute "aria-selected"
            (if isActive then
                "true"

             else
                "false"
            )
        , type_ "button"
        , class
            ("ui-tab px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer min-h-11 "
                ++ (if isActive then
                        "bg-emerald-700 text-white shadow-sm"

                    else if model.shell.darkMode then
                        "bg-emerald-900/30 text-emerald-300 hover:bg-emerald-900/50 border border-emerald-800"

                    else
                        "bg-emerald-100 text-emerald-800 hover:bg-emerald-200 border border-emerald-300"
                   )
            )
        ]
        [ text (t.localize labelKey) ]


customBreedLineOption : HiveDetailTranslations -> Model -> Hive -> List (Html msg)
customBreedLineOption t model hive =
    if String.trim hive.queen.breedLine /= "" && not (List.member hive.queen.breedLine model.config.breedLines) then
        [ option [ value hive.queen.breedLine, selected True ] [ text hive.queen.breedLine ] ]

    else
        []


breedLineSelectOptions : HiveDetailTranslations -> Model -> Hive -> List (Html msg)
breedLineSelectOptions t model hive =
    let
        base =
            option [ value "", selected (hive.queen.breedLine == "") ] [ text (t.localize "Brak linii") ]
                :: List.map (\line -> option [ value line, selected (hive.queen.breedLine == line) ] [ text line ]) model.config.breedLines
    in
    base ++ customBreedLineOption t model hive


queenView : HiveDetailTranslations -> Model -> Hive -> String -> String -> String -> String -> String -> Html Msg
queenView t model hive actualApiaryId headingColor inputBg inputColor inputBorder =
    let
        selectOptions =
            breedLineSelectOptions t model hive
    in
    div []
        [ h3 [ style "color" headingColor ] [ text (t.localize "Matka Pszczela") ]
        , label [] [ text (t.localize "Obecność Opalitka:") ]
        , select [ attribute "data-testid" "hive-queen-has-opalit", onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.hasOpalit" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
            [ option [ value "true", selected hive.queen.hasOpalit ] [ text (t.localize "Tak (Opalitka)") ]
            , option [ value "false", selected (not hive.queen.hasOpalit) ] [ text (t.localize "Nie / Czarny opalitek") ]
            ]
        , label [] [ text (t.localize "Linia matki pszczelnej:") ]
        , select [ attribute "data-testid" "hive-queen-breed-line", value hive.queen.breedLine, onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.breedLine" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
            selectOptions
        , if hive.queen.hasOpalit then
            div []
                [ label [] [ text (t.localize "Kolor Opalitka:") ]
                , select [ attribute "data-testid" "hive-queen-color", onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.color" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                    [ option [ value "Biały", selected (hive.queen.color == "Biały") ] [ text (t.localize "Biały") ]
                    , option [ value "Żółty", selected (hive.queen.color == "Żółty") ] [ text (t.localize "Żółty") ]
                    , option [ value "Czerwony", selected (hive.queen.color == "Czerwony") ] [ text (t.localize "Czerwony") ]
                    , option [ value "Zielony", selected (hive.queen.color == "Zielony") ] [ text (t.localize "Zielony") ]
                    , option [ value "Niebieski", selected (hive.queen.color == "Niebieski") ] [ text (t.localize "Niebieski") ]
                    , option [ value "Czarny", selected (hive.queen.color == "Czarny") ] [ text (t.localize "Czarny") ]
                    ]
                , label [] [ text (t.localize "Numer Opalitka:") ]
                , input [ attribute "data-testid" "hive-queen-number", type_ "text", value hive.queen.number, onInput (\val -> UpdateHiveField actualApiaryId hive.id "queen.number" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                ]

          else
            text (t.localize "")
        ]


settingsView : HiveDetailTranslations -> Model -> Hive -> String -> String -> String -> String -> String -> Html Msg
settingsView t model hive actualApiaryId headingColor inputBg inputColor inputBorder =
    let
        workFrameToggle =
            label [ style "margin-top" "5px", style "margin-bottom" "12px", style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-weight" "bold" ]
                [ input [ type_ "checkbox", checked hive.usesWorkFrame, onCheck (\_ -> ToggleWorkFrame actualApiaryId hive.id), attribute "data-testid" "work-frame-toggle", id "detailUsesWorkFrameCheck" ] []
                , span [] [ text (t.localize "Używa ramki pracy") ]
                ]

        varroaToggle =
            label [ class "flex min-h-11 items-center gap-3 font-semibold" ]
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

        evaluationToggle =
            label [ class "flex min-h-11 items-center gap-3 font-semibold" ]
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

        functionToggles =
            [ workFrameToggle ]
                ++ (if model.config.enableVarroaMonitoring then
                        [ varroaToggle ]

                    else
                        [])
                ++ (if model.config.enableBreedingEvaluation then
                        [ evaluationToggle ]

                    else
                        [])
    in
    div []
        ([ div [ attribute "data-testid" "hive-function-toggles", class "flex flex-col gap-1" ] functionToggles
         ,                             div []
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
                                                (List.map (\ft -> option [ value ft, selected (hive.frameType == ft) ] [ text ft ]) model.config.frameTypes)
                                            ]

                                      else if hive.hiveType == "lezak" then
                                        div []
                                            [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "broodFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.broodFrameType == ft) ] [ text ft ]) model.config.frameTypes)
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
                                                        (List.map (\ft -> option [ value ft, selected (hive.superFrameType == ft) ] [ text ft ]) model.config.frameTypes)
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
                                                (List.map (\ft -> option [ value ft, selected (hive.broodFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                            , label [] [ text (t.localize "Liczba ramek gniazdowych:") ]
                                            , input [ type_ "number", value (String.fromInt hive.broodFrameCount), onInput (\val -> UpdateHiveField actualApiaryId hive.id "broodFrameCount" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
                                            , label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                            , select [ onInput (\val -> UpdateHiveField actualApiaryId hive.id "superFrameType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                                                (List.map (\ft -> option [ value ft, selected (hive.superFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                            ]
                                    ]
         , Ui.fieldLabel (t.localize "Link do NFC:")
         , div [ class "ui-action-group", style "margin-bottom" "10px" ]
            [ input [ class Ui.inputClass, type_ "text", value hive.nfcLink, placeholder (t.localize "Brak linku"), readonly True, style "flex" "1", style "min-width" "200px" ] []
            , Ui.actionButton Ui.Nfc [ onClick (CopyText hive.nfcLink) ] [ text (t.localize "📋 Kopiuj link do NFC") ]
            ]
         , if PollenAlert.enabledForHive model.data.apiaries hive then
            div []
                [ label [] [ text (t.localize "Poławiacz pyłku:") ]
                , select [ attribute "data-testid" "hive-pollen-trap-select", onInput (\val -> UpdatePollenTrap actualApiaryId hive.id val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                    [ option [ value "brak", selected (hive.pollenTrap == "brak") ] [ text (t.localize "Brak") ]
                    , option [ value "powałkowy", selected (hive.pollenTrap == "powałkowy") ] [ text (t.localize "Powałkowy") ]
                    , option [ value "dennicowy", selected (hive.pollenTrap == "dennicowy") ] [ text (t.localize "Dennicowy") ]
                    ]
                ]

           else
            text ""
         ]
        )


pollenTabView : HiveDetailTranslations -> Model -> Hive -> String -> String -> Html Msg
pollenTabView t model hive actualApiaryId headingColor =
    let
        effectiveDate =
            if String.trim model.commercialHive.pollenFormDate == "" then
                model.shell.currentDate

            else
                model.commercialHive.pollenFormDate

        errorView =
            case model.commercialHive.pollenFormError of
                Just err ->
                    div
                        [ style "color" "#dc2626"
                        , style "font-size" "14px"
                        , style "margin-top" "6px"
                        , attribute "data-testid" "pollen-form-error"
                        , attribute "role" "alert"
                        ]
                        [ text (t.localize err) ]

                Nothing ->
                    text ""
    in
    div [ attribute "data-testid" "hive-pollen-tab", style "display" "flex", style "flex-direction" "column", style "gap" "12px" ]
        [ h3 [ style "color" headingColor, style "margin" "0" ] [ text (t.localize "Poławianie pyłku") ]
        , p [ style "margin" "0", style "font-size" "14px" ] [ text (t.localize "Zapisuj pobrania pyłku. Każde pobranie pojawia się na liście poniżej, na wykresie pasieki oraz resetuje alert opróżnienia poławiacza.") ]
        , div [ attribute "data-testid" "pollen-form" ]
            [ label [ class "ui-label", style "display" "block", style "margin-bottom" "4px" ] [ text (t.localize "Data pobrania pyłku") ]
            , input
                [ class Ui.inputClass
                , type_ "date"
                , value effectiveDate
                , attribute "max" model.shell.currentDate
                , onInput UpdatePollenFormDate
                , attribute "data-testid" "pollen-form-date"
                , attribute "aria-label" (t.localize "Data pobrania pyłku")
                , style "margin-bottom" "10px"
                ]
                []
            , label [ class "ui-label", style "display" "block", style "margin-bottom" "4px" ] [ text (t.localize "Szacowana ilość pyłku (g)") ]
            , input
                [ class Ui.inputClass
                , type_ "text"
                , attribute "inputmode" "decimal"
                , value model.commercialHive.pollenFormGrams
                , onInput UpdatePollenFormGrams
                , attribute "data-testid" "pollen-form-grams"
                , attribute "aria-label" (t.localize "Szacowana ilość pyłku (g)")
                , placeholder (t.localize "np. 250")
                , style "margin-bottom" "10px"
                ]
                []
            , errorView
            , Ui.actionButton Ui.Save
                [ onClick (SubmitPollenCollection actualApiaryId hive.id)
                , attribute "data-testid" "pollen-form-save"
                , disabled model.commercialHive.pollenSaving
                , style "margin-top" "10px"
                ]
                [ text (t.localize "Zapisz pobranie") ]
            ]
        , specialNotesView t model hive actualApiaryId PollenTab
        ]


varroaTreatmentTabView : HiveDetailTranslations -> Model -> Hive -> String -> String -> Html Msg
varroaTreatmentTabView t model hive actualApiaryId headingColor =
    let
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
                "#555555"

            else
                "#cccccc"

        panelBg =
            if model.shell.darkMode then
                "#1e1e1e"

            else
                "#f8f9fa"

        panelBorder =
            if model.shell.darkMode then
                "#333333"

            else
                "#e5e7eb"

        effectiveDateFrom =
            if String.trim model.hiveDetail.varroaTreatmentDateFrom == "" then
                model.shell.currentDate

            else
                model.hiveDetail.varroaTreatmentDateFrom

        isRange =
            VarroaTreatmentForm.usesDateRange model.hiveDetail.varroaTreatmentType

        maybeUnit =
            VarroaTreatmentForm.amountUnit model.hiveDetail.varroaTreatmentType

        typeButton treatmentType =
            let
                isSelected =
                    model.hiveDetail.varroaTreatmentType == treatmentType

                key =
                    VarroaTreatmentForm.treatmentTypeKey treatmentType

                labelText =
                    VarroaTreatmentForm.treatmentTypeLabel t.isEnglish treatmentType
            in
            button
                [ type_ "button"
                , onClick (SetVarroaTreatmentType treatmentType)
                , attribute "data-testid" ("varroa-treatment-type-" ++ key)
                , attribute "aria-pressed"
                    (if isSelected then
                        "true"

                     else
                        "false"
                    )
                , class
                    ("px-3 py-2 rounded-lg text-sm font-medium border transition-colors cursor-pointer min-h-11 "
                        ++ (if isSelected then
                                "bg-blue-600 text-white border-blue-600 dark:bg-blue-500 dark:border-blue-500"

                            else
                                "bg-white text-gray-800 border-gray-300 hover:bg-gray-100 dark:bg-zinc-800 dark:text-gray-200 dark:border-zinc-600 dark:hover:bg-zinc-700"
                           )
                    )
                ]
                [ text labelText ]

        fieldErrorView testId maybeErr =
            case maybeErr of
                Just err ->
                    p
                        [ attribute "data-testid" testId
                        , attribute "role" "alert"
                        , class "text-sm text-red-600 dark:text-red-400 mt-1 mb-2"
                        ]
                        [ text err ]

                Nothing ->
                    text ""
    in
    div [ attribute "data-testid" "hive-varroa-treatment-section" ]
        [ div
            [ attribute "data-testid" "varroa-treatment-form"
            , class "rounded-xl p-4 border mb-4"
            , style "background" panelBg
            , style "border-color" panelBorder
            ]
            [ h3 [ style "color" headingColor, style "margin-top" "0", style "margin-bottom" "12px" ]
                [ text (t.localize "Zabieg") ]
            , div [ class "mb-4" ]
                [ label [ class "block text-sm font-medium mb-2" ]
                    [ text (t.localize "Rodzaj zabiegu:") ]
                , div [ class "flex flex-wrap gap-2" ]
                    (List.map typeButton VarroaTreatmentForm.allTreatmentTypes)
                ]
            , div [ class "grid grid-cols-1 sm:grid-cols-2 gap-3 mb-3" ]
                [ div []
                    [ label [ for "varroa-treatment-date-from", class "block text-sm font-medium mb-1" ]
                        [ text
                            (if isRange then
                                t.localize "Data od:"

                             else
                                t.localize "Data zabiegu:"
                            )
                        ]
                    , input
                        [ id "varroa-treatment-date-from"
                        , type_ "date"
                        , value effectiveDateFrom
                        , onInput UpdateVarroaTreatmentDateFrom
                        , attribute "data-testid" "varroa-treatment-date-from"
                        , class "w-full p-2.5 rounded-lg border min-h-11"
                        , style "background" inputBg
                        , style "color" inputColor
                        , style "border-color" inputBorder
                        ]
                        []
                    , fieldErrorView "varroa-treatment-error-date-from" model.hiveDetail.varroaTreatmentErrors.dateFrom
                    ]
                , if isRange then
                    div []
                        [ label [ for "varroa-treatment-date-to", class "block text-sm font-medium mb-1" ]
                            [ text (t.localize "Data do:") ]
                        , input
                            [ id "varroa-treatment-date-to"
                            , type_ "date"
                            , value model.hiveDetail.varroaTreatmentDateTo
                            , onInput UpdateVarroaTreatmentDateTo
                            , attribute "data-testid" "varroa-treatment-date-to"
                            , class "w-full p-2.5 rounded-lg border min-h-11"
                            , style "background" inputBg
                            , style "color" inputColor
                            , style "border-color" inputBorder
                            ]
                            []
                        , fieldErrorView "varroa-treatment-error-date-to" model.hiveDetail.varroaTreatmentErrors.dateTo
                        ]

                  else
                    text ""
                ]
            , case maybeUnit of
                Just unit ->
                    div [ class "mb-3 max-w-xs" ]
                        [ label [ for "varroa-treatment-amount", class "block text-sm font-medium mb-1" ]
                            [ text (t.localize "Ilość użytego środka" ++ " (" ++ unit ++ "):") ]
                        , input
                            [ id "varroa-treatment-amount"
                            , type_ "text"
                            , attribute "inputmode" "decimal"
                            , value model.hiveDetail.varroaTreatmentAmount
                            , onInput UpdateVarroaTreatmentAmount
                            , placeholder (if unit == "g" then "np. 2,5" else "np. 150")
                            , attribute "data-testid" "varroa-treatment-amount"
                            , class "w-full p-2.5 rounded-lg border min-h-11"
                            , style "background" inputBg
                            , style "color" inputColor
                            , style "border-color" inputBorder
                            ]
                            []
                        , fieldErrorView "varroa-treatment-error-amount" model.hiveDetail.varroaTreatmentErrors.amount
                        ]

                Nothing ->
                    text ""
            , Ui.actionButton Ui.Save
                [ onClick (SubmitVarroaTreatment actualApiaryId hive.id)
                , attribute "data-testid" "varroa-treatment-save"
                , disabled model.hiveDetail.varroaTreatmentSaving
                , style "margin-top" "8px"
                ]
                [ text (t.localize "Zapisz zabieg") ]
            ]
        , specialNotesView t model hive actualApiaryId VarroaTreatmentTab
        ]


specialNotesView : HiveDetailTranslations -> Model -> Hive -> String -> HiveDetailTab -> Html Msg
specialNotesView t model hive apiaryId tab =
    let
        slotMatches =
            model.hiveDetail.hiveSpecialNotesHiveId == hive.id && model.hiveDetail.hiveSpecialNotesKind == Just tab

        fetchedNotes =
            if slotMatches then
                case model.hiveDetail.hiveSpecialNotesStatus of
                    SpecialNotesLoaded notes ->
                        notes

                    _ ->
                        []

            else
                []

        mergedNotes =
            DetailTabs.mergeSpecialNotes tab fetchedNotes model.data.notes

        headingKey =
            case tab of
                WorkFrameTab ->
                    "Wycięcia ramki pracy"

                VarroaTab ->
                    "Pomiary warrozy"

                VarroaTreatmentTab ->
                    "Historia zabiegów"

                EvaluationTab ->
                    "Przeglądy oceny"

                PollenTab ->
                    "Historia pobrań pyłku"

                _ ->
                    ""

        emptyKey =
            case tab of
                WorkFrameTab ->
                    "Brak zapisanych wycięć ramki pracy."

                VarroaTab ->
                    "Brak zapisanych pomiarów warrozy."

                VarroaTreatmentTab ->
                    "Brak zapisanych zabiegów leczenia warrozy."

                EvaluationTab ->
                    "Brak zapisanych przeglądów oceny."

                PollenTab ->
                    "Brak zapisanych pobrań pyłku."

                _ ->
                    ""

        isFailed =
            slotMatches
                && (case model.hiveDetail.hiveSpecialNotesStatus of
                        SpecialNotesFailed _ ->
                            True

                        _ ->
                            False
                   )

        isLoading =
            not slotMatches
                || (case model.hiveDetail.hiveSpecialNotesStatus of
                        SpecialNotesLoading ->
                            True

                        _ ->
                            False
                   )

        statusView =
            if isFailed then
                div [ attribute "data-testid" "hive-special-notes-error", attribute "role" "alert" ]
                    [ p [ style "margin" "0 0 8px 0" ] [ text (t.localize "Nie udało się wczytać listy notatek.") ]
                    , Ui.actionButton Ui.Secondary [ onClick RetryHiveSpecialNotes, attribute "data-testid" "hive-special-notes-retry" ] [ text (t.localize "Ponów") ]
                    ]

            else if isLoading then
                p [ attribute "data-testid" "hive-special-notes-loading", attribute "role" "status" ]
                    [ text (t.localize "Ładowanie listy notatek…") ]

            else
                text ""

        listView =
            if List.isEmpty mergedNotes && not isFailed && not isLoading then
                [ p [ attribute "data-testid" "hive-special-notes-empty", attribute "role" "status" ] [ text (t.localize emptyKey) ] ]

            else
                List.map
                    (\note ->
                        if tab == VarroaTreatmentTab then
                            varroaTreatmentHistoryItemView t apiaryId hive.id model note

                        else
                            noteItemView t apiaryId hive.id model note
                    )
                    mergedNotes
    in
    div [ attribute "data-testid" "hive-special-notes", style "margin-top" "20px" ]
        ([ h3 [ style "margin-top" "0" ] [ text (t.localize headingKey) ]
         , statusView
         ]
            ++ listView
        )


varroaTreatmentHistoryItemView : HiveDetailTranslations -> String -> String -> Model -> Note -> Html Msg
varroaTreatmentHistoryItemView t apiaryId hiveId model note =
    let
        stripsFooter =
            case VarroaTreatmentForm.parseNote note of
                Just parsed ->
                    if parsed.treatmentType == VarroaTreatmentForm.Strips then
                        if parsed.stripsRemoved then
                            div
                                [ attribute "data-testid" "varroa-treatment-strips-removed"
                                , class "mt-2 mb-3 inline-flex items-center px-3 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800 dark:bg-emerald-900/40 dark:text-emerald-200"
                                ]
                                [ text (t.localize "Wyjęte: " ++ parsed.stripsRemovedDate) ]

                        else
                            div [ class "mt-2 mb-3" ]
                                [ Ui.actionButton Ui.Secondary
                                    [ onClick (MarkStripsRemoved apiaryId hiveId note)
                                    , attribute "data-testid" "varroa-treatment-remove-strips"
                                    ]
                                    [ text (t.localize "Odnotuj wyjęcie pasków") ]
                                ]

                    else
                        text ""

                Nothing ->
                    text ""
    in
    div [ attribute "data-testid" "varroa-treatment-history-item" ]
        [ noteItemView t apiaryId hiveId model note
        , stripsFooter
        ]






notesSectionView : HiveDetailTranslations -> Model -> String -> String -> User -> String -> List Note -> Html Msg
notesSectionView t model actualApiaryId hiveId user headingColor filteredNotes =
    div []
        [                     h3 [ style "color" headingColor ] [ text (t.localize "Notatki") ]
    , div [ style "margin-bottom" "15px" ]
        [ textarea [ class Ui.textareaClass, value model.hiveDetail.newNoteText, onInput UpdateNewNoteText, placeholder (t.localize "Wpisz notatkę lub użyj dyktowania głosowego...") ] []
        , div [ class "ui-action-group", style "margin-top" "10px" ]
            [ Ui.actionButton Ui.Voice
                [ onClick (StartSpeechDictation actualApiaryId hiveId user.uid user.email) ]
                [ text
                    (if model.hiveDetail.isDictating then
                        t.localize "⏹ Zakończ"
    
                     else
                        t.localize "🎤 Dyktuj"
                    )
                ]
            , Ui.actionButton Ui.Save [ onClick (SubmitSaveNote actualApiaryId hiveId model.hiveDetail.newNoteText user.uid user.email) ] [ text (t.localize "Zapisz Notatkę") ]
            , Ui.actionButton Ui.Secondary [ onClick (SubmitHiveSnapshot actualApiaryId hiveId user), title (t.localize "Zapisz pełny stan ula jako notatkę") ] [ text (t.localize "📸 Zrzut Ula") ]
            ]
        ]
    , noteTagFilterBar t model
    , div []
        (if List.isEmpty filteredNotes && model.hiveDetail.noteTagFilter /= Nothing then
            [ div [ class "note-tag-empty", attribute "data-testid" "note-tag-empty", attribute "role" "status" ]
                [ text (t.localize "Brak notatek z tym tagiem")
                , button [ type_ "button", class "note-tag-chip", attribute "data-testid" "note-tag-filter-clear", onClick (SetNoteTagFilter Nothing) ] [ text (t.localize "Wszystkie") ]
                ]
            ]
    
         else
            List.map (noteItemView t actualApiaryId hiveId model) filteredNotes
        )
    , if model.data.notesHasMore then
        div [ class "ui-action-group", style "margin-top" "10px" ]
            [ Ui.actionButton Ui.Secondary [ onClick LoadMoreNotes, attribute "data-testid" "load-more-notes" ] [ text (t.localize "Pokaż więcej") ] ]
    
      else
        text ""
        ]

hiveStateByTypeView : HiveDetailTranslations -> Model -> Hive -> String -> String -> String -> Html Msg
hiveStateByTypeView t model hive actualApiaryId headingColor textColor =
    if hive.hiveType == "korpusowy" then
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
                    (if model.shell.darkMode then
                        "#242424"
    
                     else
                        "#fdfefe"
                    )
                , style "border"
                    ("1px solid "
                        ++ (if model.shell.darkMode then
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
                        (if model.shell.darkMode then
                            "#242424"
    
                         else
                            "#fdfefe"
                        )
                    , style "border"
                        ("1px solid "
                            ++ (if model.shell.darkMode then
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
                        (if model.shell.darkMode then
                            "#242424"
    
                         else
                            "#fdfefe"
                        )
                    , style "border"
                        ("1px solid "
                            ++ (if model.shell.darkMode then
                                    "#444"
    
                                else
                                    "#dcdde1"
                               )
                        )
                    , style "padding" "14px"
                    , style "border-radius" "6px"
                    , style "margin-bottom" "15px"
                    , style "color"
                        (if model.shell.darkMode then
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
                    (if model.shell.darkMode then
                        "#242424"
    
                     else
                        "#fdfefe"
                    )
                , style "border"
                    ("1px solid "
                        ++ (if model.shell.darkMode then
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
                    (if model.shell.darkMode then
                        "#242424"
    
                     else
                        "#fdfefe"
                    )
                , style "border"
                    ("1px solid "
                        ++ (if model.shell.darkMode then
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

hiveActionsSection : HiveDetailTranslations -> HiveActionsTranslations -> Hive -> String -> User -> Model -> Html Msg
hiveActionsSection t a hive apiaryId user model =
    let
        headingColor =
            if model.shell.darkMode then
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
        [ h3 [ style "color" headingColor ] [ text (a.localize "Szybka notatka") ]
        , div [ class "ui-action-group", style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px" ]
            (List.map
                (\( action, testId ) ->
                    let
                        label =
                            hiveActionLabel model.shell.language action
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
                ++ (if PollenAlert.enabledForHive model.data.apiaries hive && String.trim hive.pollenTrap /= "" && hive.pollenTrap /= "brak" then
                        [ Ui.actionButton Ui.Primary
                            [ onClick (QuickPollenCollection apiaryId hive.id)
                            , attribute "data-testid" "hive-action-pobrano-pylek"
                            , style "min-width" "140px"
                            , style "padding" "10px 16px"
                            , style "font-size" "15px"
                            ]
                            [ text (a.localize "Pobrano pyłek") ]
                        ]

                    else
                        []
                   )
                ++ [ weatherControlsView t model "note" apiaryId ]
            )
        ]


actionPopupView : HiveDetailTranslations -> HiveActionsTranslations -> Hive -> String -> User -> Model -> Html Msg
actionPopupView t a hive apiaryId user model =
    case model.hiveDetail.actionPopup of
        Nothing ->
            text ""

        Just ( action, frameCount ) ->
            let
                title =
                    hiveActionLabel model.shell.language action ++ " – " ++ a.localize "Liczba ramek"

                errorHtml =
                    case model.hiveDetail.actionError of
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
