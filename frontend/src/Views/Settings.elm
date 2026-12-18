module Views.Settings exposing (settingsView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Json.Encode as Encode
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Language exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import I18n.Settings exposing (SettingsTranslations)
import Ui.Components as Ui
import Varroa.Thresholds as VarroaThresholds

settingsView : SettingsTranslations -> User -> Model -> Html Msg
settingsView t user model =
    let
        cardBg = if model.darkMode then "#17231b" else "#f0fdf4"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
        headingColor = if model.darkMode then "#ffffff" else "#2c3e50"
        inputBg = if model.darkMode then "#2a2a2a" else "white"
        inputColor = if model.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.darkMode then "1px solid #444" else "1px solid #ccc"
        sectionBorderColor = if model.darkMode then "#444" else "#ddd"
        numericInputClass =
            "box-border min-h-10 w-32 rounded-md border px-3 py-2 text-sm shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-blue-500 "
                ++ (if model.darkMode then
                        "border-slate-600 bg-slate-800 text-slate-100"
                    else
                        "border-slate-300 bg-white text-slate-900"
                   )

        moduleToggleRowClass =
            "flex min-h-11 items-center gap-3 rounded-md px-3 py-2 font-semibold cursor-pointer "
                ++ (if model.darkMode then
                        "bg-slate-800 text-slate-100"
                    else
                        "bg-slate-50 text-slate-800"
                   )

        moduleToggleWithHelpClass = moduleToggleRowClass ++ " justify-between"

        moduleToggleLabelClass = "flex min-w-0 items-center gap-3 cursor-pointer"

        moduleToggleClass = "size-5 shrink-0 cursor-pointer accent-blue-600"

        scheduleStep day title description =
            div [ style "position" "relative", style "min-width" "135px", style "flex" "1", style "padding-top" "24px" ]
                [ span [ style "position" "absolute", style "top" "5px", style "left" "0", style "width" "12px", style "height" "12px", style "border-radius" "50%", style "background" (if model.darkMode then "#86efac" else "#16a34a"), style "box-shadow" (if model.darkMode then "0 0 0 4px #14532d" else "0 0 0 4px #dcfce7") ] []
                , strong [ style "display" "block", style "font-size" "14px", style "color" headingColor ] [ text ((if t.isEnglish then "Day " else "Dzień ") ++ String.fromInt day) ]
                , span [ style "display" "block", style "font-weight" "600", style "font-size" "13px", style "margin-top" "3px" ] [ text title ]
                , span [ style "display" "block", style "font-size" "12px", style "margin-top" "3px", style "color" (if model.darkMode then "#b0b0b0" else "#666") ] [ text description ]
                ]

        infoIcon explanation =
            span
                [ title explanation
                , style "cursor" "help"
                , style "font-size" "11px"
                , style "color" (if model.darkMode then "#888" else "#666")
                , style "border" "1px solid #888"
                , style "border-radius" "50%"
                , style "width" "15px"
                , style "height" "15px"
                , style "display" "inline-flex"
                , style "align-items" "center"
                , style "justify-content" "center"
                , style "flex-shrink" "0"
                ]
                [ text "i" ]

        settingHeader titleText explanation =
            div [ style "display" "flex", style "align-items" "center", style "justify-content" "space-between", style "margin-bottom" "5px" ]
                [ h3 [ style "color" headingColor, style "margin" "0" ] [ text titleText ]
                , infoIcon explanation
                ]

        isExpanded section =
            List.member section model.expandedSettingsSections

        sectionToggleIcon section =
            if isExpanded section then "∧" else "∨"

        sectionHeader section emoji titleText testId =
            let
                expanded = isExpanded section
            in
            button
                [ class "settings-secondary-action settings-section-toggle"
                , onClick (ToggleSettingsSection section)
                , style "display" "flex"
                , style "align-items" "center"
                , style "justify-content" "space-between"
                , style "width" "100%"
                , style "border-bottom" ("2px solid " ++ sectionBorderColor)
                , style "padding" "0 0 8px 0"
                , style "margin-bottom" (if expanded then "16px" else "0")
                , style "cursor" "pointer"
                , style "text-align" "left"
                , attribute "data-testid" testId
                , attribute "aria-expanded" (if expanded then "true" else "false")
                ]
                [ h2 [ class "text-2xl font-bold", style "margin" "0", style "color" headingColor ] [ text (emoji ++ " " ++ titleText) ]
                , span
                    [ style "display" "inline-flex"
                    , style "align-items" "center"
                    , style "justify-content" "center"
                    , style "width" "28px"
                    , style "height" "28px"
                    , style "border-radius" "50%"
                    , style "border" ("1px solid " ++ sectionBorderColor)
                    , style "font-size" "14px"
                    , style "color" headingColor
                    , style "flex-shrink" "0"
                    , attribute "aria-hidden" "true"
                    ]
                    [ text (sectionToggleIcon section) ]
                ]
        profileField title field valueText inputType =
            label [ style "display" "flex", style "flex-direction" "column", style "gap" "5px", style "font-size" "14px" ]
                [ text title
                , input [ class Ui.inputClass, type_ inputType, value valueText, onInput (PublicProfileInput field), attribute "data-testid" ("public-profile-" ++ field), attribute "aria-label" title ] []
                ]

        thresholdEditorDisabled =
            not model.enableVarroaMonitoring || not model.enablePasieczyskaTowarowe

        thresholdDisabledHelp =
            if not model.enablePasieczyskaTowarowe then
                t.varroaMonitoringDisabledHelp

            else if not model.enableVarroaMonitoring then
                t.varroaThresholdEnableMonitoringHelp

            else
                ""

        thresholdMonthName month =
            case month of
                3 ->
                    "Marzec"

                4 ->
                    "Kwiecień"

                5 ->
                    "Maj"

                6 ->
                    "Czerwiec"

                7 ->
                    "Lipiec"

                8 ->
                    "Sierpień"

                9 ->
                    "Wrzesień"

                10 ->
                    "Październik"

                _ ->
                    "Listopad"

        thresholdRoman month =
            case month of
                3 ->
                    "III"

                4 ->
                    "IV"

                5 ->
                    "V"

                6 ->
                    "VI"

                7 ->
                    "VII"

                8 ->
                    "VIII"

                9 ->
                    "IX"

                10 ->
                    "X"

                _ ->
                    "XI"

        thresholdFieldInvalid row method_ level fieldValue =
            let
                maxValue =
                    if method_ == "na100pszczol" then
                        100

                    else
                        1000

                counterpart =
                    case ( method_, level ) of
                        ( "osyp", "safe" ) ->
                            row.osypAlarm

                        ( "osyp", "alarm" ) ->
                            row.osypSafe

                        ( "na100pszczol", "safe" ) ->
                            row.powderAlarm

                        _ ->
                            row.powderSafe
            in
            case VarroaThresholds.parseDraft fieldValue of
                Err _ ->
                    True

                Ok parsed ->
                    if parsed > maxValue then
                        True

                    else
                        case ( VarroaThresholds.parseDraft counterpart, level ) of
                            ( Ok other, "safe" ) ->
                                parsed > other

                            ( Ok other, _ ) ->
                                other > parsed

                            _ ->
                                False

        thresholdInput row method_ testPrefix methodLabel level fieldValue =
            let
                levelLabel =
                    if level == "safe" then
                        t.varroaThresholdSafe

                    else
                        t.varroaThresholdAlarm

                invalid =
                    thresholdFieldInvalid row method_ level fieldValue

                testId =
                    "varroa-threshold-input-" ++ testPrefix ++ "-" ++ level ++ "-" ++ String.fromInt row.month
            in
            input
                ([ class Ui.inputClass
                 , type_ "text"
                 , attribute "inputmode" "decimal"
                 , value fieldValue
                 , onInput (UpdateVarroaThresholdDraft row.month method_ level)
                 , disabled thresholdEditorDisabled
                 , attribute "data-testid" testId
                 , attribute "aria-label" (methodLabel ++ " – " ++ t.localize (thresholdMonthName row.month) ++ " – " ++ levelLabel)
                 , style "width" "100%"
                 , style "min-width" "64px"
                 , style "box-sizing" "border-box"
                 , style "border-color" (if invalid then "#dc2626" else "")
                 ]
                    ++ (if invalid then
                            [ attribute "aria-invalid" "true" ]

                        else
                            []
                        )
                )
                []

        thresholdTable method_ testPrefix title =
            let
                expanded =
                    List.member method_ model.varroaThresholdTablesExpanded

                methodLabel =
                    title

                headerCell labelText =
                    th [ scope "col", style "text-align" "left", style "padding" "8px", style "color" headingColor, style "background" (if model.darkMode then "#2d2d2d" else "#f8f9fa"), style "border" ("1px solid " ++ sectionBorderColor) ] [ text labelText ]

                rowEl row =
                    let
                        ( safeValue, alarmValue ) =
                            if method_ == "na100pszczol" then
                                ( row.powderSafe, row.powderAlarm )

                            else
                                ( row.osypSafe, row.osypAlarm )
                    in
                    tr []
                        [ th [ scope "row", style "text-align" "left", style "padding" "8px", style "color" headingColor, style "border" ("1px solid " ++ sectionBorderColor), style "white-space" "nowrap" ] [ text (thresholdRoman row.month ++ " – " ++ t.localize (thresholdMonthName row.month)) ]
                        , td [ style "padding" "6px", style "border" ("1px solid " ++ sectionBorderColor) ] [ thresholdInput row method_ testPrefix methodLabel "safe" safeValue ]
                        , td [ style "padding" "6px", style "border" ("1px solid " ++ sectionBorderColor) ] [ thresholdInput row method_ testPrefix methodLabel "alarm" alarmValue ]
                        ]
            in
            div [ style "border" ("1px solid " ++ sectionBorderColor), style "border-radius" "8px", style "overflow" "hidden" ]
                [ button
                    [ type_ "button"
                    , class "settings-secondary-action"
                    , onClick (ToggleVarroaThresholdTable method_)
                    , attribute "data-testid" ("varroa-thresholds-toggle-" ++ testPrefix)
                    , attribute "aria-expanded" (if expanded then "true" else "false")
                    , style "display" "flex"
                    , style "align-items" "center"
                    , style "justify-content" "space-between"
                    , style "width" "100%"
                    , style "text-align" "left"
                    , style "cursor" "pointer"
                    ]
                    [ span [] [ text title ]
                    , span [ attribute "aria-hidden" "true" ] [ text (if expanded then "∧" else "∨") ]
                    ]
                , if expanded then
                    div [ style "overflow-x" "auto" ]
                        [ table [ style "width" "100%", style "min-width" "320px", style "border-collapse" "collapse" ]
                            [ thead []
                                [ tr []
                                    [ headerCell t.varroaThresholdMonth
                                    , headerCell t.varroaThresholdSafe
                                    , headerCell t.varroaThresholdAlarm
                                    ]
                                ]
                            , tbody [] (List.map rowEl model.varroaThresholdDraft)
                            ]
                        ]

                  else
                    text ""
                ]

        varroaThresholdsEditor =
            div [ attribute "data-testid" "varroa-thresholds-editor", style "display" "flex", style "flex-direction" "column", style "gap" "12px" ]
                [ h3 [ style "color" headingColor, style "margin" "0" ] [ text t.varroaThresholdsTitle ]
                , p [ style "margin" "0", style "font-size" "13px", style "color" (if model.darkMode then "#b0b0b0" else "#666") ] [ text t.varroaThresholdsHelp ]
                , if thresholdEditorDisabled && thresholdDisabledHelp /= "" then
                    p [ class "text-sm", style "margin" "0", attribute "data-testid" "varroa-thresholds-disabled-help" ] [ text thresholdDisabledHelp ]

                  else
                    text ""
                , thresholdTable "osyp" "osyp" t.varroaThresholdOsyp
                , thresholdTable "na100pszczol" "pudrowy" t.varroaThresholdPowder
                , div [ class "ui-action-group" ]
                    [ button [ type_ "button", class "settings-primary-action", onClick SaveVarroaThresholds, disabled thresholdEditorDisabled, attribute "data-testid" "varroa-thresholds-save" ] [ text t.varroaThresholdSave ]
                    , button [ type_ "button", class "settings-secondary-action", onClick RestoreDefaultVarroaThresholds, disabled thresholdEditorDisabled, attribute "data-testid" "varroa-thresholds-reset" ] [ text t.varroaThresholdReset ]
                    ]
                , case model.varroaThresholdError of
                    Just err ->
                        p [ style "color" "#dc2626", style "margin" "0", attribute "data-testid" "varroa-thresholds-error", attribute "role" "alert" ] [ text (t.localize err) ]

                    Nothing ->
                        text ""
                , case model.varroaThresholdNotice of
                    Just notice ->
                        p [ style "color" (if model.darkMode then "#86efac" else "#15803d"), style "margin" "0", attribute "data-testid" "varroa-thresholds-saved", attribute "role" "status" ] [ text (t.localize notice) ]

                    Nothing ->
                        text ""
                ]

        publicProfileSettings =
            div [ style "display" "flex", style "flex-direction" "column", style "gap" "12px", attribute "data-testid" "public-profile-settings" ]
                [ p [ style "margin" "0", style "font-size" "14px" ] [ text t.publicProfileDescription ]
                , profileField t.publicAddressSlug "slug" model.publicProfileSlugInput "text"
                , p [ style "margin" "0", style "font-size" "12px", style "color" (if model.darkMode then "#b0b0b0" else "#666"), attribute "data-testid" "public-profile-slug-help" ]
                    [ text t.slugHelper ]
                , profileField t.displayName "name" model.publicProfileNameInput "text"
                , label [ style "display" "flex", style "flex-direction" "column", style "gap" "5px" ]
                    [ text t.descriptionMarkdown
                    , textarea [ class Ui.inputClass, rows 6, value model.publicProfileDescriptionInput, onInput (PublicProfileInput "description"), attribute "maxlength" "2000", attribute "data-testid" "public-profile-description" ] []
                    , span [ style "font-size" "12px" ] [ text (String.fromInt (String.length model.publicProfileDescriptionInput) ++ t.descriptionCharCount) ]
                    ]
                , profileField t.addressText "address" model.publicProfileAddressInput "text"
                , profileField t.phoneOptional "phone" model.publicProfilePhoneInput "tel"
                , label [ class "flex min-h-11 items-center gap-3" ]
                    [ input [ type_ "file", accept "image/*", class "public-profile-photo-input", attribute "data-testid" "public-profile-photo" ] []
                    , span [] [ text t.choosePhoto ]
                    ]
                , if model.publicProfilePhotoInput /= "" || (model.publicProfile |> Maybe.map .photoDataUrl |> Maybe.withDefault "") /= "" then
                    div [ class "flex items-center gap-3" ]
                        [ img [ src (if model.publicProfilePhotoInput /= "" then model.publicProfilePhotoInput else model.publicProfile |> Maybe.map .photoDataUrl |> Maybe.withDefault ""), alt t.photoPreview, class "size-20 rounded-lg object-cover" ] []
                        , button [ class "settings-secondary-action", onClick (PublicProfilePhotoProcessed (Ok "")) ] [ text t.removePhoto ]
                        ]
                  else text ""
                , label [ class "flex min-h-11 items-center gap-3" ]
                    [ input [ type_ "checkbox", checked model.publicProfilePublishedInput, onCheck PublicProfilePublishedChanged, attribute "data-testid" "public-profile-published" ] []
                    , span [] [ text t.publishProfile ]
                    ]
                , div [ attribute "data-testid" "public-profile-preview" ]
                    [ strong [] [ text t.previewPublicPage ]
                    , h4 [] [ text model.publicProfileNameInput ]
                    , Html.node "div" [ class "public-profile-preview-markdown", property "innerHTML" (Encode.string model.publicProfileMarkdownHtml) ] []
                    ]
                , case model.publicProfileError of
                    Just error -> p [ style "color" "#dc2626", attribute "role" "alert" ] [ text error ]
                    Nothing -> text ""
                , if model.confirmPublicProfileSlugChange then
                    div [ attribute "role" "alertdialog", attribute "aria-label" t.confirmSlugChangeTitle, class "flex flex-col gap-2" ]
                        [ p [] [ text t.confirmSlugChangeText ]
                        , button [ class "settings-primary-action", onClick ConfirmPublicProfileSlugChange ] [ text t.confirmSlugChangeButton ]
                        , button [ class "settings-secondary-action", onClick CancelPublicProfileSlugChange ] [ text t.cancelButton ]
                        ]
                  else
                    div [ class "flex flex-wrap gap-2" ]
                        [ button [ class "settings-primary-action", onClick SavePublicProfile, disabled model.publicProfileLoading, attribute "data-testid" "save-public-profile" ] [ text (if model.publicProfileLoading then (if t.isEnglish then "Saving…" else "Zapisywanie…") else t.save) ]
                        , button [ class "settings-secondary-action", onClick CopyPublicProfileLink ] [ text t.copyPublicLink ]
                        , button [ class "settings-secondary-action", onClick (NavigatePublicPath ("/" ++ model.publicProfileSlugInput)), disabled (model.publicProfileSlugInput == "") ] [ text t.previewPublicPage ]
                        , if model.publicProfile /= Nothing then button [ class "destructive-action", onClick DeletePublicProfile, disabled model.publicProfileLoading, attribute "data-testid" "delete-public-profile" ] [ text t.deleteProfile ] else text ""
                        ]
                ]

    in
    Ui.card []
        [ Ui.pageHeader
            [ Ui.backButton [] (NavigateBack ApiariesView) t.back
            , h2 [ class "text-2xl font-bold", style "margin" "0", style "color" headingColor ] [ text t.settings ]
            ]
            []
        , div [ style "display" "flex", style "flex-direction" "column", style "gap" "30px" ]
            [ div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionPublicProfile "🌟" t.publicProfile "settings-section-toggle-public-profile"
                , if isExpanded SectionPublicProfile then
                    div [ attribute "data-testid" "settings-section-public-profile" ] [ publicProfileSettings ]

                  else
                    text ""
                ]
            , -- Sekcja 1: Ogólne
              div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionOgolne "📂" t.general "settings-section-toggle-ogolne"
                , if isExpanded SectionOgolne then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", attribute "data-testid" "settings-section-ogolne" ]
                        [ div []
                            [ settingHeader t.account ""
                            , p [ style "font-size" "14px", style "color" (if model.darkMode then "#b0b0b0" else "#666"), style "margin" "0 0 8px 0" ] [ text t.signedInEmail ]
                            , div [ style "font-size" "16px", style "font-weight" "bold", style "color" headingColor, style "padding" "8px 12px", style "background" (if model.darkMode then "#2d2d2d" else "#f8f9fa"), style "border-radius" "4px", attribute "data-testid" "user-email" ]
                                [ text user.email ]
                            , button [ class "destructive-action", onClick OpenAccountDeletion, style "margin-top" "12px", style "padding" "9px 14px", attribute "data-testid" "delete-account" ] [ text (if t.isEnglish then "Delete account" else "Usuń konto") ]
                            ]
                        , div []
                            [ settingHeader t.appearance ""
                            , button [ class "settings-preference-action", onClick ToggleDarkMode, style "padding" "10px 16px", style "background-image" (if model.darkMode then "none" else "radial-gradient(circle at 12px 10px, #fff 1px, transparent 1.5px), radial-gradient(circle at 34px 22px, #dbeafe 1px, transparent 1.5px), radial-gradient(circle at 52px 8px, #fff 1px, transparent 1.5px)"), style "background-size" "60px 32px", style "margin-top" "10px" ]
                                [ text (if model.darkMode then t.lightMode else t.darkMode) ]
                            ]
                        , div []
                            [ settingHeader t.language ""
                            , select
                                [ class Ui.selectClass
                                , value (languageToString model.language)
                                , on "change" (Decode.map (ChangeLanguage << languageFromString) (Decode.at [ "target", "value" ] Decode.string))
                                , attribute "data-testid" "language-select"
                                ]
                                [ option [ value "pl" ] [ text "Polski" ]
                                , option [ value "en" ] [ text "English" ]
                                ]
                            ]
                        ]
                  else
                    text ""
                ]

            -- Sekcja 2: Pasieczyska towarowe
            , div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionPasieczyskaTowarowe "🍯" t.sectionCommercial "settings-section-toggle-pasieczyska"
                , if isExpanded SectionPasieczyskaTowarowe then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", attribute "data-testid" "settings-section-pasieczyska" ]
                        [ div []
                            [ div [ class moduleToggleWithHelpClass ]
                                [ label [ class moduleToggleLabelClass ]
                                    [ input [ type_ "checkbox", checked model.enablePasieczyskaTowarowe, onCheck (\_ -> ToggleEnablePasieczyskaTowarowe), attribute "data-testid" "commercial-apiaries-toggle", class moduleToggleClass ] []
                                    , text t.enableCommercial
                                    ]
                                , infoIcon t.commercialHelp
                                ]
                            ]
                        , div []
                            [ div [ class (moduleToggleWithHelpClass ++ (if model.enablePasieczyskaTowarowe then "" else " opacity-60")) ]
                                [ label [ class moduleToggleLabelClass ]
                                    [ input [ type_ "checkbox", checked model.enableBreedingEvaluation, disabled (not model.enablePasieczyskaTowarowe), onCheck (\_ -> ToggleEnableBreedingEvaluation), attribute "data-testid" "breeding-evaluation-toggle", class moduleToggleClass ] []
                                    , text (t.localize "Włącz ule w ocenie hodowlanej")
                                    ]
                                , infoIcon (if model.enablePasieczyskaTowarowe then t.localize "Włącza formularz oceny hodowlanej dla wybranych uli towarowych." else t.localize "Najpierw włącz Pasieczyska Towarowe.")
                                ]
                            , if model.enablePasieczyskaTowarowe then text "" else p [ class "text-sm", attribute "data-testid" "breeding-evaluation-disabled-help" ] [ text (t.localize "Najpierw włącz Pasieczyska Towarowe.") ]
                            , div [ class "ui-action-group", style "margin-top" "10px" ]
                                [ Ui.actionButton Ui.Secondary
                                    [ onClick (OpenBreedingExport "all" "" "" "" "breeding-evaluation-export")
                                    , disabled (not model.enableBreedingEvaluation)
                                    , attribute "data-testid" "breeding-evaluation-export"
                                    ]
                                    [ text (t.localize "Eksportuj dane z oceny") ]
                                ]
                            ]
                        , div []
                            [ div [ class (moduleToggleWithHelpClass ++ (if model.enablePasieczyskaTowarowe then "" else " opacity-60")) ]
                                [ label [ class moduleToggleLabelClass ]
                                    [ input [ type_ "checkbox", checked model.enablePollenTrapping, disabled (not model.enablePasieczyskaTowarowe), onCheck (\_ -> ToggleEnablePollenTrapping), attribute "data-testid" "pollen-trapping-toggle", class moduleToggleClass ] []
                                    , text (t.localize "Włącz poławianie pyłku")
                                    ]
                                , infoIcon (if model.enablePasieczyskaTowarowe then t.localize "Włącza poławianie pyłku dla uli towarowych: zakładkę „Poławianie pyłku” w karcie ula, szybką akcję „Pobrano pyłek”, podwidok pasieki z wykresem zbiorów oraz alerty o opróżnieniu poławiacza. Poławiacz wybiera się osobno dla każdego ula w zakładce „Ustawienia” karty ula, a interwały opróżniania ustawia się w edycji każdej pasieki." else t.localize "Najpierw włącz Pasieczyska Towarowe.")
                                ]
                            , if model.enablePasieczyskaTowarowe then text "" else p [ class "text-sm", attribute "data-testid" "pollen-trapping-disabled-help" ] [ text (t.localize "Najpierw włącz Pasieczyska Towarowe.") ]
                            ]
                        , div []
                            [ settingHeader t.frameTypes t.frameTypesHelp
                            , div [ class "ui-action-group", style "margin-bottom" "15px", style "margin-top" "10px" ]
                                [ input [ class Ui.inputClass, type_ "text", placeholder t.newFrameType, value model.newFrameTypeInput, onInput UpdateNewFrameTypeInput, style "flex" "1", style "min-width" "140px" ] []
                                , button [ class "settings-primary-action", onClick (AddFrameType model.newFrameTypeInput) ] [ text t.add ]
                                ]
                            , ul [ style "list-style" "none", style "padding" "0", style "margin" "0", style "display" "flex", style "flex-direction" "column", style "gap" "8px" ]
                                (List.map
                                    (\ft ->
                                        li [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "justify-content" "space-between", style "align-items" "center", style "padding" "8px 12px", style "background" (if model.darkMode then "#2d2d2d" else "#f8f9fa"), style "border-radius" "4px" ]
                                            [ span [ style "min-width" "0", style "overflow-wrap" "anywhere" ] [ text ft ]
                                            , button [ class "settings-icon-destructive-action", onClick (RemoveFrameType ft), style "font-size" "14px", title t.remove, attribute "aria-label" t.remove ] [ text "❌" ]
                                            ]
                                    )
                                    model.frameTypes
                                )
                            ]
                        ]
                  else
                    text ""
                ]

            , -- Sekcja: Monitorowanie warrozy
              div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionMonitorowanieWarrozy "🔬" t.sectionVarroaMonitoring "settings-section-toggle-warroza"
                , if isExpanded SectionMonitorowanieWarrozy then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", attribute "data-testid" "settings-section-warroza" ]
                        [ div []
                            [ div [ class (moduleToggleWithHelpClass ++ (if model.enablePasieczyskaTowarowe then "" else " opacity-60")) ]
                                [ label [ class moduleToggleLabelClass ]
                                    [ input [ type_ "checkbox", checked model.enableVarroaMonitoring, disabled (not model.enablePasieczyskaTowarowe), onCheck (\_ -> ToggleEnableVarroaMonitoring), attribute "data-testid" "varroa-monitoring-toggle", class moduleToggleClass ] []
                                    , text (t.localize "Włącz monitorowanie warrozy")
                                    ]
                                , infoIcon (if model.enablePasieczyskaTowarowe then t.localize "Włącza podwidok monitorowania warrozy z wykresem i trendami dla pasieczysk towarowych. Metodę oceny porażenia warrozą (naturalny osyp albo test pudrowy) wybiera się dla każdej pasieki w sekcji „Monitorowanie warrozy” w karcie ula albo w oknie jej edycji (przycisk ✏️ na liście pasieczysk)." else t.localize "Najpierw włącz Pasieczyska Towarowe.")
                                ]
                            , if model.enablePasieczyskaTowarowe then text "" else p [ class "text-sm", attribute "data-testid" "varroa-monitoring-disabled-help" ] [ text (t.localize "Najpierw włącz Pasieczyska Towarowe.") ]
                            ]
                        , varroaThresholdsEditor
                        ]
                  else
                    text ""
                ]

            -- Sekcja 3: Trutowiska
            , div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionTrutowiska "👑" t.sectionMating "settings-section-toggle-trutowiska"
                , if isExpanded SectionTrutowiska then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", attribute "data-testid" "settings-section-trutowiska" ]
                        [ div []
                            [ div [ class moduleToggleWithHelpClass ]
                                [ label [ class moduleToggleLabelClass ]
                                    [ input [ type_ "checkbox", checked model.enableTrutowiska, onCheck (\_ -> ToggleEnableTrutowiska), attribute "data-testid" "mating-apiaries-toggle", class moduleToggleClass ] []
                                    , text t.enableMating
                                    ]
                                , infoIcon t.matingHelp
                                ]
                            ]
                        , div []
                            [ settingHeader t.ulikTypes t.ulikTypesHelp
                            , div [ class "ui-action-group", style "margin-bottom" "15px", style "margin-top" "10px" ]
                                [ input [ class Ui.inputClass, type_ "text", placeholder t.newUlikType, value model.newUlikTypeInput, onInput UpdateNewUlikTypeInput, style "flex" "1", style "min-width" "140px" ] []
                                , button [ class "settings-primary-action", onClick (AddUlikType model.newUlikTypeInput) ] [ text t.add ]
                                ]
                            , ul [ style "list-style" "none", style "padding" "0", style "margin" "0", style "display" "flex", style "flex-direction" "column", style "gap" "8px" ]
                                (List.map
                                    (\ut ->
                                        li [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "justify-content" "space-between", style "align-items" "center", style "padding" "8px 12px", style "background" (if model.darkMode then "#2d2d2d" else "#f8f9fa"), style "border-radius" "4px" ]
                                            [ span [ style "min-width" "0", style "overflow-wrap" "anywhere" ] [ text ut ]
                                            , button [ class "settings-icon-destructive-action", onClick (RemoveUlikType ut), style "font-size" "14px", title t.remove, attribute "aria-label" t.remove ] [ text "❌" ]
                                            ]
                                    )
                                    model.ulikTypes
                                )
                            ]
                        , div []
                            [ settingHeader t.breedLines t.breedLinesHelp
                            , div [ class "ui-action-group", style "margin-bottom" "15px", style "margin-top" "10px" ]
                                [ input [ class Ui.inputClass, type_ "text", placeholder t.newBreedLine, value model.newBreedLineInput, onInput UpdateNewBreedLineInput, style "flex" "1", style "min-width" "140px" ] []
                                , button [ class "settings-primary-action", onClick (AddBreedLine model.newBreedLineInput) ] [ text t.add ]
                                ]
                            , ul [ style "list-style" "none", style "padding" "0", style "margin" "0", style "display" "flex", style "flex-direction" "column", style "gap" "8px" ]
                                (List.map
                                    (\bl ->
                                        li [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "justify-content" "space-between", style "align-items" "center", style "padding" "8px 12px", style "background" (if model.darkMode then "#2d2d2d" else "#f8f9fa"), style "border-radius" "4px" ]
                                            [ span [ style "min-width" "0", style "overflow-wrap" "anywhere" ] [ text bl ]
                                            , button [ class "settings-icon-destructive-action", onClick (RemoveBreedLine bl), style "font-size" "14px", title t.remove, attribute "aria-label" t.remove ] [ text "❌" ]
                                            ]
                                    )
                                    model.breedLines
                                )
                            ]
                        , div []
                            [ settingHeader t.hatchingMatingDays t.hatchingMatingHelp
                            , div [ style "display" "flex", style "gap" "10px", style "margin-bottom" "15px", style "margin-top" "10px" ]
                                [ input [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "30", value (String.fromInt model.hatchingToMatingDays), onInput UpdateHatchingToMatingDaysInput, class numericInputClass ] []
                                ]
                            ]
                        , div []
                            [ settingHeader t.maxHistory t.maxHistoryHelp
                            , div [ style "display" "flex", style "gap" "10px", style "margin-bottom" "15px", style "margin-top" "10px" ]
                                [ input [ type_ "number", Html.Attributes.min "10", Html.Attributes.max "60", value (String.fromInt model.maxUlikHistoryLimit), onInput UpdateMaxUlikHistoryLimitInput, class numericInputClass ] []
                                ]
                            ]
                        ]
                  else
                    text ""
                ]

            -- Sekcja 4: Hodowla matek
            , div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionQueenRearing "🐝" t.queenRearing "settings-section-toggle-queen-rearing"
                , if isExpanded SectionQueenRearing then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "14px", style "min-width" "0", attribute "data-testid" "settings-section-queen-rearing" ]
                        [ label [ class moduleToggleRowClass ]
                            [ input [ type_ "checkbox", checked model.enableQueenRearing, onCheck (\_ -> ToggleEnableQueenRearing), attribute "data-testid" "queen-rearing-toggle", class moduleToggleClass ] []
                            , text t.enableQueenRearing
                            ]
                        , p [] [ text t.queenRearingDefaults ]
                        , div [ style "display" "grid", style "grid-template-columns" "repeat(auto-fit, minmax(180px, 1fr))", style "gap" "10px" ]
                            [ label [ style "display" "flex", style "flex-direction" "column", style "gap" "6px" ] [ text t.graftCount, input [ type_ "number", Html.Attributes.min "1", value (String.fromInt model.defaultGraftCount), onInput (UpdateQueenSetting "graft"), class numericInputClass ] [] ]
                            , label [ style "display" "flex", style "flex-direction" "column", style "gap" "6px" ] [ text t.starterDuration, input [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "10", value (String.fromInt model.starterDurationDays), onInput (UpdateQueenSetting "starter"), class numericInputClass ] [] ]
                            , label [ style "display" "flex", style "flex-direction" "column", style "gap" "6px" ] [ text t.isolationDay, input [ type_ "number", Html.Attributes.min "2", value (String.fromInt model.isolationDay), onInput (UpdateQueenSetting "isolation"), class numericInputClass ] [] ]
                            , label [ style "display" "flex", style "flex-direction" "column", style "gap" "6px" ] [ text t.emergenceDay, input [ type_ "number", Html.Attributes.min "2", value (String.fromInt model.emergenceDay), onInput (UpdateQueenSetting "emergence"), class numericInputClass ] [] ]
                            ]
                        , div [ attribute "data-testid" "queen-rearing-schedule-timeline", style "overflow-x" "auto", style "padding" "12px 8px", style "border-radius" "8px", style "background" (if model.darkMode then "#1e293b" else "#f8fafc") ]
                            [ p [ style "margin" "0 0 8px 0", style "font-size" "13px", style "font-weight" "600", style "color" headingColor ] [ text (if t.isEnglish then "Batch schedule from grafting (day 0)" else "Harmonogram serii od przekładania larw (dzień 0)") ]
                            , div [ style "display" "flex", style "position" "relative", style "min-width" "580px", style "gap" "12px" ]
                                [ div [ style "position" "absolute", style "top" "10px", style "left" "6px", style "right" "6px", style "height" "2px", style "background" (if model.darkMode then "#475569" else "#bbf7d0") ] []
                                , scheduleStep 0
                                    (if t.isEnglish then "Grafting and placing in the starter" else "Przekładanie larw i umieszczenie w starterze")
                                    (if t.isEnglish then "Start of the batch" else "Początek serii")
                                , scheduleStep (model.starterDurationDays + 1)
                                    (if t.isEnglish then "Transfer to finisher" else "Przeniesienie do finiszera")
                                    (if t.isEnglish then "Starter work ends" else "Koniec pracy startera")
                                , scheduleStep model.isolationDay (if t.isEnglish then "Isolation" else "Izolacja") (if t.isEnglish then "Queen cells are isolated" else "Odizolowanie mateczników")
                                , scheduleStep model.emergenceDay (if t.isEnglish then "Emergence" else "Wygryzienie") (if t.isEnglish then "Expected queen emergence" else "Przewidywane wygryzienie matek")
                                ]
                            ]
                        , div
                            [ attribute "data-testid" "settings-trello-section"
                            , style "display" "flex"
                            , style "flex-direction" "column"
                            , style "gap" "10px"
                            , style "padding" "12px"
                            , style "border-radius" "8px"
                            , style "border" ("1px solid " ++ sectionBorderColor)
                            , style "background" (if model.darkMode then "#1e293b" else "#f8fafc")
                            ]
                            [ settingHeader
                                (if t.isEnglish then "Trello integration (Free Tier)" else "Integracja z Trello (darmowy plan)")
                                (if t.isEnglish then "Connect a free Trello account using API Key and Token to export rearing batches as cards with checklists, labels, and due dates." else "Połącz darmowe konto Trello za pomocą klucza API i tokena, aby eksportować serie hodowlane jako karty z checklistą, etykietami i terminem.")
                            , div [ style "display" "grid", style "grid-template-columns" "repeat(auto-fit, minmax(220px, 1fr))", style "gap" "10px" ]
                                [ label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "13px" ]
                                    [ text (if t.isEnglish then "Trello API Key" else "Klucz API Trello")
                                    , input
                                        [ class Ui.inputClass
                                        , type_ "text"
                                        , value model.trelloApiKey
                                        , onInput (UpdateTrelloSetting "apiKey")
                                        , placeholder "API Key"
                                        , attribute "data-testid" "trello-api-key"
                                        ]
                                        []
                                    ]
                                , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "13px" ]
                                    [ text (if t.isEnglish then "Trello Token" else "Token Trello (nie Klucz tajny / Secret)")
                                    , input
                                        [ class Ui.inputClass
                                        , type_ "password"
                                        , value model.trelloToken
                                        , onInput (UpdateTrelloSetting "token")
                                        , placeholder "Token"
                                        , attribute "data-testid" "trello-token"
                                        ]
                                        []
                                    ]
                                ]
                            , p [ style "margin" "0", style "font-size" "12px", style "color" (if model.darkMode then "#94a3b8" else "#475569") ]
                                [ text
                                    (if t.isEnglish then
                                        "Only API Key and Token are needed for Trello REST API (API Secret is not required)."

                                     else
                                        "Do połączenia z Trello wystarczą Klucz API oraz Token — Klucz tajny (Secret) nie jest potrzebny."
                                    )
                                ]
                            , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "13px" ]
                                [ text (if t.isEnglish then "Trello board link (paste board URL)" else "Link do tablicy Trello (wklej adres tablicy)")
                                , input
                                    [ class Ui.inputClass
                                    , type_ "url"
                                    , value model.trelloBoardUrl
                                    , onInput (UpdateTrelloSetting "boardUrl")
                                    , placeholder "https://trello.com/b/..."
                                    , attribute "data-testid" "trello-board-url"
                                    ]
                                    []
                                ]
                            , div [ style "display" "flex", style "align-items" "center", style "gap" "10px", style "flex-wrap" "wrap" ]
                                [ button
                                    [ type_ "button"
                                    , class "settings-primary-action"
                                    , onClick FetchTrelloBoards
                                    , disabled model.trelloBusy
                                    , attribute "data-testid" "trello-fetch-boards"
                                    ]
                                    [ text
                                        (if model.trelloBusy then
                                            (if t.isEnglish then "Loading…" else "Ładowanie…")

                                         else if t.isEnglish then
                                            "Connect & fetch boards"

                                         else
                                            "Połącz i pobierz tablice"
                                        )
                                    ]
                                ]
                            , div [ style "display" "grid", style "grid-template-columns" "repeat(auto-fit, minmax(220px, 1fr))", style "gap" "10px" ]
                                [ label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "13px" ]
                                    [ text (if t.isEnglish then "Trello Board" else "Tablica Trello")
                                    , select
                                        [ class Ui.selectClass
                                        , value model.trelloBoardId
                                        , on "change" (Decode.map (UpdateTrelloSetting "boardId") (Decode.at [ "target", "value" ] Decode.string))
                                        , attribute "data-testid" "trello-board-select"
                                        ]
                                        (option [ value "" ] [ text (if t.isEnglish then "Select board…" else "Wybierz tablicę…") ]
                                            :: List.map (\b -> option [ value b.id ] [ text b.name ]) model.trelloBoards
                                        )
                                    ]
                                , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "13px" ]
                                    [ text (if t.isEnglish then "Default list" else "Domyślna lista")
                                    , select
                                        [ class Ui.selectClass
                                        , value model.trelloListId
                                        , on "change" (Decode.map (UpdateTrelloSetting "listId") (Decode.at [ "target", "value" ] Decode.string))
                                        , attribute "data-testid" "trello-list-select"
                                        ]
                                        (option [ value "" ] [ text (if t.isEnglish then "Select list…" else "Wybierz listę…") ]
                                            :: List.map (\l -> option [ value l.id ] [ text l.name ]) model.trelloLists
                                        )
                                    ]
                                ]
                            , if model.trelloBoardId /= "" then
                                div [ style "display" "grid", style "grid-template-columns" "repeat(auto-fit, minmax(180px, 1fr))", style "gap" "10px", style "margin-top" "4px" ]
                                    [ label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "12px" ]
                                        [ text (if t.isEnglish then "List: In starter" else "Lista: W starterze")
                                        , select
                                            [ class Ui.selectClass
                                            , value model.trelloListStarterId
                                            , on "change" (Decode.map (UpdateTrelloSetting "listStarterId") (Decode.at [ "target", "value" ] Decode.string))
                                            , attribute "data-testid" "trello-list-starter"
                                            ]
                                            (option [ value "" ] [ text (if t.isEnglish then "(Default list)" else "(Domyślna lista)") ]
                                                :: List.map (\l -> option [ value l.id ] [ text l.name ]) model.trelloLists
                                            )
                                        ]
                                    , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "12px" ]
                                        [ text (if t.isEnglish then "List: In finisher" else "Lista: W finisherze")
                                        , select
                                            [ class Ui.selectClass
                                            , value model.trelloListFinisherId
                                            , on "change" (Decode.map (UpdateTrelloSetting "listFinisherId") (Decode.at [ "target", "value" ] Decode.string))
                                            , attribute "data-testid" "trello-list-finisher"
                                            ]
                                            (option [ value "" ] [ text (if t.isEnglish then "(Default list)" else "(Domyślna lista)") ]
                                                :: List.map (\l -> option [ value l.id ] [ text l.name ]) model.trelloLists
                                            )
                                        ]
                                    , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "12px" ]
                                        [ text (if t.isEnglish then "List: In incubator" else "Lista: W cieplarce")
                                        , select
                                            [ class Ui.selectClass
                                            , value model.trelloListIncubatorId
                                            , on "change" (Decode.map (UpdateTrelloSetting "listIncubatorId") (Decode.at [ "target", "value" ] Decode.string))
                                            , attribute "data-testid" "trello-list-incubator"
                                            ]
                                            (option [ value "" ] [ text (if t.isEnglish then "(Default list)" else "(Domyślna lista)") ]
                                                :: List.map (\l -> option [ value l.id ] [ text l.name ]) model.trelloLists
                                            )
                                        ]
                                    , label [ style "display" "flex", style "flex-direction" "column", style "gap" "4px", style "font-size" "12px" ]
                                        [ text (if t.isEnglish then "List: Completed" else "Lista: Zakończona")
                                        , select
                                            [ class Ui.selectClass
                                            , value model.trelloListCompletedId
                                            , on "change" (Decode.map (UpdateTrelloSetting "listCompletedId") (Decode.at [ "target", "value" ] Decode.string))
                                            , attribute "data-testid" "trello-list-completed"
                                            ]
                                            (option [ value "" ] [ text (if t.isEnglish then "(Default list)" else "(Domyślna lista)") ]
                                                :: List.map (\l -> option [ value l.id ] [ text l.name ]) model.trelloLists
                                            )
                                        ]
                                    ]

                              else
                                text ""
                            ]
                        ]
                  else
                    text ""
                ]
            , div [ style "display" "flex", style "flex-direction" "column" ]
                [ sectionHeader SectionPrywatnosc "🔒" (t.localize "Prywatność i zgody") "settings-section-toggle-prywatnosc"
                , if isExpanded SectionPrywatnosc then
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "12px", attribute "data-testid" "settings-section-prywatnosc" ]
                        [ div [ style "display" "flex", style "flex-wrap" "wrap", style "justify-content" "space-between", style "gap" "12px", style "align-items" "center" ]
                            [ div []
                                [ strong [] [ text (t.localize "Niezbędna pamięć przeglądarki") ]
                                , p [ style "margin" "4px 0", style "font-size" "14px" ] [ text (t.localize "Zawsze aktywna: logowanie Firebase, ustawienia interfejsu i zapis tej decyzji.") ]
                                ]
                            , span [ attribute "aria-label" (t.localize "Zawsze aktywne"), style "white-space" "nowrap" ] [ text (t.localize "Zawsze aktywne") ]
                            ]
                        , label [ style "display" "flex", style "align-items" "center", style "gap" "10px", style "cursor" "pointer" ]
                            [ input [ type_ "checkbox", checked model.consentAnalytics, onCheck (\_ -> ToggleConsentAnalytics), attribute "data-testid" "analytics-toggle" ] []
                            , span [] [ text (t.localize "Opcjonalna diagnostyka i analityka") ]
                            ]
                        , p [ style "margin" "0", style "font-size" "14px" ] [ text (t.localize "Opcja jest domyślnie wyłączona. Zmiana zostaje zapisana w tej przeglądarce.") ]
                        , Ui.actionButton Ui.Secondary [ onClick OpenPrivacyPolicy, attribute "data-testid" "open-privacy-policy", style "align-self" "flex-start" ] [ text (t.localize "Polityka prywatności") ]
                        ]
                  else
                    text ""
                ]
            ]
        ]
        |> (\page ->
            if model.showAccountDeletion then
                div []
                    [ page
                    , Ui.modalView []
                        [ h2 [ class "text-2xl font-bold" ] [ text (if t.isEnglish then "Delete account" else "Usuń konto") ]
                        , p [] [ text ((if t.isEnglish then "Type exactly " else "Wpisz dokładnie: ") ++ "Tak, usuwam konto!") ]
                        , input [ class Ui.inputClass, type_ "text", value model.deletionPhrase, onInput UpdateDeletionPhrase, disabled model.deletionBusy, attribute "autocomplete" "off", attribute "data-testid" "delete-account-phrase" ] []
                        , case model.deletionError of
                            Just err ->
                                p [ style "color" "#dc2626" ] [ text (t.localize err) ]

                            Nothing ->
                                text ""
                        , Ui.formActions
                            [ button [ class "destructive-action", onClick CloseAccountDeletion, disabled model.deletionBusy ] [ text (if t.isEnglish then "Cancel" else "Anuluj") ]
                            , button [ class "destructive-action", onClick SubmitAccountDeletion, disabled model.deletionBusy, attribute "data-testid" "confirm-delete-account" ] [ text (if model.deletionBusy then (if t.isEnglish then "Deleting…" else "Usuwanie…") else (if t.isEnglish then "Delete" else "Usuń")) ]
                            ]
                        ]
                    ]
            else page
        )
