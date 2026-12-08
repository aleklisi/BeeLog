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
        ]
