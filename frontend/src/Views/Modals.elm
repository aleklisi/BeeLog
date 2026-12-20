module Views.Modals exposing (modalsView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import I18n.Modals exposing (ModalsTranslations)
import Hive.NewHiveValidation as NewHiveValidation
import Ui.Components as Ui
import Types.Core exposing (..)

customBreedLineOption : ModalsTranslations -> Model -> List (Html Msg)
customBreedLineOption t model =
    [ option [ value NewHiveValidation.customBreedLineMarker, selected (model.hiveList.newHiveBreedLine == NewHiveValidation.customBreedLineMarker) ] [ text (t.localize "Własna linia") ] ]


newHiveBreedLineSection :
    ModalsTranslations
    -> Model
    -> String
    -> String
    -> String
    -> Html Msg
newHiveBreedLineSection t model inputBg inputColor inputBorder =
    let
        options =
            (option [ value "", selected (model.hiveList.newHiveBreedLine == "") ] [ text (t.localize "Wybierz linię…") ]
                :: List.map (\line -> option [ value line, selected (model.hiveList.newHiveBreedLine == line) ] [ text line ]) model.config.breedLines
            )
                ++ customBreedLineOption t model
        customInput =
            if model.hiveList.newHiveBreedLine == NewHiveValidation.customBreedLineMarker then
                div []
                    [ label [] [ text (t.localize "Wpisz własną linię:") ]
                    , input [ attribute "data-testid" "new-hive-custom-breed-line", type_ "text", value model.hiveList.newHiveCustomBreedLine, onInput UpdateNewHiveCustomBreedLine, placeholder (t.localize "np. Lokalna linia A"), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                    ]

            else
                text ""

        breedLineError =
            NewHiveValidation.newHiveBreedLineError
                { name = model.hiveList.newHiveName
                , breedLine = model.hiveList.newHiveBreedLine
                , customBreedLine = model.hiveList.newHiveCustomBreedLine
                }
    in
    div []
        [ label [] [ text (t.localize "Linia matki pszczelnej:") ]
        , select [ attribute "data-testid" "new-hive-breed-line", value model.hiveList.newHiveBreedLine, onInput UpdateNewHiveBreedLine, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
            options
        , customInput
        , case breedLineError of
            Just err ->
                div [ attribute "data-testid" "new-hive-breed-line-error", class "error-message", style "color" "var(--error-color, #dc3545)", style "font-size" "13px", style "margin-bottom" "10px" ] [ text (t.localize err) ]

            Nothing ->
                text ""
        ]


modalsView : ModalsTranslations -> Model -> Html Msg
modalsView t model =
    let
        cardBg =
            if model.shell.darkMode then
                "#1e1e1e"

            else
                "white"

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

        typeScoped =
            model.shell.viewState == MatingApiariesView || model.shell.viewState == CommercialApiariesView

    in
    div []
        [ if model.apiaryList.showNewApiaryModal then
            Ui.modalView []
                [ h3 [ style "color" headingColor ] [ text (t.localize "Nowe Pasieczysko") ]
                , Ui.fieldLabel (t.localize "Nazwa pasieczyska:")
                , input [ class Ui.inputClass, type_ "text", placeholder (t.localize "Nazwa pasieczyska"), value model.apiaryList.newApiaryName, onInput UpdateNewApiaryName, style "margin-bottom" "10px" ] []
                , case model.apiaryList.newApiaryError of
                    Just err ->
                        div [ class "error-message", style "color" "var(--error-color, #dc3545)", style "font-size" "13px", style "margin-bottom" "10px" ] [ text err ]

                    Nothing ->
                        text ""
                , if typeScoped then
                    text (t.localize "")

                  else
                    Ui.fieldLabel (t.localize "Typ pasieczyska:")
                , if typeScoped then
                    text (t.localize "")

                  else
                    select
                        [ class Ui.selectClass
                        , value
                            (if model.config.enablePasieczyskaTowarowe && (model.apiaryList.newApiaryType == "towarowe" || not model.config.enableTrutowiska) then
                                "towarowe"

                             else
                                "trutowisko"
                            )
                        , onInput UpdateNewApiaryType
                        , style "margin-bottom" "15px"
                        ]
                        ((if model.config.enablePasieczyskaTowarowe then
                            [ option [ value "towarowe" ] [ text (t.localize "Pasieczysko towarowe") ] ]

                          else
                            []
                         )
                            ++ (if model.config.enableTrutowiska then
                                    [ option [ value "trutowisko" ] [ text (t.localize "Trutowisko (uliki weselne)") ] ]

                                else
                                    []
                               )
                        )
                , Ui.formActions
                    [ Ui.actionButton Ui.Secondary [ onClick CloseNewApiaryModal ] [ text (t.localize "Anuluj") ]
                    , Ui.actionButton Ui.Save [ onClick SubmitCreateApiary ] [ text (t.localize "Zapisz") ]
                    ]
                ]

          else
            text (t.localize "")
        , case model.apiaryList.showEditApiaryModal of
            Just apiary ->
                if model.commercialHive.commercialHiveSubView == CHSubViewSettings || model.matingApiary.matingApiarySubView == MatingSubViewSettings || (case model.shell.viewState of
                        HiveListView _ ->
                            True

                        UlikListView _ ->
                            True

                        _ ->
                            False
                   ) then
                    text (t.localize "")

                else
                    Ui.modalView []
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Edytuj Nazwę Pasieczyska") ]
                    , input [ class Ui.inputClass, type_ "text", value model.apiaryList.editApiaryNameInput, onInput UpdateEditApiaryNameInput, style "margin-bottom" "15px" ] []
                    , if apiary.apiaryType /= "trutowisko" then
                        div []
                            [ label [ style "display" "block", style "margin-bottom" "6px" ]
                                [ text (t.localize "Metoda pomiaru warrozy")
                                , select [ class Ui.selectClass, value model.apiaryList.editApiaryVarroaMethodInput, onInput UpdateEditApiaryVarroaMethodInput, attribute "data-testid" "apiary-varroa-method", attribute "aria-label" (t.localize "Metoda pomiaru warrozy"), style "display" "block", style "width" "100%", style "margin-top" "6px", style "margin-bottom" "6px" ]
                                    [ option [ value "osyp", selected (model.apiaryList.editApiaryVarroaMethodInput == "osyp") ] [ text (t.localize "Naturalny osyp (szt./dzień)") ]
                                    , option [ value "na100pszczol", selected (model.apiaryList.editApiaryVarroaMethodInput == "na100pszczol") ] [ text (t.localize "Test pudrowy (roztocze na 100 pszczół)") ]
                                    ]
                                ]
                            ]
                    else
                        text ""
                            , if apiary.apiaryType /= "trutowisko" then
                                div []
                                    [ span [ style "font-size" "12px", style "opacity" "0.85" ] [ text (t.localize "Wspólna dla wszystkich uli tej pasieki. Pomiary zapisane poprzednią metodą nie znikają — możesz je podejrzeć, wybierając metodę w selektorze podglądu na wykresie.") ]
                                    , label [ class "flex min-h-11 items-center gap-3 font-semibold", style "display" "flex", style "margin-top" "10px", style "margin-bottom" "6px", style "cursor" "pointer" ]
                                        [ input
                                            [ type_ "checkbox"
                                            , checked model.apiaryList.editApiaryPollenTrappingEnabled
                                            , onCheck UpdateEditApiaryPollenTrappingEnabled
                                            , attribute "data-testid" "apiary-pollen-trapping-toggle"
                                            , attribute "aria-label" (t.localize "Włącz poławianie pyłku")
                                            , style "width" "20px"
                                            , style "height" "20px"
                                            , style "flex-shrink" "0"
                                            ]
                                            []
                                        , text (t.localize "Włącz poławianie pyłku")
                                        ]
                                    ]
                            else
                                text ""
                            , if apiary.apiaryType /= "trutowisko" then
                                div []
                                    [ if model.apiaryList.editApiaryPollenTrappingEnabled then
                                        label [ style "display" "block", style "margin-top" "10px", style "margin-bottom" "6px" ]
                                        [ text (t.localize "Co ile dni opróżniać poławiacz dennicowy")
                                        , input
                                            [ class Ui.inputClass
                                            , type_ "number"
                                            , attribute "min" "1"
                                            , value model.apiaryList.editApiaryPollenBottomInput
                                            , onInput UpdateEditApiaryPollenBottomInput
                                            , attribute "data-testid" "apiary-pollen-bottom-interval"
                                            , attribute "aria-label" (t.localize "Co ile dni opróżniać poławiacz dennicowy")
                                            , style "display" "block"
                                            , style "width" "100%"
                                            , style "margin-top" "6px"
                                            ]
                                            []
                                        ]
                                      else
                                        text ""
                                    ]
                            else
                                text ""
                            , if apiary.apiaryType /= "trutowisko" then
                                div []
                                    [ if model.apiaryList.editApiaryPollenTrappingEnabled then
                                        label [ style "display" "block", style "margin-bottom" "6px" ]
                                        [ text (t.localize "Co ile dni opróżniać poławiacz powałkowy")
                                        , input
                                            [ class Ui.inputClass
                                            , type_ "number"
                                            , attribute "min" "1"
                                            , value model.apiaryList.editApiaryPollenTopInput
                                            , onInput UpdateEditApiaryPollenTopInput
                                            , attribute "data-testid" "apiary-pollen-top-interval"
                                            , attribute "aria-label" (t.localize "Co ile dni opróżniać poławiacz powałkowy")
                                            , style "display" "block"
                                            , style "width" "100%"
                                            , style "margin-top" "6px"
                                            ]
                                            []
                                        ]
                                      else
                                        text ""
                                    ]
                            else
                                text ""
                            , if apiary.apiaryType /= "trutowisko" then
                                div []
                                    [ if model.apiaryList.editApiaryPollenTrappingEnabled then
                                        case model.apiaryList.editApiaryPollenError of
                                        Just err ->
                                            div
                                                [ style "color" "#dc2626"
                                                , style "font-size" "13px"
                                                , style "margin-top" "4px"
                                                , attribute "data-testid" "apiary-pollen-interval-error"
                                                , attribute "role" "alert"
                                                ]
                                                [ text (t.localize err) ]

                                        Nothing ->
                                            text ""
                                      else
                                        text ""
                                    ]
                            else
                                text ""
                            , if apiary.apiaryType /= "trutowisko" then
                                let
                                    bulkDisabled =
                                        model.apiaryList.editApiaryBulkPollenTrapInput == "" || apiary.hiveCount <= 0
                                in
                                div []
                                    [ label [ style "display" "block", style "margin-top" "14px", style "margin-bottom" "6px", style "font-weight" "bold" ]
                                        [ text (t.localize "Poławiacz pyłku dla całej pasieki") ]
                                    , select
                                        [ class Ui.selectClass
                                        , value model.apiaryList.editApiaryBulkPollenTrapInput
                                        , onInput UpdateEditApiaryBulkPollenTrapInput
                                        , attribute "data-testid" "apiary-bulk-pollen-trap-select"
                                        , attribute "aria-label" (t.localize "Poławiacz pyłku dla całej pasieki")
                                        , style "display" "block"
                                        , style "width" "100%"
                                        , style "margin-top" "6px"
                                        , style "margin-bottom" "6px"
                                        , style "padding" "8px 10px"
                                        , style "min-height" "44px"
                                        , style "background" (if model.shell.darkMode then "#2a2a2a" else "white")
                                        , style "color" (if model.shell.darkMode then "#e0e0e0" else "#333")
                                        , style "border" (if model.shell.darkMode then "1px solid #444" else "1px solid #ccc")
                                        ]
                                        [ option [ attribute "value" "" ] [ text (t.localize "Wybierz…") ]
                                        , option [ value "powałkowy" ] [ text (t.localize "Powałkowy") ]
                                        , option [ value "dennicowy" ] [ text (t.localize "Dennicowy") ]
                                        , option [ value "brak" ] [ text (t.localize "Brak (wyłącz na całej pasiece)") ]
                                        ]
                                    , Ui.actionButton Ui.Primary
                                        [ attribute "data-testid" "apiary-bulk-pollen-trap-apply"
                                        , attribute "aria-label" (t.localize "Zastosuj do wszystkich uli")
                                        , onClick OpenBulkPollenTrapConfirm
                                        , disabled bulkDisabled
                                        , attribute "aria-disabled" (if bulkDisabled then "true" else "false")
                                        , style "display" "block"
                                        , style "width" "100%"
                                        , style "margin-top" "6px"
                                        ]
                                        [ text (t.localize "Zastosuj do wszystkich uli") ]
                                    , if bulkDisabled && apiary.hiveCount <= 0 then
                                        span [ style "font-size" "13px", style "opacity" "0.8", style "margin-top" "6px", style "display" "block" ]
                                            [ text (t.localize "Pasieka nie ma jeszcze uli.") ]
                                      else
                                        text ""
                                    ]
                            else
                                text (t.localize "")
                    , label [ style "display" "block", style "margin-bottom" "6px" ] [ text (if t.isEnglish then "Apiary NFC link" else "Link NFC pasieczyska") ]
                    , input [ class Ui.inputClass, type_ "text", value (model.shell.baseUrl ++ "#apiary/" ++ apiary.id), readonly True, attribute "aria-label" (if t.isEnglish then "Apiary NFC link" else "Link NFC pasieczyska"), style "margin-bottom" "10px" ] []
                    , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "margin-bottom" "12px" ]
                        ([ Ui.actionButton Ui.Nfc [ onClick CopyApiaryNfcLink ] [ text (if t.isEnglish then "📋 Copy NFC link" else "📋 Kopiuj link do NFC") ]
                         ]
                            ++ (if model.shell.webNfcSupported then
                                    [ Ui.actionButton Ui.Nfc
                                        [ onClick WriteApiaryNfcLink
                                        , attribute "data-testid" "apiary-nfc-write"
                                        , disabled (model.shell.nfcOperation /= "")
                                        , attribute "aria-disabled" (if model.shell.nfcOperation /= "" then "true" else "false")
                                        , attribute "aria-busy" (if model.shell.nfcOperation == "writing" then "true" else "false")
                                        ]
                                        [ text (if model.shell.nfcOperation == "writing" then (if t.isEnglish then "Writing…" else "Zapisuję…") else if t.isEnglish then "✍️ Write NFC tag" else "✍️ Zapisz tag NFC") ]
                                    ]
                                else
                                    []
                               )
                        )
                    , if model.shell.webNfcSupported then text "" else p [ style "font-size" "13px" ] [ text (if t.isEnglish then "This browser does not support Web NFC. You can copy the link manually." else "Ta przeglądarka nie obsługuje Web NFC. Link możesz skopiować ręcznie.") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseEditApiaryModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick SubmitUpdateApiary ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.apiaryList.bulkPollenTrapConfirm of
            Just { apiaryId, trap, hiveCount } ->
                let
                    apiaryName =
                        case List.head (List.filter (\a -> a.id == apiaryId) model.data.apiaries) of
                            Just a ->
                                a.name

                            Nothing ->
                                ""

                    trapLabel =
                        case trap of
                            "powałkowy" ->
                                t.localize "Powałkowy"

                            "dennicowy" ->
                                t.localize "Dennicowy"

                            _ ->
                                t.localize "Brak (wyłącz na całej pasiece)"

                    infoText =
                        if trap == "brak" then
                            t.localize "Poławiacz zostanie usunięty ze wszystkich uli i poławianie w pasiece zostanie wyłączone."

                        else
                            t.localize "Ule z już ustawionym tym samym poławiaczem zachowają daty; notatki pobrań pozostaną bez zmian."
                in
                Ui.modalView
                    [ attribute "data-testid" "apiary-bulk-pollen-trap-confirm-dialog"
                    , attribute "role" "dialog"
                    , attribute "aria-modal" "true"
                    , on "keydown"
                        (Decode.field "key" Decode.string
                            |> Decode.andThen
                                (\key ->
                                    if key == "Escape" then
                                        Decode.succeed CloseBulkPollenTrapConfirm

                                    else
                                        Decode.fail "Not Escape"
                                )
                        )
                    ]
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Zastosuj poławiacz do wszystkich uli") ]
                    , p [] [ text (t.localize "Pasieka: " ++ apiaryName) ]
                    , p [] [ text (t.localize "Poławiacz: " ++ trapLabel) ]
                    , p [] [ text (t.localize "Liczba uli: " ++ String.fromInt hiveCount) ]
                    , p [] [ text infoText ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseBulkPollenTrapConfirm, attribute "data-testid" "apiary-bulk-pollen-trap-cancel" ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton (if trap == "brak" then Ui.Destructive else Ui.Save) [ onClick SubmitBulkPollenTrap, attribute "data-testid" "apiary-bulk-pollen-trap-confirm" ] [ text (if trap == "brak" then t.localize "Wyłącz poławiacz" else t.localize "Zastosuj") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.apiaryList.showDeleteApiaryModal of
            Just apiary ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń Pasieczysko") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć pasieczysko \"" ++ apiary.name ++ t.localize "\" wraz ze wszystkimi ulami i notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteApiaryModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ onClick (SubmitDeleteApiary apiary.id) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , if model.hiveList.showNewHiveModal then
            div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center", style "z-index" "1000" ]
                [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "450px", style "max-height" "90vh", style "overflow-y" "auto", style "color" textColor ]
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Nowy Ul") ]
                    , label [] [ text (t.localize "Nazwa / Numer ula:") ]
                    , input [ type_ "text", placeholder (t.localize "np. Ul #04"), value model.hiveList.newHiveName, onInput UpdateNewHiveName, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                    , case model.hiveList.newHiveError of
                        Just err ->
                            div [ class "error-message", style "color" "var(--error-color, #dc3545)", style "font-size" "13px", style "margin-bottom" "10px" ] [ text (t.localize err) ]

                        Nothing ->
                            text ""
                    , label [] [ text (t.localize "Typ ula:") ]
                    , select [ value model.hiveList.newHiveType, onInput UpdateNewHiveType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                        [ option [ value "korpusowy", selected (model.hiveList.newHiveType == "korpusowy") ] [ text (t.localize "Ul korpusowy") ]
                        , option [ value "lezak", selected (model.hiveList.newHiveType == "lezak") ] [ text (t.localize "Ul leżak") ]
                        , option [ value "kombinowany", selected (model.hiveList.newHiveType == "kombinowany") ] [ text (t.localize "Ul kombinowany") ]
                        ]
                    , if model.hiveList.newHiveType == "korpusowy" then
                        div []
                            [ label [] [ text (t.localize "Typ ramki:") ]
                            , select [ value model.hiveList.newHiveFrameType, onInput UpdateNewHiveFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\ft -> option [ value ft, selected (model.hiveList.newHiveFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                            ]

                          else if model.hiveList.newHiveType == "lezak" then
                            div []
                                [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                                , select [ value model.hiveList.newHiveBroodFrameType, onInput UpdateNewHiveBroodFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    (List.map (\ft -> option [ value ft, selected (model.hiveList.newHiveBroodFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                , label [] [ text (t.localize "Maksymalna liczba ramek w gnieździe:") ]
                                , input [ type_ "number", value (String.fromInt model.hiveList.newHiveMaxBroodFrames), onInput (\val -> UpdateNewHiveMaxBroodFrames (Maybe.withDefault 24 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                , label [] [ text (t.localize "Początkowa liczba ramek w gnieździe:") ]
                                , input [ type_ "number", value (String.fromInt model.hiveList.newHiveBroodFrameCount), onInput (\val -> UpdateNewHiveBroodFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                , label [ style "margin-bottom" "10px", style "display" "flex", style "align-items" "center", style "gap" "8px", style "cursor" "pointer", style "font-weight" "bold" ]
                                    [ input [ type_ "checkbox", checked model.hiveList.newHiveHasSuper, onCheck UpdateNewHiveHasSuper, id "newHiveHasSuperCheck" ] []
                                    , span [] [ text (t.localize "Czy posiada nadstawkę?") ]
                                    ]
                                , if model.hiveList.newHiveHasSuper then
                                    div [ style "padding-left" "10px", style "border-left" "3px solid #3498db", style "margin-bottom" "15px" ]
                                        [ label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                        , select [ value model.hiveList.newHiveSuperFrameType, onInput UpdateNewHiveSuperFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                            (List.map (\ft -> option [ value ft, selected (model.hiveList.newHiveSuperFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                        , label [] [ text (t.localize "Maksymalna liczba ramek w nadstawce:") ]
                                        , input [ type_ "number", value (String.fromInt model.hiveList.newHiveMaxSuperFrames), onInput (\val -> UpdateNewHiveMaxSuperFrames (Maybe.withDefault 18 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                        , label [] [ text (t.localize "Początkowa liczba ramek w nadstawce:") ]
                                        , input [ type_ "number", value (String.fromInt model.hiveList.newHiveSuperFrameCount), onInput (\val -> UpdateNewHiveSuperFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                        ]

                                  else
                                    text (t.localize "")
                                ]

                          else
                            div []
                                [ label [] [ text (t.localize "Typ ramki gniazdowej:") ]
                                , select [ value model.hiveList.newHiveBroodFrameType, onInput UpdateNewHiveBroodFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    (List.map (\ft -> option [ value ft, selected (model.hiveList.newHiveBroodFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                , label [] [ text (t.localize "Liczba ramek gniazdowych:") ]
                                , input [ type_ "number", value (String.fromInt model.hiveList.newHiveBroodFrameCount), onInput (\val -> UpdateNewHiveBroodFrameCount (Maybe.withDefault 10 (String.toInt val))), style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                , label [] [ text (t.localize "Typ ramki nadstawkowej (nadstawki):") ]
                                , select [ value model.hiveList.newHiveSuperFrameType, onInput UpdateNewHiveSuperFrameType, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    (List.map (\ft -> option [ value ft, selected (model.hiveList.newHiveSuperFrameType == ft) ] [ text ft ]) model.config.frameTypes)
                                , label [] [ text (t.localize "Początkowa liczba nadstawek:") ]
                                , input [ type_ "number", attribute "min" "0", value (String.fromInt model.hiveList.newHiveSuperCount), onInput (\val -> UpdateNewHiveSuperCount (Basics.max 0 (Maybe.withDefault 0 (String.toInt val)))), style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "box-sizing" "border-box", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                 ]
                    , newHiveBreedLineSection t model inputBg inputColor inputBorder
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseNewHiveModal ] [ text (t.localize "Anuluj") ]
                        , case model.shell.viewState of
                            HiveListView info ->
                                Ui.actionButton Ui.Save [ onClick (SubmitCreateHive info.apiaryId) ] [ text (t.localize "Zapisz") ]

                            _ ->
                                text (t.localize "")
                        ]
                    ]
                ]

          else
            text (t.localize "")
        , if model.ulikList.showNewUlikModal then
            Ui.modalView []
                [ h3 [ style "color" headingColor ] [ text (t.localize "Nowy Ulik Weselny") ]
                , Ui.fieldLabel (t.localize "Nazwa / Numer uliku:")
                , input [ class Ui.inputClass, type_ "text", placeholder (t.localize "np. Ulik #01"), value model.ulikList.newUlikName, onInput UpdateNewUlikName, style "margin-bottom" "10px" ] []
                , case model.ulikList.newUlikError of
                    Just err ->
                        div [ class "error-message", style "color" "var(--error-color, #dc3545)", style "font-size" "13px", style "margin-bottom" "10px" ] [ text err ]

                    Nothing ->
                        text ""
                , Ui.fieldLabel (t.localize "Typ ula:")
                , select [ class Ui.selectClass, value model.ulikList.newUlikHiveType, onInput UpdateNewUlikHiveType, style "margin-bottom" "15px" ]
                    (List.map (\ut -> option [ value ut.name, selected (model.ulikList.newUlikHiveType == ut.name) ] [ text (ut.name ++ " (" ++ String.fromInt ut.chambers ++ " komory)" ) ]) model.config.ulikTypes)
                , Ui.fieldLabel (t.localize "Liczba komór:")
                , input [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "4", value (String.fromInt model.ulikList.newUlikTypeChambers), onInput (\val -> UpdateNewUlikChambers (String.toInt val |> Maybe.withDefault 1)), class Ui.inputClass, style "margin-bottom" "15px", style "width" "80px", style "padding" "6px 8px", style "font-size" "14px" ] []
                , Ui.formActions
                    [ Ui.actionButton Ui.Secondary [ onClick CloseNewUlikModal ] [ text (t.localize "Anuluj") ]
                    , case model.shell.viewState of
                        UlikListView info ->
                            Ui.actionButton Ui.Save [ onClick (SubmitCreateUlik info.apiaryId) ] [ text (t.localize "Zapisz") ]

                        _ ->
                            text (t.localize "")
                    ]
                ]

          else
            text (t.localize "")
        , case model.hiveList.showRenameHiveModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Zmień nazwę ula") ]
                    , input [ class Ui.inputClass, type_ "text", value model.hiveList.renameHiveInput, onInput UpdateRenameHiveInput, style "margin-bottom" "15px" ] []
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseRenameHiveModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick (SubmitRenameHive info.apiaryId info.hiveId) ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.hiveList.showDeleteHiveModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń ul") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć ul \"" ++ info.hiveName ++ t.localize "\" wraz ze wszystkimi notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteHiveModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ attribute "data-testid" "confirm-delete-hive", onClick (SubmitDeleteHive info.apiaryId info.hiveId) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.ulikList.showRenameUlikModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Zmień nazwę uliku") ]
                    , input [ class Ui.inputClass, type_ "text", value model.ulikList.renameUlikInput, onInput UpdateRenameUlikInput, style "margin-bottom" "15px" ] []
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseRenameUlikModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save [ onClick (SubmitRenameUlik info.apiaryId info.ulikId) ] [ text (t.localize "Zapisz") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.ulikList.showDeleteUlikModal of
            Just info ->
                Ui.modalView []
                    [ h3 [ style "color" headingColor ] [ text (t.localize "Usuń ulik weselny") ]
                    , p [] [ text (t.localize "Czy na pewno chcesz usunąć ulik \"" ++ info.ulikName ++ t.localize "\" wraz ze wszystkimi notatkami?") ]
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary [ onClick CloseDeleteUlikModal ] [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Destructive [ attribute "data-testid" "confirm-delete-ulik", onClick (SubmitDeleteUlik info.apiaryId info.ulikId) ] [ text (t.localize "Potwierdź usunięcie") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.ulikList.showMoveUlikModal of
            Just info ->
                let
                    otherTrutowiska =
                        List.filter (\a -> a.apiaryType == "trutowisko" && a.id /= info.sourceApiaryId) model.data.apiaries

                    defaultTargetId =
                        case otherTrutowiska of
                            a :: _ ->
                                a.id

                            [] ->
                                ""

                    targetId =
                        if model.ulikList.moveUlikTargetApiaryId == "" then
                            defaultTargetId

                        else
                            model.ulikList.moveUlikTargetApiaryId
                in
                div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center", style "z-index" "1000" ]
                    [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "400px", style "max-width" "90%", style "color" textColor ]
                        [ h3 [ style "color" headingColor ] [ text (t.localize "Przenieś ulik: " ++ info.ulikName) ]
                        , p [] [ text (t.localize "Wybierz docelowe trutowisko:") ]
                        , if List.isEmpty otherTrutowiska then
                            p [ style "color" "#e74c3c" ] [ text (t.localize "Brak innych trutowisk do wyboru.") ]

                          else
                            select [ onInput SelectMoveUlikTargetApiary, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                (List.map (\a -> option [ value a.id, selected (targetId == a.id) ] [ text a.name ]) otherTrutowiska)
                        , Ui.formActions
                            [ Ui.actionButton Ui.Secondary [ onClick CloseMoveUlikModal ] [ text (t.localize "Anuluj") ]
                            , if not (List.isEmpty otherTrutowiska) then
                                Ui.actionButton Ui.Primary [ attribute "data-testid" "submit-move-mating-hive", onClick (SubmitMoveUlik info.sourceApiaryId info.ulikId targetId) ] [ text (t.localize "Przenieś") ]

                              else
                                text (t.localize "")
                            ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.ulikDetail.activeUlikModal of
            Just info ->
                div [ style "position" "fixed", style "top" "0", style "left" "0", style "width" "100%", style "height" "100%", style "background" "rgba(0,0,0,0.5)", style "display" "flex", style "justify-content" "center", style "align-items" "center" ]
                    [ div [ style "background" cardBg, style "padding" "20px", style "border-radius" "8px", style "width" "400px", style "color" textColor ]
                        [ h3 [ style "color" headingColor ]
                            [ text
                                (case info.modalType of
                                    ModalPoddajMatecznik ->
                                        "Poddaj Matecznik (M)"

                                    ModalPoddajMatkeNieunasiennioną ->
                                        "Poddaj Matkę Nieunasiennioną (N)"

                                    ModalZaopalitkuj ->
                                        "Zaopalitkuj Matkę Pszczelą"
                                )
                            ]
                        , if info.modalType == ModalPoddajMatecznik || info.modalType == ModalPoddajMatkeNieunasiennioną then
                            div []
                                [ label [] [ text (t.localize "Rasa i linia matki:") ]
                                , select [ onInput UpdateModalBreedLine, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    (List.map (\bl -> option [ value bl, selected (model.ulikDetail.modalBreedLine == bl) ] [ text bl ]) model.config.breedLines)
                                , label [] [ text (t.localize "Spodziewany termin wygryzienia:") ]
                                , input [ type_ "date", value model.ulikDetail.modalHatchDate, onInput UpdateModalHatchDate, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                , if info.modalType == ModalPoddajMatecznik then
                                    div []
                                        [ label [] [ text (t.localize "Data podłożenia matki:") ]
                                        , input [ type_ "date", value model.ulikDetail.modalIntroducedDate, onInput UpdateModalIntroducedDate, attribute "data-testid" "modal-queen-introduced-at", style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                        ]

                                  else
                                    text (t.localize "")
                                ]

                          else
                            text (t.localize "")
                        , if info.modalType == ModalPoddajMatkeNieunasiennioną then
                            div []
                                [ label [] [ text (t.localize "Czy opalitkowana?") ]
                                , select [ onInput UpdateModalIsOpalitkovana, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    [ option [ value "Nie", selected (model.ulikDetail.modalIsOpalitkovana == "Nie") ] [ text (t.localize "Nie") ]
                                    , option [ value "Tak", selected (model.ulikDetail.modalIsOpalitkovana == "Tak") ] [ text (t.localize "Tak") ]
                                    ]
                                ]

                          else
                            text (t.localize "")
                        , if info.modalType == ModalZaopalitkuj || (info.modalType == ModalPoddajMatkeNieunasiennioną && model.ulikDetail.modalIsOpalitkovana == "Tak") then
                            div []
                                [ label [] [ text (t.localize "Kolor Opalitka:") ]
                                , select [ onInput UpdateModalOpalitColor, style "width" "100%", style "padding" "8px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ]
                                    [ option [ value "Biały", selected (model.ulikDetail.modalOpalitColor == "Biały") ] [ text (t.localize "Biały") ]
                                    , option [ value "Żółty", selected (model.ulikDetail.modalOpalitColor == "Żółty") ] [ text (t.localize "Żółty") ]
                                    , option [ value "Czerwony", selected (model.ulikDetail.modalOpalitColor == "Czerwony") ] [ text (t.localize "Czerwony") ]
                                    , option [ value "Zielony", selected (model.ulikDetail.modalOpalitColor == "Zielony") ] [ text (t.localize "Zielony") ]
                                    , option [ value "Niebieski", selected (model.ulikDetail.modalOpalitColor == "Niebieski") ] [ text (t.localize "Niebieski") ]
                                    , option [ value "Czarny", selected (model.ulikDetail.modalOpalitColor == "Czarny") ] [ text (t.localize "Czarny") ]
                                    ]
                                , label [] [ text (t.localize "Numer Opalitka:") ]
                                , input [ type_ "text", placeholder (t.localize "np. 42"), value model.ulikDetail.modalOpalitNumber, onInput UpdateModalOpalitNumber, style "width" "100%", style "padding" "8px", style "margin-bottom" "15px", style "background" inputBg, style "color" inputColor, style "border" inputBorder ] []
                                ]

                          else
                            text (t.localize "")
                        , Ui.formActions
                            [ Ui.actionButton Ui.Secondary [ onClick CloseUlikModal ] [ text (t.localize "Anuluj") ]
                            , Ui.actionButton Ui.Save [ onClick (SubmitUlikModal info.apiaryId info.ulikId info.modalType) ] [ text (t.localize "Zapisz") ]
                            ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.hiveDetail.breedingExportDialog of
            Just dialog ->
                Ui.modalView
                    [ attribute "data-testid" "evaluation-export-dialog"
                    , attribute "aria-label" (t.localize "Eksportuj dane z oceny")
                    , on "keydown"
                        (Decode.field "key" Decode.string
                            |> Decode.andThen
                                (\key ->
                                    if key == "Escape" then
                                        Decode.succeed CloseBreedingExport

                                    else
                                        Decode.fail "Not Escape"
                                )
                        )
                    ]
                    [ h2 [ class "text-2xl font-bold", style "color" headingColor ] [ text (t.localize "Eksportuj dane z oceny") ]
                    , label [ style "display" "flex", style "flex-direction" "column", style "gap" "5px", style "margin-bottom" "10px" ]
                        [ text (t.localize "Od")
                        , input [ class Ui.inputClass, type_ "date", value dialog.from, onInput (UpdateBreedingExportDate "from"), attribute "data-testid" "evaluation-export-from" ] []
                        ]
                    , label [ style "display" "flex", style "flex-direction" "column", style "gap" "5px", style "margin-bottom" "10px" ]
                        [ text (t.localize "Do")
                        , input [ class Ui.inputClass, type_ "date", value dialog.to, onInput (UpdateBreedingExportDate "to"), attribute "data-testid" "evaluation-export-to" ] []
                        ]
                    , case dialog.error of
                        Just message ->
                            p [ style "color" "#dc2626", attribute "role" "alert", attribute "data-testid" "evaluation-export-error" ] [ text (t.localize message) ]

                        Nothing ->
                            text ""
                    , Ui.formActions
                        [ Ui.actionButton Ui.Secondary
                            [ onClick CloseBreedingExport, disabled model.hiveDetail.breedingExportBusy, attribute "data-testid" "evaluation-export-cancel" ]
                            [ text (t.localize "Anuluj") ]
                        , Ui.actionButton Ui.Save
                            [ onClick ConfirmBreedingExport, disabled model.hiveDetail.breedingExportBusy, attribute "data-testid" "evaluation-export-confirm" ]
                            [ text (if model.hiveDetail.breedingExportBusy then t.localize "Eksportowanie…" else t.localize "Eksportuj") ]
                        ]
                    ]

            Nothing ->
                text (t.localize "")
        ]
