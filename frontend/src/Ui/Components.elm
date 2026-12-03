module Ui.Components exposing
    ( ButtonRole(..)
    , actionButton
    , actionGroup
    , buttonClass
    , card
    , compactButton
    , compactButtonClass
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
