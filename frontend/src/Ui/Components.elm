module Ui.Components exposing
    ( ButtonRole(..)
    , ButtonSize(..)
    , BadgeVariant(..)
    , actionButton
    , actionGroup
    , backButton
    , badge
    , buttonClass
    , buttonSizeClass
    , card
    , collapsibleSection
    , compactButton
    , compactButtonClass
    , emptyState
    , fieldLabel
    , formActions
    , inputClass
    , itemActions
    , listItem
    , listItemContent
    , listItemActions
    , modalView
    , pageHeader
    , selectClass
    , sectionHeader
    , subcard
    , table
    , tableHeader
    , tableRow
    , tableCell
    , tabs
    , tab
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
    div [ class "ui-field" ]
        [ button
            [ type_ "button"
            , class "ui-btn ui-btn-secondary settings-section-toggle"
            , onClick toggleMsg
            , attribute "aria-expanded" (if expanded then "true" else "false")
            , attribute "aria-controls" contentId
            , attribute "data-testid" toggleTestId
            , style "display" "flex"
            , style "align-items" "center"
            , style "justify-content" "space-between"
            , style "width" "100%"
            , style "text-align" "left"
            , style "border-bottom" ("2px solid " ++ (if darkMode then "#374151" else "#d1d5db"))
            , style "padding-bottom" (if expanded then "8px" else "0")
            ]
            [ span [] [ text titleText ]
            , span [ attribute "aria-hidden" "true" ] [ text (if expanded then "∧" else "∨") ]
            ]
        , div
            [ id contentId
            , attribute "data-testid" contentTestId
            , hidden (not expanded)
            , style "padding" "12px 0 0 0"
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


{-| Button size variants. Standard (default) meets 44px minimum touch target.
Compact (sm) is for icon-only or inline row actions where space is constrained.
-}
type ButtonSize
    = Standard
    | Compact


{-| Badge semantic variants for status indicators.
-}
type BadgeVariant
    = BadgeDefault
    | BadgePrimary
    | BadgeDestructive
    | BadgeWarning
    | BadgeInfo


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


buttonSizeClass : ButtonSize -> String
buttonSizeClass size =
    case size of
        Standard ->
            ""

        Compact ->
            " ui-btn-sm"


compactButtonClass : ButtonRole -> String
compactButtonClass role =
    buttonClass role ++ buttonSizeClass Compact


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


{-| Section header with optional action group on the right.
-}
sectionHeader : List (Html msg) -> List (Html msg) -> Html msg
sectionHeader titleChildren rightChildren =
    div [ class "ui-section-header" ]
        [ div [] titleChildren
        , if List.isEmpty rightChildren then
            text ""

          else
            div [ class "ui-action-group" ] rightChildren
        ]


{-| Tabs component with proper ARIA attributes.
-}
tabs : List (Html msg) -> Html msg
tabs children =
    div [ class "ui-tabs", attribute "role" "tablist" ] children


tab : Bool -> List (Attribute msg) -> List (Html msg) -> Html msg
tab selected attrs children =
    let
        selectedAttrs =
            if selected then
                [ attribute "aria-selected" "true", attribute "aria-current" "page" ]
            else
                [ attribute "aria-selected" "false" ]
    in
    button ([ class "ui-tab", attribute "role" "tab" ] ++ selectedAttrs ++ attrs) children


{-| Empty state component for lists and sections with no data.
-}
emptyState : String -> String -> Maybe (List (Html msg)) -> Html msg
emptyState iconText titleText actionChildren =
    div [ class "ui-empty-state" ]
        [ div [ class "ui-empty-state-icon" ] [ text iconText ]
        , h3 [ class "ui-empty-state-title" ] [ text titleText ]
        , case actionChildren of
            Just actions ->
                div [ class "ui-empty-state-action" ] actions

            Nothing ->
                text ""
        ]


{-| Badge component for status indicators.
-}
badge : BadgeVariant -> String -> Html msg
badge variant badgeText =
    let
        variantClass =
            case variant of
                BadgeDefault ->
                    "ui-badge"

                BadgePrimary ->
                    "ui-badge ui-badge-primary"

                BadgeDestructive ->
                    "ui-badge ui-badge-destructive"

                BadgeWarning ->
                    "ui-badge ui-badge-warning"

                BadgeInfo ->
                    "ui-badge ui-badge-info"
    in
    span [ class variantClass ] [ text badgeText ]


{-| Table components
-}
table : List (Attribute msg) -> List (Html msg) -> Html msg
table attrs children =
    Html.node "table" ([ class "ui-table" ] ++ attrs) children


tableHeader : List (Attribute msg) -> List (Html msg) -> Html msg
tableHeader attrs children =
    thead attrs children


tableRow : List (Attribute msg) -> List (Html msg) -> Html msg
tableRow attrs children =
    tr attrs children


tableCell : List (Attribute msg) -> List (Html msg) -> Html msg
tableCell attrs children =
    td attrs children


{-| List components
-}
listItem : List (Attribute msg) -> List (Html msg) -> Html msg
listItem attrs children =
    div ([ class "ui-list-item" ] ++ attrs) children


listItemContent : List (Attribute msg) -> List (Html msg) -> Html msg
listItemContent attrs children =
    div ([ class "ui-list-item-content" ] ++ attrs) children


listItemActions : List (Attribute msg) -> List (Html msg) -> Html msg
listItemActions attrs children =
    div ([ class "ui-list-item-actions" ] ++ attrs) children
