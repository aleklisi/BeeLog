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
            [ "Pasieki i ule – ewidencja uli, korpusów, matek, trutowisk i ulików weselnych"
            , "Trutowiska – zarządzanie matkami, stanami ulików, planowanie unoszeń"
            , "Hodowla matek – serie hodowlane, ramki hodowlane, startery, finiszerzy, kalendarz"
            , "Praca w terenie / NFC – szybkie wpisy z telefonu, tagi NFC na ulu"
            , "Wydajność – raporty zbiorów miodu, analiza efektywności pasieczysk"
            , "Publiczne profile – prezentacja pasieki w katalogu, mapa pasiek"
            , "Ustawienia i konto – motywy, język, typy ramek, linie hodowlane, Trello"
            ]

        featuresEn =
            [ "Apiaries & hives – hive records, boxes, queens, mating hives and mating nucs"
            , "Mating hives – queen management, nuc states, mating scheduling"
            , "Queen rearing – rearing series, grafting frames, starters, finishers, calendar"
            , "Field work / NFC – quick mobile entries, NFC tags on hives"
            , "Performance – honey harvest reports, apiary efficiency analysis"
            , "Public profiles – showcase your apiary in the directory, apiary map"
            , "Settings & account – themes, language, frame types, breeder lines, Trello"
            ]

        features =
            if english then featuresEn else featuresPl

        descriptionPl =
            "BeeLog to aplikacja do zarządzania pasieką. Umożliwia prowadzenie ewidencji uli, trutowisk i ulików weselnych, planowanie hodowli matek, rejestrowanie prac w terenie oraz analizę wydajności zbiorów. Publiczny katalog pasiek pozwala na prezentację swojego pasieczyska."

        descriptionEn =
            "BeeLog is a beekeeping management app. It lets you track hives, mating hives and mating nucs, plan queen rearing, log field work, and analyze harvest performance. The public apiary directory lets you showcase your apiary."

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