module Views.Landing exposing (landingView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Ui.Components as Ui


landingView : Bool -> Bool -> Html msg
landingView english darkMode =
    let
        cardBg =
            if darkMode then
                "#1e1e1e"

            else
                "white"

        textColor =
            if darkMode then
                "#e0e0e0"

            else
                "#333333"

        headingColor =
            if darkMode then
                "#ffffff"

            else
                "#2c3e50"

        mutedColor =
            if darkMode then
                "#b0b0b0"

            else
                "#666"

        linkColor =
            if darkMode then
                "#86efac"

            else
                "#15803d"

        featuresPl =
            [ "Pasieki towarowe – ewidencja uli, korpusów, matek, prac, leczenia warrozy i zbiorów"
            , "Trutowiska – ewidencja matek i ulików weselnych oraz planowanie unasienniania"
            , "Hodowla matek – serie i kalendarz, przydział zasobów, ocena hodowlana i integracja z Trello"
            , "Praca w terenie – szybkie wpisy i obsługa tagów NFC przy ulach"
            , "Analiza pasieki – raporty zbiorów miodu, wykresy i monitoring warrozy"
            , "Publiczny katalog – profile pszczelarzy i pasiek, mapa oraz lista opublikowanych pasiek"
            , "Ustawienia – język i motyw, konfiguracja pasiek, hodowli i powiadomień"
            ]

        featuresEn =
            [ "Production apiaries – records for hives, boxes, queens, work, varroa treatment and harvests"
            , "Mating apiaries – queen and mating nuc records, plus mating schedules"
            , "Queen rearing – batches and calendar, resource assignment, breeding evaluation and Trello integration"
            , "Field work – quick entries and NFC tag support at hives"
            , "Apiary analysis – honey harvest reports, charts and varroa monitoring"
            , "Public directory – beekeeper and apiary profiles, with a map and published apiary list"
            , "Settings – language and theme, apiary, rearing and notification options"
            ]

        features =
            if english then featuresEn else featuresPl

        descriptionPl =
            "BeeLog pomaga prowadzić dokumentację pasiek i planować prace pszczelarskie. Łączy ewidencję uli i trutowisk, hodowlę matek, wpisy z pracy w terenie oraz analizę zbiorów i monitorowanie warrozy. Publiczny katalog pozwala pszczelarzom zaprezentować opublikowane pasieki."

        descriptionEn =
            "BeeLog helps beekeepers keep apiary records and plan their work. It brings together hive and mating apiary records, queen rearing, field notes, harvest analysis and varroa monitoring. The public directory lets beekeepers showcase their published apiaries."

        description =
            if english then descriptionEn else descriptionPl

        aboutTitle =
            if english then "About the project" else "O projekcie"

        featuresTitle =
            if english then "Available features" else "Dostępne funkcje"

        ctaText =
            if english then "Browse apiaries" else "Zobacz katalog pasiek"
    in
    div [ class "mx-auto flex max-w-3xl flex-col gap-6 py-10", attribute "data-testid" "public-landing-page" ]
        [ div [ class "flex flex-col gap-4" ]
            [ h1 [ class "text-3xl font-bold", style "color" headingColor ] [ text aboutTitle ]
            , p [ style "color" textColor, style "line-height" "1.6", style "font-size" "1.125rem" ] [ text description ]
            ]
        , div [ class "flex flex-col gap-3" ]
            [ h2 [ class "text-xl font-semibold", style "color" headingColor ] [ text featuresTitle ]
            , ul [ class "space-y-2", style "color" textColor ]
                (List.map
                    (\feature ->
                        li [ class "flex items-start gap-2" ]
                            [ span [ class "flex-shrink-0 mt-1", style "color" linkColor ] [ text "✓" ]
                            , span [] [ text feature ]
                            ]
                    )
                    features
                )
            ]
        , div [ class "rounded-lg border p-4", style "border-color" (if darkMode then "#374151" else "#d1d5db"), style "background-color" (if darkMode then "#1f2937" else "#f9fafb") ]
            [ p [ style "color" textColor, style "margin" "0 0 12px 0" ] [ text (if english then "Explore published beekeeper profiles on the map and in the list." else "Poznaj opublikowane profile pszczelarzy na mapie i liście.") ]
            , a [ href "/nasze-pasieki", attribute "data-public-path" "/nasze-pasieki", class "inline-flex items-center gap-1 font-medium", style "color" linkColor, style "text-decoration" "none" ]
                [ text ctaText
                , span [ attribute "aria-hidden" "true" ] [ text "→" ]
                ]
            ]
        ]
