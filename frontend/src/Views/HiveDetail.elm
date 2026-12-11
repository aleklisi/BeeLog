module Views.HiveDetail exposing (hiveDetailView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Html.Keyed as Keyed
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import I18n exposing (Translations)
import Notes.Tags as NoteTags
import Ui.Components as Ui

hiveDetailView : Translations -> User -> { apiaryId : String, hiveId : String, hiveName : String } -> Model -> Html Msg
hiveDetailView t user info model =
    let
        maybeHive = List.head (List.filter (\h -> h.id == info.hiveId) model.hives)
        actualApiaryId = case maybeHive of
            Just hive -> if hive.apiaryId /= "" then hive.apiaryId else info.apiaryId
            Nothing -> info.apiaryId
        maybeApiary = List.head (List.filter (\a -> a.id == actualApiaryId) model.apiaries)
        apiaryName = case maybeApiary of
            Just a -> a.name
            Nothing -> "Pasieka"
        cardBg = if model.darkMode then "#17231b" else "#f0fdf4"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
        headingColor = if model.darkMode then "#ffffff" else "#2c3e50"
        inputBg = if model.darkMode then "#2a2a2a" else "white"
        inputColor = if model.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.darkMode then "1px solid #444" else "1px solid #ccc"
        filteredNotes = NoteTags.filterNotes model.noteTagFilter model.notes
    in
    case maybeHive of
        Just hive ->
            Ui.card []
                [ Ui.pageHeader
                    [ Ui.backButton [] (NavigateBack (HiveListView { apiaryId = actualApiaryId, apiaryName = apiaryName })) t.back
                    , h2 [ style "margin" "0", style "color" headingColor ] [ text (t.localize "Karta Ula: " ++ hive.name) ]
                    ]
                    []
                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", style "margin-bottom" "20px" ]
                    [ Ui.collapsibleSection model.darkMode "hive-section-settings" (t.localize "Ustawienia") (List.member "settings" model.expandedHiveSections) (ToggleHiveSection "settings")
                        (List.concat
                        [ [ div []
                        [ h3 [ style "color" headingColor ] [ text (if t.hive == "Hive" then "Technical data" else "Dane Techniczne") ]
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
                                    [ input [ type_ "checkbox", checked hive.hasSuper, onCheck (\b -> UpdateHiveField actualApiaryId hive.id "hasSuper" (if b then "true" else "false")), id "detailHasSuperCheck" ] []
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
                        ])
                    ]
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
                            [ Keyed.node "div" []
                                (List.map
                                    (\korpus -> ( korpus.id, korpusItemView t actualApiaryId hive.id (List.length hive.korpusy) model korpus ))
                                    hive.korpusy
                                )
                            ]
                        ]
                  else if hive.hiveType == "lezak" then
                    div []
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Konfiguracja Gniazda i Nadstawek") ]
                        , div [ style "background" (if model.darkMode then "#242424" else "#fdfefe"), style "border" ("1px solid " ++ (if model.darkMode then "#444" else "#dcdde1")), style "padding" "14px", style "border-radius" "6px", style "margin-bottom" "10px", style "color" textColor ]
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
                            div [ style "background" (if model.darkMode then "#242424" else "#fdfefe"), style "border" ("1px solid " ++ (if model.darkMode then "#444" else "#dcdde1")), style "padding" "14px", style "border-radius" "6px", style "margin-bottom" "15px", style "color" textColor ]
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
                            div [ style "background" (if model.darkMode then "#242424" else "#fdfefe"), style "border" ("1px solid " ++ (if model.darkMode then "#444" else "#dcdde1")), style "padding" "14px", style "border-radius" "6px", style "margin-bottom" "15px", style "color" (if model.darkMode then "#aaa" else "#777") ]
                                [ p [ style "margin" "0", style "font-style" "italic" ] [ text (t.localize "Brak nadstawki (zaznacz pole „Czy jest nadstawka” w Danych Technicznych powyżej, aby dodać).") ] ]
                        ]
                  else
                    div []
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Konfiguracja Gniazda i Nadstawek") ]
                        , div [ style "background" (if model.darkMode then "#242424" else "#fdfefe"), style "border" ("1px solid " ++ (if model.darkMode then "#444" else "#dcdde1")), style "padding" "14px", style "border-radius" "6px", style "margin-bottom" "10px", style "color" textColor ]
                            [ p [ style "font-weight" "bold", style "margin-top" "0" ] [ text (t.localize "Gniazdo:") ]
                            , p [] [ text (t.localize "Ramka: " ++ hive.broodFrameType ++ t.localize " | Liczba ramek: " ++ String.fromInt hive.broodFrameCount) ]
                            ]
                        , div [ style "background" (if model.darkMode then "#242424" else "#fdfefe"), style "border" ("1px solid " ++ (if model.darkMode then "#444" else "#dcdde1")), style "padding" "14px", style "border-radius" "6px", style "margin-bottom" "15px", style "color" textColor ]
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
                , hr [] []
                , h3 [ style "color" headingColor ] [ text (t.localize "Notatki") ]
                , div [ style "margin-bottom" "15px" ]
                    [ textarea [ class Ui.textareaClass, value model.newNoteText, onInput UpdateNewNoteText, placeholder (t.localize "Wpisz notatkę lub użyj dyktowania głosowego...") ] []
                    , div [ class "ui-action-group", style "margin-top" "10px" ]
                        [ Ui.actionButton Ui.Voice
                            [ onClick (StartSpeechDictation actualApiaryId info.hiveId user.uid user.email) ]
                            [ text (if model.isDictating then t.localize "⏹ Zakończ" else t.localize "🎤 Dyktuj") ]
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
            div [] [ text (if t.hive == "Hive" then "Loading hive..." else "Ładowanie ula...") ]

noteTagLabel : Translations -> String -> String
noteTagLabel t tag =
    case NoteTags.resolveTag tag of
        Just "warroza" ->
            t.localize "Warroza"

        Just "karmienie" ->
            t.localize "Karmienie"

        Just "matka" ->
            t.localize "Matka"

        Just "przeglad" ->
            t.localize "Przegląd"

        Just "leczenie" ->
            t.localize "Leczenie"

        Just key ->
            key

        Nothing ->
            tag


noteTagPickerView : Translations -> String -> String -> Note -> Html Msg
noteTagPickerView t apiaryId hiveId note =
    let
        available =
            List.filter (\key -> not (NoteTags.containsTag key note.tags)) NoteTags.predefinedTags

        optionButton key =
            button
                [ type_ "button"
                , class ("note-tag-chip " ++ NoteTags.tagColorClass key)
                , onClick (AddTagToNote apiaryId hiveId note.id key)
                , attribute "data-testid" "note-tag-picker-option"
                , attribute "data-note-tag" key
                ]
                [ text (noteTagLabel t key) ]

        emptyView =
            if List.isEmpty available then
                [ span [ class "note-tag-picker-empty" ] [ text (t.localize "Wszystkie tagi dodane") ] ]

            else
                []
    in
    div [ class "note-tag-picker", attribute "data-testid" "note-tag-picker" ]
        (List.map optionButton available
            ++ emptyView
            ++ [ button
                    [ type_ "button"
                    , class "note-tag-picker-close"
                    , attribute "aria-label" (t.localize "Zamknij listę tagów")
                    , onClick (ToggleNoteTagPicker note.id)
                    , attribute "data-testid" "note-tag-picker-close"
                    ]
                    [ text "×" ]
               ]
        )


noteTagFilterBar : Translations -> Model -> Html Msg
noteTagFilterBar t model =
    let
        tags =
            NoteTags.distinctTags model.notes

        isActive tag =
            case model.noteTagFilter of
                Just filterTag ->
                    NoteTags.canonicalTag filterTag == NoteTags.canonicalTag tag

                Nothing ->
                    False

        filterButton tag =
            button
                [ type_ "button"
                , class ("note-tag-chip " ++ NoteTags.tagColorClass tag ++ (if isActive tag then " is-selected" else ""))
                , attribute "aria-pressed" (if isActive tag then "true" else "false")
                , onClick (SetNoteTagFilter (if isActive tag then Nothing else Just tag))
                , attribute "data-testid" "note-tag-filter-chip"
                , attribute "data-note-tag" tag
                ]
                [ text (noteTagLabel t tag) ]
    in
    if List.isEmpty tags && model.noteTagFilter == Nothing then
        text ""

    else
        div [ class "note-tag-filter-bar", attribute "data-testid" "note-tag-filter-bar" ]
            ([ span [ class "note-tag-filter-label" ] [ text (t.localize "Filtruj:") ]
             , button
                [ type_ "button"
                , class ("note-tag-chip" ++ (if model.noteTagFilter == Nothing then " is-selected" else ""))
                , attribute "aria-pressed" (if model.noteTagFilter == Nothing then "true" else "false")
                , onClick (SetNoteTagFilter Nothing)
                , attribute "data-testid" "note-tag-filter-all"
                ]
                [ text (t.localize "Wszystkie") ]
             ]
                ++ List.map filterButton tags
            )


noteItemView : Translations -> String -> String -> Model -> Note -> Html Msg
noteItemView t apiaryId hiveId model note =
    let
        isEditing = model.editingNoteId == Just note.id
        cardBg = if model.darkMode then "#1f3326" else "#ecfccb"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
        inputBg = if model.darkMode then "#2a2a2a" else "white"
        inputColor = if model.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.darkMode then "1px solid #444" else "1px solid #ccc"
    in
    Ui.subcard [ style "margin-bottom" "10px", style "border-left" "4px solid #27ae60" ]
        (if isEditing then
            [ textarea [ class Ui.textareaClass, value model.editNoteText, onInput UpdateEditNoteText, style "margin-bottom" "8px" ] []
            , Ui.formActions
                [ Ui.actionButton Ui.Secondary [ onClick CancelEditNote ] [ text (t.localize "Anuluj") ]
                , Ui.actionButton Ui.Save [ onClick (SubmitUpdateNote apiaryId hiveId note.id) ] [ text (t.localize "Zapisz") ]
                ]
            ]
         else
            [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "4px", style "flex-wrap" "wrap", style "gap" "8px" ]
                [ span [ style "font-size" "12px", style "color" (if model.darkMode then "#95a5a6" else "#7f8c8d") ] [ text (note.authorEmail ++ " (" ++ note.timestamp ++ ")") ]
                , Ui.itemActions
                    [ Ui.compactButton Ui.Primary [ onClick (StartEditNote note), title (t.localize "Edytuj"), attribute "aria-label" (t.localize "Edytuj") ] [ text (t.localize "✏️") ]
                    , Ui.compactButton Ui.Destructive [ onClick (SubmitDeleteNote apiaryId hiveId note.id), title (t.localize "Usuń"), attribute "aria-label" (t.localize "Usuń") ] [ text (t.localize "🗑️") ]
                    ]
                ]
            , div [ style "white-space" "pre-wrap", style "word-break" "break-word" ] [ text note.text ]
            , div [ class "note-tag-row", attribute "data-testid" "note-tag-row" ]
                [ button
                    [ type_ "button"
                    , class "note-tag-add-btn"
                    , attribute "aria-expanded" (if model.noteTagPickerNoteId == Just note.id then "true" else "false")
                    , attribute "aria-label" (t.localize "Dodaj tag")
                    , onClick (ToggleNoteTagPicker note.id)
                    , attribute "data-testid" "note-add-tag-button"
                    , attribute "data-note-id" note.id
                    ]
                    [ text "#" ]
                , span [ class "note-tag-chips" ]
                    (List.map
                        (\tag ->
                            let
                                label =
                                    noteTagLabel t tag
                            in
                            button
                                [ type_ "button"
                                , class ("note-tag-chip " ++ NoteTags.tagColorClass tag)
                                , attribute "aria-label" (t.localize "Usuń tag" ++ ": " ++ label)
                                , onClick (RemoveTagFromNote apiaryId hiveId note.id tag)
                                , attribute "data-testid" ("note-tag-" ++ tag)
                                , attribute "data-note-tag" tag
                                ]
                                [ text label ]
                        )
                        note.tags
                    )
                ]
            , if model.noteTagPickerNoteId == Just note.id then
                noteTagPickerView t apiaryId hiveId note

              else
                text ""
            ]
        )


workFramePanel : Translations -> Model -> Hive -> String -> Html Msg
workFramePanel t model hive apiaryId =
    let
        nextSection =
            nextWorkFrameSection hive.lastWorkFrameSection

        selectedSection =
            if model.workFrameSelectedSection >= 1 && model.workFrameSelectedSection <= 3 then
                model.workFrameSelectedSection

            else
                nextSection

        cutDate =
            if String.trim model.workFrameCutDate == "" then
                model.currentDate

            else
                model.workFrameCutDate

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
    in
    Ui.collapsibleSection
        model.darkMode
        "hive-section-work-frame"
        (t.localize "Ramka pracy")
        (List.member "work-frame" model.expandedHiveSections)
        (ToggleHiveSection "work-frame")
        [ div [ attribute "data-testid" "work-frame-panel" ]
            [ p [ style "margin-top" "0", style "font-weight" "bold", attribute "data-testid" "work-frame-next" ]
                [ text (t.localize "Kolejna sekcja do wycięcia: " ++ String.fromInt nextSection) ]
            , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (t.localize "Sekcja do wycięcia:") ]
            , select
                [ onInput (\val -> UpdateWorkFrameSection (Maybe.withDefault nextSection (String.toInt val)))
                , value (String.fromInt selectedSection)
                , attribute "data-testid" "work-frame-section"
                , style "width" "100%"
                , style "padding" "10px"
                , style "font-size" "16px"
                , style "margin-bottom" "10px"
                , style "background" inputBg
                , style "color" inputColor
                , style "border" inputBorder
                , style "box-sizing" "border-box"
                ]
                (List.map
                    (\section ->
                        option [ value (String.fromInt section), selected (selectedSection == section) ]
                            [ text (t.localize "Sekcja " ++ String.fromInt section) ]
                    )
                    [ 1, 2, 3 ]
                )
            , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (t.localize "Data wycięcia:") ]
            , input
                [ type_ "date"
                , value cutDate
                , onInput UpdateWorkFrameCutDate
                , attribute "data-testid" "work-frame-date"
                , style "width" "100%"
                , style "padding" "10px"
                , style "font-size" "16px"
                , style "margin-bottom" "10px"
                , style "background" inputBg
                , style "color" inputColor
                , style "border" inputBorder
                , style "box-sizing" "border-box"
                ]
                []
            , case model.workFrameError of
                Just message ->
                    p [ style "color" "#e74c3c", style "margin-top" "0", attribute "data-testid" "work-frame-error" ] [ text message ]

                Nothing ->
                    text ""
            , Ui.actionButton Ui.Primary
                [ onClick (CutWorkFrameSection apiaryId hive.id)
                , disabled model.workFrameSaving
                , attribute "data-testid" "work-frame-cut"
                ]
                [ text (t.localize "Wytnij sekcję " ++ String.fromInt selectedSection) ]
            , if String.trim hive.lastWorkFrameCutDate == "" then
                text ""

              else
                p [ style "margin-bottom" "0", style "font-size" "13px", style "opacity" "0.8" ]
                    [ text
                        (t.localize "Ostatnie wycięcie: "
                            ++ hive.lastWorkFrameCutDate
                            ++ t.localize " (sekcja "
                            ++ String.fromInt hive.lastWorkFrameSection
                            ++ ")"
                        )
                    ]
            ]
        ]

korpusItemView : Translations -> String -> String -> Int -> Model -> Korpus -> Html Msg
korpusItemView t apiaryId hiveId totalCount model korpus =
    let
        boxBg = if model.darkMode then "#242424" else "#fdfefe"
        borderColor = if model.darkMode then "#444" else "#dcdde1"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
    in
    div
        [ class
            ("transform-gpu transition-[transform,opacity,box-shadow] duration-300 ease-out "
                ++ (if model.draggedKorpusId == Just korpus.id then
                        "scale-[1.02] -rotate-1 opacity-60 shadow-xl ring-2 ring-amber-400 z-10"
                    else
                        "scale-100 rotate-0 opacity-100 shadow-sm hover:shadow-md"
                   )
            )
        , attribute "data-korpus-id" korpus.id
        , attribute "data-korpus-card" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id)
        ]
        [ if korpus.hasExcluderAbove then
            div [ style "display" "flex", style "align-items" "center", style "justify-content" "center", style "padding" "6px", style "background" (if model.darkMode then "#332200" else "#fcf3cf"), style "border" (if model.darkMode then "1px dashed #f39c12" else "1px dashed #f1c40f"), style "border-radius" "4px", style "margin-bottom" "5px", style "font-size" "13px", style "font-weight" "bold", style "color" (if model.darkMode then "#f1c40f" else "#d68910") ]
                [ text (t.localize "🟧 Krata odgrodowa") ]
          else
            text (t.localize "")
        , if korpus.hasFoilAbove then
            div [ style "display" "flex", style "align-items" "center", style "justify-content" "center", style "padding" "6px", style "background" (if model.darkMode then "#173344" else "#eaf2f8"), style "border" (if model.darkMode then "1px dashed #5dade2" else "1px dashed #3498db"), style "border-radius" "4px", style "margin-bottom" "5px", style "font-size" "13px", style "font-weight" "bold", style "color" (if model.darkMode then "#85c1e9" else "#2874a6") ]
                [ text (t.localize "🟦 Szczelna folia nad korpusem") ]
          else
            text (t.localize "")
        , div
            [ attribute "data-korpus-drop" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id ++ "|before")
            , class "transition-[background-color,opacity] duration-200 ease-out"
            , title (t.localize "Upuść tutaj, aby przenieść korpus nad ten korpus")
            , style "height" "24px"
            , style "background" (if model.draggedKorpusId == Nothing then "transparent" else "#85c1e9")
            , style "opacity" (if model.draggedKorpusId == Nothing then "0.35" else "1")
            , style "border-radius" "4px"
            ]
            []
        , div [ style "background" boxBg, style "border" ("1px solid " ++ borderColor), style "padding" "14px", style "border-radius" "6px", style "color" textColor ]
            [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "8px", style "flex-wrap" "wrap", style "gap" "8px" ]
                [ span [ style "font-weight" "bold" ] [ text (t.localize "Korpus #" ++ korpus.id) ]
                , Ui.compactButton Ui.Neutral
                    [ attribute "data-korpus-drag-handle" korpus.id
                    , attribute "aria-label" (t.localize ("Zmień kolejność korpusu " ++ korpus.id ++ ". Użyj strzałek w górę lub w dół."))
                    , draggable "true"
                    , class "transition-transform duration-150 hover:scale-110 active:scale-95 focus-visible:ring-2 focus-visible:ring-lime-500"
                    , on "dragstart" (Decode.succeed (StartKorpusDrag korpus.id))
                    , on "dragend" (Decode.succeed EndKorpusDrag)
                    , preventDefaultOn "keydown"
                        (Decode.field "key" Decode.string
                            |> Decode.andThen
                                (\key ->
                                    case key of
                                        "ArrowUp" ->
                                            Decode.succeed ( MoveKorpusByKeyboard apiaryId hiveId korpus.id -1, True )

                                        "ArrowDown" ->
                                            Decode.succeed ( MoveKorpusByKeyboard apiaryId hiveId korpus.id 1, True )

                                        _ ->
                                            Decode.fail "Not a reorder key"
                                )
                        )
                    , style "cursor" (if model.draggedKorpusId == Just korpus.id then "grabbing" else "grab")
                    , style "font-size" "18px"
                    , title (t.localize "Przeciągnij korpus, aby zmienić jego położenie; użyj strzałek w górę lub w dół.")
                    ]
                    [ text "⠿" ]
                , Ui.itemActions
                    [ button [ class "korpus-action min-h-9 rounded-md bg-green-100 px-2.5 py-1.5 font-semibold text-green-900 shadow-sm transition-colors hover:bg-green-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-600", onClick (AddKorpusAbove apiaryId hiveId korpus.id), title (t.localize "Dodaj korpus nad") ] [ text (t.localize "+ ⬆️") ]
                    , button [ class "korpus-action min-h-9 rounded-md bg-green-100 px-2.5 py-1.5 font-semibold text-green-900 shadow-sm transition-colors hover:bg-green-200 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-green-600", onClick (AddKorpusBelow apiaryId hiveId korpus.id), title (t.localize "Dodaj korpus pod") ] [ text (t.localize "+ ⬇️") ]
                    , Ui.compactButton Ui.Destructive
                        [ onClick (DeleteKorpus apiaryId hiveId korpus.id)
                        , disabled (totalCount <= 1)
                        , attribute "aria-label" (t.localize "Usuń korpus")
                        , title (t.localize (if totalCount <= 1 then "W ulu musi pozostać co najmniej jeden korpus" else "Usuń ten korpus"))
                        ]
                        [ text (t.localize "🗑️") ]
                    ]
                ]
            , div [ style "display" "flex", style "flex-direction" "column", style "gap" "8px", style "margin-top" "8px", style "border-top" ("1px solid " ++ borderColor), style "padding-top" "8px" ]
                [ div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasQueen, onCheck (\_ -> ToggleKorpusQueen apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Matka")
                        ]
                    , span [ title (t.localize "matka jest w tym korpusie"), style "cursor" "help", style "font-size" "12px", style "color" (if model.darkMode then "#888" else "#666"), style "border" "1px solid #888", style "border-radius" "50%", style "width" "18px", style "height" "18px", style "display" "inline-flex", style "align-items" "center", style "justify-content" "center" ] [ text (t.localize "i") ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasExcluderAbove, onCheck (\_ -> ToggleKorpusExcluder apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Krata odgrodowa nad korpusem")
                        ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasFoilAbove, onCheck (\_ -> ToggleKorpusFoil apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Folia na korpusie")
                        ]
                    , span [ title (t.localize "Szczelna folia odcina korpusy położone nad nią od korpusów poniżej. Oznaczenie działa jak krata odgrodowa i znajduje się nad tym korpusem."), style "cursor" "help", style "font-size" "12px", style "color" (if model.darkMode then "#888" else "#666"), style "border" "1px solid #888", style "border-radius" "50%", style "width" "18px", style "height" "18px", style "display" "inline-flex", style "align-items" "center", style "justify-content" "center" ] [ text (t.localize "i") ]
                    ]
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ label [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-size" "14px", style "padding" "4px 0" ]
                        [ input [ type_ "checkbox", checked korpus.hasOpenEntrance, onCheck (\_ -> ToggleKorpusEntrance apiaryId hiveId korpus.id), style "width" "18px", style "height" "18px" ] []
                        , text (t.localize "Otwarty wylotek w korpusie")
                        ]
                    , span [ title (t.localize "Otwiera wylotek w tym korpusie i pozwala prowadzić ul dwurodzinny."), style "cursor" "help", style "font-size" "12px", style "color" (if model.darkMode then "#888" else "#666"), style "border" "1px solid #888", style "border-radius" "50%", style "width" "18px", style "height" "18px", style "display" "inline-flex", style "align-items" "center", style "justify-content" "center" ] [ text (t.localize "i") ]
                    ]
        , div
            [ attribute "data-korpus-drop" (apiaryId ++ "|" ++ hiveId ++ "|" ++ korpus.id ++ "|after")
            , class "transition-[background-color,opacity] duration-200 ease-out"
            , title (t.localize "Upuść tutaj, aby przenieść korpus pod ten korpus")
            , style "height" "24px"
            , style "background" (if model.draggedKorpusId == Nothing then "transparent" else "#82e0aa")
            , style "opacity" (if model.draggedKorpusId == Nothing then "0.35" else "1")
            , style "border-radius" "4px"
            ]
            []
                ]
            ]
        ]
