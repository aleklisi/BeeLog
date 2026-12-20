module Views.Notifications exposing (notificationsView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Ui.Components as Ui
import Types.Core exposing (Model, Msg(..))

notificationsView : CommonTranslations -> Model -> Html Msg
notificationsView t model =
    div []
        [ case model.shell.errorMessage of
            Just err ->
                div [ class "ui-banner-error", attribute "role" "alert" ]
                    [ span [] [ text (t.localize err) ]
                    , Ui.compactButton Ui.Neutral [ onClick ClearMessages, attribute "aria-label" (t.localize "Zamknij") ] [ text (t.localize "✕") ]
                    ]

            Nothing ->
                text (t.localize "")
        , case model.shell.successMessage of
            Just succ ->
                div [ class "ui-banner-success", attribute "role" "status" ]
                    [ span [] [ text (t.localize succ) ]
                    , Ui.compactButton Ui.Neutral [ onClick ClearMessages, attribute "aria-label" (t.localize "Zamknij") ] [ text (t.localize "✕") ]
                    ]

            Nothing ->
                text (t.localize "")
        ]
