module Views.ConsentBanner exposing (consentBannerView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Ui.Components as Ui
import Types.Core exposing (Model, Msg(..))

consentBannerView : CommonTranslations -> Model -> Html Msg
consentBannerView t model =
    if model.shell.consentDecided then
        text ""

    else
        div
            [ style "position" "fixed"
            , style "left" "0"
            , style "right" "0"
            , style "bottom" "0"
            , style "z-index" "1500"
            , style "padding" "16px"
            , style "background"
                (if model.shell.darkMode then
                    "#202a35"

                 else
                    "#fff"
                )
            , style "color"
                (if model.shell.darkMode then
                    "#f1f5f9"

                 else
                    "#1f2937"
                )
            , style "box-shadow" "0 -2px 12px #0003"
            , attribute "data-testid" "consent-banner"
            ]
            [ div [ style "max-width" "800px", style "margin" "0 auto" ]
                [ p [ style "margin-top" "0" ]
                    [ text
                        (if t.isEnglish then
                            "BeeLog uses essential browser storage for sign-in and preferences. Optional diagnostics and analytics are off by default."

                         else
                            "BeeLog korzysta z niezbędnej pamięci przeglądarki do logowania i zapamiętania ustawień. Opcjonalna diagnostyka i analityka są domyślnie wyłączone."
                        )
                    ]
                , Ui.actionGroup
                    [ Ui.actionButton Ui.Secondary [ onClick (SetConsent { necessary = True, analytics = False }), attribute "data-testid" "consent-necessary" ]
                        [ text
                            (if t.isEnglish then
                                "Only necessary"

                             else
                                "Tylko niezbędne"
                            )
                        ]
                    , Ui.actionButton Ui.Primary [ onClick (SetConsent { necessary = True, analytics = True }), attribute "data-testid" "consent-all" ]
                        [ text
                            (if t.isEnglish then
                                "Allow all"

                             else
                                "Zezwól na wszystkie"
                            )
                        ]
                    , Ui.actionButton Ui.Secondary [ onClick OpenPrivacyPolicy, attribute "data-testid" "consent-privacy-policy" ]
                        [ text
                            (if t.isEnglish then
                                "Privacy policy"

                             else
                                "Polityka prywatności"
                            )
                        ]
                    ]
                ]
            ]
