module Views.PrivacyPolicy exposing (privacyPolicyView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import Types.Core exposing (Model, Msg(..))
import Ui.Components as Ui

privacyPolicyView : CommonTranslations -> Model -> Html Msg
privacyPolicyView t model =
    if not model.shell.showPrivacyPolicy then
        text ""

    else
        let
            titleText =
                if t.isEnglish then
                    "Privacy policy and storage choices"

                else
                    "Polityka prywatności i pamięć przeglądarki"

            sections =
                if t.isEnglish then
                    [ ( "Controller and contact", "BeeLog is operated by the project operator. Contact the operator through the BeeLog project repository: github.com/aleklisi/BeeLog." )
                    , ( "Data and purposes", "Google account identifier and email are used to sign you in and associate your apiaries, hives, notes and settings with your account. The app stores the records you enter and uses them to provide beekeeping management features." )
                    , ( "Legal bases", "Account and requested app features are processed to provide the service (GDPR Article 6(1)(b)); service security and reliability may rely on legitimate interests (Article 6(1)(f)). Optional analytics or diagnostics are off unless you enable them (Article 6(1)(a), where consent is required)." )
                    , ( "Cookies and browser storage", "BeeLog does not use advertising cookies. Firebase Authentication stores sign-in state in browser-managed storage. Local storage keeps your language, theme and this privacy choice. Cloud Firestore offline cache (IndexedDB) and a Service Worker store app shell files and recently loaded data in your browser so BeeLog remains usable offline and queues field notes until connectivity returns. These are needed for sign-in, offline operation or to remember your preferences. Optional analytics/diagnostics remain off by default." )
                    , ( "Weather context (Open-Meteo)", "When you click “Add weather” in a hive note or varroa measurement, BeeLog sends rounded apiary coordinates (2 decimal places) and the selected date to Open-Meteo (api.open-meteo.com) to retrieve temperature, wind speed and precipitation. No name, email, account identifier or apiary name is sent. The locality name shown next to the weather is taken from your public profile address or OpenStreetMap Nominatim. The weather result is cached only in your browser's local storage. Weather data is fetched only on demand and is not required to save notes." )
                    , ( "Retention and processors", "Account data is kept while your account is active. You can request deletion from Settings; the app deletes account data through Firebase services. Google Firebase provides authentication and cloud database services and processes data under its service terms. Provider backups and security logs may have separate limited retention." )
                    , ( "Your rights", "Depending on the applicable conditions, you may request access, correction, erasure, restriction, portability or object to processing. You may withdraw consent at any time for future processing. You may complain to the President of the Polish Personal Data Protection Office (PUODO). Use the repository contact above to submit a privacy request." )
                    ]

                else
                    [ ( "Administrator i kontakt", "BeeLog jest prowadzony przez operatora projektu. Skontaktuj się z operatorem przez repozytorium projektu BeeLog: github.com/aleklisi/BeeLog." )
                    , ( "Dane i cele", "Identyfikator i adres e-mail konta Google służą do logowania oraz przypisania pasieczysk, uli, notatek i ustawień do konta. Aplikacja przechowuje wprowadzone przez Ciebie dane, aby udostępniać funkcje zarządzania pasieką." )
                    , ( "Podstawy prawne", "Konto i żądane funkcje aplikacji są przetwarzane w celu świadczenia usługi (art. 6 ust. 1 lit. b RODO); bezpieczeństwo i niezawodność mogą opierać się na prawnie uzasadnionym interesie (art. 6 ust. 1 lit. f). Opcjonalna analityka lub diagnostyka jest wyłączona, dopóki jej nie włączysz (art. 6 ust. 1 lit. a, gdy zgoda jest wymagana)." )
                    , ( "Pliki cookie i pamięć przeglądarki", "BeeLog nie używa reklamowych plików cookie. Firebase Authentication zapisuje stan logowania w pamięci zarządzanej przez przeglądarkę. Pamięć lokalna przechowuje język, motyw i tę decyzję prywatności. Pamięć offline Cloud Firestore (IndexedDB) oraz Service Worker przechowują pliki powłoki aplikacji i ostatnio wczytane dane, aby BeeLog działał bez zasięgu sieci i kolejkował notatki terenowe do synchronizacji. Są one potrzebne do logowania, pracy offline lub zapamiętania preferencji. Opcjonalna analityka/diagnostyka jest domyślnie wyłączona." )
                    , ( "Kontekst pogodowy (Open-Meteo)", "Po kliknięciu „Dodaj pogodę” w notatce ula lub pomiarze warrozy BeeLog wysyła zaokrąglone współrzędne pasieki (2 miejsca po przecinku) oraz wybraną datę do Open-Meteo (api.open-meteo.com), aby pobrać temperaturę, prędkość wiatru i opady. Nie są wysyłane imię, adres e-mail, identyfikator konta ani nazwa pasieki. Nazwa miejscowości wyświetlana obok pogody pochodzi z adresu w Twoim profilu publicznym lub z OpenStreetMap Nominatim. Wynik pogodowy jest przechowywany wyłącznie w pamięci lokalnej przeglądarki. Dane pogodowe są pobierane tylko na żądanie i nie są wymagane do zapisania notatki." )
                    , ( "Retencja i podmioty przetwarzające", "Dane konta są przechowywane, gdy konto jest aktywne. Usunięcie konta możesz zlecić w Ustawieniach; aplikacja usuwa dane konta za pośrednictwem usług Firebase. Google Firebase dostarcza uwierzytelnianie i bazę danych w chmurze oraz przetwarza dane zgodnie z warunkami swoich usług. Kopie zapasowe i logi bezpieczeństwa dostawcy mogą mieć odrębny, ograniczony okres przechowywania." )
                    , ( "Twoje prawa", "Na warunkach określonych w przepisach możesz żądać dostępu do danych, ich sprostowania, usunięcia, ograniczenia przetwarzania lub przeniesienia oraz wnieść sprzeciw. Zgodę możesz wycofać na przyszłość. Możesz złożyć skargę do Prezesa Urzędu Ochrony Danych Osobowych (PUODO). Wniosek dotyczący prywatności zgłoś przez podane wyżej repozytorium." )
                    ]

            renderSection ( heading, body ) =
                section [] [ h3 [ style "margin-bottom" "4px" ] [ text heading ], p [ style "margin-top" "0", style "line-height" "1.5" ] [ text body ] ]
        in
        div [ style "position" "fixed", style "inset" "0", style "z-index" "2000", style "display" "grid", style "place-items" "center", style "padding" "16px", style "background" "rgba(0,0,0,.6)", attribute "data-testid" "privacy-policy-modal" ]
            [ div
                [ attribute "role" "dialog"
                , attribute "aria-modal" "true"
                , attribute "aria-labelledby" "privacy-policy-title"
                , style "position" "relative"
                , style "background"
                    (if model.shell.darkMode then
                        "#1e1e1e"

                     else
                        "white"
                    )
                , style "color"
                    (if model.shell.darkMode then
                        "#eee"

                     else
                        "#222"
                    )
                , style "padding" "24px"
                , style "border-radius" "8px"
                , style "width" "min(720px, 94vw)"
                , style "max-height" "88vh"
                , style "overflow-y" "auto"
                ]
                [ Ui.compactButton Ui.Secondary
                    [ onClick ClosePrivacyPolicy
                    , attribute "data-testid" "close-privacy-policy"
                    , attribute "aria-label"
                        (if t.isEnglish then
                            "Close policy"

                         else
                            "Zamknij politykę"
                        )
                    ]
                    [ text "✕" ]
                , h2 [ id "privacy-policy-title", class "text-2xl font-bold" ] [ text titleText ]
                , p []
                    [ text
                        (if t.isEnglish then
                            "Last updated: 20 November 2026."

                         else
                            "Aktualizacja: 20 listopada 2026 r."
                        )
                    ]
                , div [] (List.map renderSection sections)
                , Ui.actionButton Ui.Secondary [ onClick ClosePrivacyPolicy, attribute "data-testid" "close-privacy-policy-btn" ]
                    [ text
                        (if t.isEnglish then
                            "Close"

                         else
                            "Zamknij"
                        )
                    ]
                ]
            ]
