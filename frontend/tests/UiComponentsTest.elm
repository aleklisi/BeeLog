module UiComponentsTest exposing (suite)

import Expect
import Html
import Html.Attributes as Attr
import Test exposing (..)
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Ui.Components exposing (..)


suite : Test
suite =
    describe "Ui.Components"
        [ test "primary and save roles map to shared primary classes" <|
            \() ->
                Expect.all
                    [ \() -> Expect.equal "ui-btn ui-btn-primary" (buttonClass Primary)
                    , \() -> Expect.equal "ui-btn ui-btn-primary save-action" (buttonClass Save)
                    ]
                    ()
        , test "secondary, neutral, and destructive roles are distinct" <|
            \() ->
                Expect.all
                    [ \() -> Expect.equal "ui-btn ui-btn-secondary secondary-action" (buttonClass Secondary)
                    , \() -> Expect.equal "ui-btn ui-btn-neutral" (buttonClass Neutral)
                    , \() -> Expect.equal "ui-btn ui-btn-destructive destructive-action" (buttonClass Destructive)
                    ]
                    ()
        , test "domain-specific roles preserve domain classes" <|
            \() ->
                Expect.all
                    [ \() -> Expect.equal "ui-btn ui-btn-nfc" (buttonClass Nfc)
                    , \() -> Expect.equal "ui-btn ui-btn-voice" (buttonClass Voice)
                    , \() -> Expect.equal "ui-btn mating-state-m" (buttonClass (MatingState "m"))
                    ]
                    ()
        , test "compactButton adds ui-btn-sm modifier" <|
            \() ->
                compactButton Destructive [ Attr.title "Delete" ] []
                    |> Query.fromHtml
                    |> Query.has [ Selector.classes [ "ui-btn", "ui-btn-destructive", "destructive-action", "ui-btn-sm" ] ]
        , test "neutral compact buttons keep an accessible name and neutral role" <|
            \() ->
                compactButton Neutral [ Attr.attribute "aria-label" "Reorder hive" ] [ Html.text "⠿" ]
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.classes [ "ui-btn", "ui-btn-neutral", "ui-btn-sm" ]
                        , Selector.attribute (Attr.attribute "aria-label" "Reorder hive")
                        ]
        , test "backButton uses the shared secondary role and forwards attributes" <|
            \() ->
                backButton [ Attr.attribute "data-testid" "back" ] () "← Powrót"
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.classes [ "ui-btn", "ui-btn-secondary", "secondary-action" ]
                        , Selector.attribute (Attr.attribute "type" "button")
                        , Selector.attribute (Attr.attribute "data-testid" "back")
                        , Selector.text "← Powrót"
                        ]
        , test "formActions groups action buttons inside ui-form-actions" <|
            \() ->
                formActions
                    [ actionButton Secondary [] []
                    , actionButton Save [] []
                    ]
                    |> Query.fromHtml
                    |> Expect.all
                        [ Query.has [ Selector.class "ui-form-actions" ]
                        , Query.has [ Selector.containing [ Selector.class "ui-btn-secondary" ] ]
                        , Query.has [ Selector.containing [ Selector.class "save-action" ] ]
                        ]
        , test "modalView renders accessible dialog role and modal panel" <|
            \() ->
                modalView [] []
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-modal-backdrop"
                        , Selector.containing
                            [ Selector.class "ui-modal-panel"
                            , Selector.attribute (Attr.attribute "role" "dialog")
                            , Selector.attribute (Attr.attribute "aria-modal" "true")
                            ]
                        ]
        , test "buttonSizeClass returns empty for Standard and ui-btn-sm for Compact" <|
            \() ->
                Expect.all
                    [ \() -> Expect.equal "" (buttonSizeClass Standard)
                    , \() -> Expect.equal " ui-btn-sm" (buttonSizeClass Compact)
                    ]
                    ()
        , test "sectionHeader renders ui-section-header with title and actions" <|
            \() ->
                sectionHeader [ Html.text "Section Title" ] [ actionButton Primary [] [ Html.text "Action" ] ]
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-section-header"
                        , Selector.containing [ Selector.text "Section Title" ]
                        , Selector.containing [ Selector.class "ui-btn-primary" ]
                        ]
        , test "sectionHeader without actions renders only title group" <|
            \() ->
                sectionHeader [ Html.text "Title Only" ] []
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-section-header"
                        , Selector.containing [ Selector.text "Title Only" ]
                        ]
        , test "tabs renders ui-tabs with tablist role" <|
            \() ->
                tabs [ tab True [] [ Html.text "Tab 1" ], tab False [] [ Html.text "Tab 2" ] ]
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-tabs"
                        , Selector.attribute (Attr.attribute "role" "tablist")
                        , Selector.containing [ Selector.class "ui-tab", Selector.attribute (Attr.attribute "aria-selected" "true") ]
                        , Selector.containing [ Selector.class "ui-tab", Selector.attribute (Attr.attribute "aria-selected" "false") ]
                        ]
        , test "tab renders button with role tab and aria-selected" <|
            \() ->
                tab True [ Attr.attribute "data-testid" "tab1" ] [ Html.text "Active" ]
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-tab"
                        , Selector.attribute (Attr.attribute "role" "tab")
                        , Selector.attribute (Attr.attribute "aria-selected" "true")
                        , Selector.attribute (Attr.attribute "aria-current" "page")
                        , Selector.attribute (Attr.attribute "data-testid" "tab1")
                        , Selector.text "Active"
                        ]
        , test "emptyState renders ui-empty-state with icon, title, and action" <|
            \() ->
                emptyState "📭" "No items" (Just [ actionButton Primary [] [ Html.text "Create" ] ])
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-empty-state"
                        , Selector.containing [ Selector.class "ui-empty-state-icon", Selector.text "📭" ]
                        , Selector.containing [ Selector.class "ui-empty-state-title", Selector.text "No items" ]
                        , Selector.containing [ Selector.class "ui-empty-state-action", Selector.class "ui-btn-primary" ]
                        ]
        , test "emptyState without action renders without action area" <|
            \() ->
                emptyState "📭" "No items" Nothing
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-empty-state"
                        , Selector.containing [ Selector.class "ui-empty-state-icon" ]
                        , Selector.containing [ Selector.class "ui-empty-state-title" ]
                        ]
        , test "badge renders correct variant classes" <|
            \() ->
                Expect.all
                    [ \() -> badge BadgeDefault "Default" |> Query.fromHtml |> Query.has [ Selector.class "ui-badge", Selector.text "Default" ]
                    , \() -> badge BadgePrimary "Primary" |> Query.fromHtml |> Query.has [ Selector.class "ui-badge", Selector.class "ui-badge-primary", Selector.text "Primary" ]
                    , \() -> badge BadgeDestructive "Error" |> Query.fromHtml |> Query.has [ Selector.class "ui-badge", Selector.class "ui-badge-destructive", Selector.text "Error" ]
                    , \() -> badge BadgeWarning "Warning" |> Query.fromHtml |> Query.has [ Selector.class "ui-badge", Selector.class "ui-badge-warning", Selector.text "Warning" ]
                    , \() -> badge BadgeInfo "Info" |> Query.fromHtml |> Query.has [ Selector.class "ui-badge", Selector.class "ui-badge-info", Selector.text "Info" ]
                    ]
                    ()
        , test "table renders ui-table" <|
            \() ->
                table [] [ tableHeader [] [ tableRow [] [ tableCell [] [ Html.text "Header" ] ] ] ]
                    |> Query.fromHtml
                    |> Query.has [ Selector.class "ui-table" ]
        , test "listItem renders ui-list-item with content and actions" <|
            \() ->
                listItem []
                    [ listItemContent [] [ Html.text "Item content" ]
                    , listItemActions [] [ actionButton Secondary [] [ Html.text "Edit" ] ]
                    ]
                    |> Query.fromHtml
                    |> Query.has
                        [ Selector.class "ui-list-item"
                        , Selector.containing [ Selector.class "ui-list-item-content", Selector.text "Item content" ]
                        , Selector.containing [ Selector.class "ui-list-item-actions", Selector.class "ui-btn-secondary" ]
                        ]
        ]
