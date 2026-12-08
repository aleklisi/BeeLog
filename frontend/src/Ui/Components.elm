module Ui.Components exposing
    ( ButtonRole(..)
    , actionButton
    , actionGroup
    , backButton
    , buttonClass
    , card
    , compactButton
    , compactButtonClass
    , collapsibleSection
    , fieldLabel
    , formActions
    , inputClass
    , itemActions
    , modalView
    , pageHeader
    , selectClass
    , subcard
    , textareaClass
    )

import Html exposing (..)
import Html.Attributes exposing (..)
import String
import Html.Events exposing (onClick)


collapsibleSection : Bool -> String -> String -> Bool -> msg -> List (Html msg) -> Html msg
collapsibleSection darkMode sectionId titleText expanded toggleMsg content =
    let
        parts =
            String.split "-section-" sectionId

        prefix =
            List.head parts |> Maybe.withDefault sectionId

        key =
            List.drop 1 parts |> List.head |> Maybe.withDefault "content"

        contentId =
            prefix ++ "-section-content-" ++ key

        toggleTestId =
            prefix ++ "-section-toggle-" ++ key

        contentTestId =
            prefix ++ "-section-content-" ++ key
    in
    div [ style "margin-bottom" "10px" ]
        [ button
            [ type_ "button"
            , class "settings-secondary-action settings-section-toggle"
            , onClick toggleMsg
            , attribute "aria-expanded" (if expanded then "true" else "false")
            , attribute "aria-controls" contentId
            , attribute "data-testid" toggleTestId
            , style "display" "flex"
            , style "align-items" "center"
            , style "justify-content" "space-between"
            , style "width" "100%"
            , style "min-height" "44px"
            , style "padding" "8px 12px"
            , style "text-align" "left"
            , style "cursor" "pointer"
            , style "background" (if darkMode then "#173b27" else "#dcfce7")
            , style "color" (if darkMode then "#dcfce7" else "#14532d")
            , style "border" ("1px solid " ++ if darkMode then "#3f7d54" else "#86efac")
            , style "border-radius" "6px"
            , style "outline-offset" "2px"
            ]
            [ span [] [ text titleText ]
            , span [ attribute "aria-hidden" "true" ] [ text (if expanded then "∧" else "∨") ]
            ]
        , div
            [ id contentId
            , attribute "data-testid" contentTestId
            , hidden (not expanded)
            , style "padding" "12px"
            , style "color" "inherit"
            ]
            content
        ]


{-| Semantic button roles defined by the BeeLog component standards.
Domain-specific exceptions (NFC, Voice, MatingState) retain their distinct colors
while inheriting shared sizing, spacing, and focus treatment.
-}
type ButtonRole
    = Primary
    | Save
    | Secondary
    | Neutral
    | Destructive
    | Nfc
    | Voice
    | MatingState String


buttonClass : ButtonRole -> String
buttonClass role =
    case role of
        Primary ->
            "ui-btn ui-btn-primary"

        Save ->
            "ui-btn ui-btn-primary save-action"

        Secondary ->
            "ui-btn ui-btn-secondary secondary-action"

        Neutral ->
            "ui-btn ui-btn-neutral"

        Destructive ->
            "ui-btn ui-btn-destructive destructive-action"

        Nfc ->
            "ui-btn ui-btn-nfc"

        Voice ->
            "ui-btn ui-btn-voice"

        MatingState stateSuffix ->
            "ui-btn mating-state-" ++ stateSuffix


compactButtonClass : ButtonRole -> String
compactButtonClass role =
    buttonClass role ++ " ui-btn-sm"


actionButton : ButtonRole -> List (Attribute msg) -> List (Html msg) -> Html msg
actionButton role attrs children =
    button ([ class (buttonClass role) ] ++ attrs) children


compactButton : ButtonRole -> List (Attribute msg) -> List (Html msg) -> Html msg
compactButton role attrs children =
    button ([ class (compactButtonClass role) ] ++ attrs) children


{-| Shared back navigation control. Every in-app back button uses this role so
the control keeps the same appearance, sizing, and focus treatment across views.
The visible label (localized per view) also becomes the accessible name.
-}
backButton : List (Attribute msg) -> msg -> String -> Html msg
backButton attrs msg label =
    actionButton Secondary (type_ "button" :: onClick msg :: attrs) [ text label ]


actionGroup : List (Html msg) -> Html msg
actionGroup children =
    div [ class "ui-action-group" ] children


formActions : List (Html msg) -> Html msg
formActions children =
    div [ class "ui-form-actions" ] children


itemActions : List (Html msg) -> Html msg
itemActions children =
    div [ class "ui-item-actions" ] children


card : List (Attribute msg) -> List (Html msg) -> Html msg
card attrs children =
    div ([ class "ui-card" ] ++ attrs) children


subcard : List (Attribute msg) -> List (Html msg) -> Html msg
subcard attrs children =
    div ([ class "ui-subcard" ] ++ attrs) children


pageHeader : List (Html msg) -> List (Html msg) -> Html msg
pageHeader titleChildren rightChildren =
    div [ class "ui-page-header" ]
        [ div [ class "ui-page-title-group" ] titleChildren
        , if List.isEmpty rightChildren then
            text ""

          else
            div [ class "ui-action-group" ] rightChildren
        ]


fieldLabel : String -> Html msg
fieldLabel labelText =
    label [ class "ui-label" ] [ text labelText ]


inputClass : String
inputClass =
    "ui-input"


selectClass : String
selectClass =
    "ui-select"


textareaClass : String
textareaClass =
    "ui-textarea"


modalView : List (Attribute msg) -> List (Html msg) -> Html msg
modalView panelAttrs children =
    div [ class "ui-modal-backdrop", style "position" "fixed" ]
        [ div ([ class "ui-modal-panel", attribute "role" "dialog", attribute "aria-modal" "true" ] ++ panelAttrs) children
        ]
