module Views.NotFound exposing (notFoundView)

import Html exposing (Html, a, div, h1, p, text)
import Html.Attributes exposing (class, href, style)
import Ui.Components as Ui


notFoundView : Bool -> Html msg
notFoundView english =
    div
        [ class "mx-auto max-w-md px-4 py-16 text-center"
        , style "padding" "48px 16px"
        , Html.Attributes.attribute "data-testid" "not-found-page"
        ]
        [ h1 [ class "text-4xl font-bold" ] [ text "404" ]
        , p [ style "margin-top" "16px" ]
            [ text
                (if english then
                    "This page does not exist."

                 else
                    "Ta strona nie istnieje."
                )
            ]
        , p [ style "margin-top" "24px" ]
            [ a [ href "/", class "underline" ]
                [ text
                    (if english then
                        "Back to the home page"

                     else
                        "Powrót na stronę główną"
                    )
                ]
            ]
        ]
