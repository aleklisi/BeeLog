module Views.HiveNotes exposing (noteItemView, noteTagFilterBar, noteTagLabel, noteTagPickerView, weatherControlsView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.HiveDetail exposing (HiveDetailTranslations)
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Note exposing (..)
import Ui.Components as Ui
import Weather


noteTagLabel : HiveDetailTranslations -> String -> String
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

        Just "pylek" ->
            t.localize "Pyłek"

        Just "todo" ->
            t.localize "Do zrobienia"

        Just "pogoda" ->
            t.localize "Pogoda"

        Just key ->
            key

        Nothing ->
            tag


noteTagPickerView : HiveDetailTranslations -> String -> String -> Note -> Html Msg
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


noteTagFilterBar : HiveDetailTranslations -> Model -> Html Msg
noteTagFilterBar t model =
    let
        tags =
            NoteTags.distinctTags model.data.notes

        isActive tag =
            case model.hiveDetail.noteTagFilter of
                Just filterTag ->
                    NoteTags.canonicalTag filterTag == NoteTags.canonicalTag tag

                Nothing ->
                    False

        filterButton tag =
            button
                [ type_ "button"
                , class
                    ("note-tag-chip " ++ NoteTags.tagColorClass tag
                        ++ (if isActive tag then
                                " is-selected"

                            else
                                ""
                           )
                    )
                , attribute "aria-pressed"
                    (if isActive tag then
                        "true"

                     else
                        "false"
                    )
                , onClick
                    (SetNoteTagFilter
                        (if isActive tag then
                            Nothing

                         else
                            Just tag
                        )
                    )
                , attribute "data-testid" "note-tag-filter-chip"
                , attribute "data-note-tag" tag
                ]
                [ text (noteTagLabel t tag) ]
    in
    if List.isEmpty tags && model.hiveDetail.noteTagFilter == Nothing then
        text ""

    else
        div [ class "note-tag-filter-bar", attribute "data-testid" "note-tag-filter-bar" ]
            ([ span [ class "note-tag-filter-label" ] [ text (t.localize "Filtruj:") ]
             , button
                [ type_ "button"
                , class
                    ("note-tag-chip"
                        ++ (if model.hiveDetail.noteTagFilter == Nothing then
                                " is-selected"

                            else
                                ""
                           )
                    )
                , attribute "aria-pressed"
                    (if model.hiveDetail.noteTagFilter == Nothing then
                        "true"

                     else
                        "false"
                    )
                , onClick (SetNoteTagFilter Nothing)
                , attribute "data-testid" "note-tag-filter-all"
                ]
                [ text (t.localize "Wszystkie") ]
             ]
                ++ List.map filterButton tags
            )


noteItemView : HiveDetailTranslations -> String -> String -> Model -> Note -> Html Msg
noteItemView t apiaryId hiveId model note =
    let
        isEditing =
            model.hiveDetail.editingNoteId == Just note.id

        cardBg =
            if model.shell.darkMode then
                "#1f3326"

            else
                "#ecfccb"

        textColor =
            if model.shell.darkMode then
                "#e0e0e0"

            else
                "#333"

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
    in
    Ui.subcard [ style "margin-bottom" "10px", style "border-left" "4px solid #27ae60" ]
        (if isEditing then
            [ textarea [ class Ui.textareaClass, value model.hiveDetail.editNoteText, onInput UpdateEditNoteText, style "margin-bottom" "8px" ] []
            , Ui.formActions
                [ Ui.actionButton Ui.Secondary [ onClick CancelEditNote ] [ text (t.localize "Anuluj") ]
                , Ui.actionButton Ui.Save [ onClick (SubmitUpdateNote apiaryId hiveId note.id) ] [ text (t.localize "Zapisz") ]
                ]
            ]

         else
            [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "4px", style "flex-wrap" "wrap", style "gap" "8px" ]
                [ span
                    [ style "font-size" "12px"
                    , style "color"
                        (if model.shell.darkMode then
                            "#95a5a6"

                         else
                            "#7f8c8d"
                        )
                    ]
                    [ text (note.authorEmail ++ " (" ++ note.timestamp ++ ")") ]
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
                    , attribute "aria-expanded"
                        (if model.hiveDetail.noteTagPickerNoteId == Just note.id then
                            "true"

                         else
                            "false"
                        )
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
            , if model.hiveDetail.noteTagPickerNoteId == Just note.id then
                noteTagPickerView t apiaryId hiveId note

              else
                text ""
            ]
        )


weatherControlsView : HiveDetailTranslations -> Model -> String -> String -> Html Msg
weatherControlsView t model target apiaryId =
    let
        address =
            model.publicProfile.publicProfile
                |> Maybe.map .addressText
                |> Maybe.withDefault ""
                |> String.trim

        hasAddress =
            address /= ""

        isLoading =
            if target == "varroa" then
                model.commercialHive.varroaWeatherLoading

            else
                model.hiveDetail.noteWeatherLoading

        errorReason =
            if target == "varroa" then
                model.commercialHive.varroaWeatherError

            else
                model.hiveDetail.noteWeatherError

        buttonLabel =
            if isLoading then
                t.localize "Pobieranie pogody..."

            else
                t.localize "Dodaj pogodę"

        hintView =
            if hasAddress then
                text ""

            else
                span
                    [ style "font-size" "12px"
                    , style "opacity" "0.85"
                    , attribute "data-testid" ("weather-hint-" ++ target)
                    ]
                    [ text (t.localize "Dodaj adres pasieki w profilu publicznym, aby pobrać pogodę.") ]

        errorView =
            case errorReason of
                Just reason ->
                    p
                        [ style "color" "#dc2626"
                        , style "margin" "0"
                        , style "font-size" "13px"
                        , attribute "role" "alert"
                        , attribute "data-testid" ("weather-error-" ++ target)
                        ]
                        [ text (Weather.errorMessage model.shell.language reason) ]

                Nothing ->
                    text ""
    in
    div
        [ style "display" (if target == "note" then "contents" else "flex")
        , class (if target == "note" then "" else "flex flex-col gap-1")
        , attribute "data-testid" ("weather-controls-" ++ target)
        ]
        [ div
            [ style "display" (if target == "note" then "contents" else "flex")
            , class (if target == "note" then "" else "flex flex-wrap items-center gap-2")
            ]
            [ Ui.actionButton Ui.Primary
                [ type_ "button"
                , onClick (AddWeather target apiaryId)
                , disabled (isLoading || not hasAddress)
                , attribute "data-testid" ("add-weather-" ++ target)
                , style "min-width" "140px"
                , style "padding" "10px 16px"
                , style "font-size" "15px"
                ]
                [ text buttonLabel ]
            , hintView
            ]
        , errorView
        ]
