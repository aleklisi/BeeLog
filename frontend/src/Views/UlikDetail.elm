module Views.UlikDetail exposing (ulikDetailView, statusBadge, statusBadgeWithTestId, statusColors, getActiveChamber)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Types.Core exposing (..)
import Types.Ulik exposing (..)
import Types.User exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import I18n.UlikDetail exposing (UlikDetailTranslations)
import Ui.Components as Ui


statusColors : UlikState -> ( String, String )
statusColors state =
    case state of
        Bezmatek ->
            ( "#e74c3c", "#ffffff" )

        ZMatecznikiem ->
            ( "#f7dc6f", "#422006" )

        MatkaWygryziona ->
            ( "#d4ac0d", "#422006" )

        MatkaCzerwi ->
            ( "#27ae60", "#ffffff" )

        PustyUlik ->
            ( "#64748b", "#ffffff" )

        PotentiallyUnmated ->
            ( "#f39c12", "#2c3e50" )

        PotentiallyMatedLaying ->
            ( "#16a085", "#ffffff" )


statusBadgeWithTestId : String -> (String -> String) -> UlikState -> Html Msg
statusBadgeWithTestId testId localize state =
    let
        ( background, foreground ) =
            statusColors state
    in
    span
        [ style "display" "inline-block"
        , style "padding" "4px 10px"
        , style "border-radius" "9999px"
        , style "background" background
        , style "color" foreground
        , style "font-weight" "700"
        , style "border" "2px solid currentColor"
        , attribute "data-testid" testId
        ]
        [ text (localize (ulikStateLabel state)) ]


statusBadge : (String -> String) -> UlikState -> Html Msg
statusBadge localize state =
    statusBadgeWithTestId "mating-hive-current-status" localize state


ulikTimelineView : UlikDetailTranslations -> Model -> UlikWeselny -> Html Msg
ulikTimelineView t model ulik =
    if ulik.expectedHatchDate == "" then
        div [ style "font-size" "12px", style "color" (if model.shell.darkMode then "#888" else "#777"), style "font-style" "italic", style "margin-top" "5px" ]
            [ text (t.localize "Oś czasu: brak daty wygryzienia") ]
    else
        let
            maybeHatch = parseDate ulik.expectedHatchDate
            maybeMating = if ulik.expectedMatingDate /= "" then parseDate ulik.expectedMatingDate else Nothing
            maybeNow = if model.shell.currentDate /= "" then parseDate model.shell.currentDate else Nothing
            maybeIntro = ulik.queenIntroducedAt |> Maybe.andThen parseDate
        in
        case maybeHatch of
            Just (hy, hm, hd) ->
                let
                    hDays = dateToDays hy hm hd
                    mDays = case maybeMating of
                        Just (my, mm, md) -> dateToDays my mm md
                        Nothing -> hDays + model.config.hatchingToMatingDays
                    d30Days = hDays + 30
                    nowDays = case maybeNow of
                        Just (ty, tm, td) -> dateToDays ty tm td
                        Nothing -> hDays
                    maybeIntroDays = Maybe.map (\(iy, im, id) -> dateToDays iy im id) maybeIntro

                    baseMin = Basics.min (Basics.min hDays nowDays) (Basics.min mDays d30Days)
                    minDays = (case maybeIntroDays of
                        Just iDays -> Basics.min baseMin iDays
                        Nothing -> baseMin) - 5
                    maxDays = Basics.max (Basics.max hDays nowDays) (Basics.max mDays d30Days) + 10
                    spanDays = Basics.max 1 (maxDays - minDays)

                    toPct days =
                        let
                            pct = toFloat (days - minDays) / toFloat spanDays * 100
                        in
                        clamp 0 100 pct

                    hPct = toPct hDays
                    mPct = toPct mDays
                    d30Pct = toPct d30Days
                    nowPct = toPct nowDays
                in
                div [ style "margin-top" "10px", style "font-size" "12px", attribute "data-testid" "ulik-timeline" ]
                    [ div [ style "font-weight" "bold", style "margin-bottom" "3px", style "color" (if model.shell.darkMode then "#ccc" else "#555") ]
                        [ text (t.localize "Oś czasu cyklu matki:") ]
                    , div [ style "position" "relative", style "height" "14px", style "background" (if model.shell.darkMode then "#333" else "#e0e0e0"), style "border-radius" "7px", style "overflow" "hidden", style "margin-bottom" "5px" ]
                        [ div [ style "position" "absolute", style "top" "0", style "left" "0", style "width" (String.fromFloat hPct ++ "%"), style "height" "100%", style "background" "#f7dc6f", title (t.localize "Do wygryzienia (jasno żółty)") ] []
                        , div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat hPct ++ "%"), style "width" (String.fromFloat (Basics.max 0 (mPct - hPct)) ++ "%"), style "height" "100%", style "background" "#d4ac0d", title (t.localize "Wygryzienie do unasiennienia (ciemno żółty)") ] []
                        , div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat mPct ++ "%"), style "width" (String.fromFloat (Basics.max 0 (d30Pct - mPct)) ++ "%"), style "height" "100%", style "background" "#27ae60", title (t.localize "Okres po unasiennieniu") ] []
                        , div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat d30Pct ++ "%"), style "width" (String.fromFloat (Basics.max 0 (100 - d30Pct)) ++ "%"), style "height" "100%", style "background" "#e74c3c", title (t.localize "Po 30 dniach od wygryzienia (czerwony - deadline)") ] []
                        , case ( maybeIntroDays, ulik.queenIntroducedAt ) of
                            ( Just iDays, Just introStr ) ->
                                div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat (toPct iDays) ++ "%"), style "width" "3px", style "height" "100%", style "background" "#8e44ad", style "z-index" "2", title (t.localize "Podłożenie matki: " ++ introStr), attribute "data-testid" "timeline-intro-marker" ] []
                            _ ->
                                text ""
                        , div [ style "position" "absolute", style "top" "0", style "left" (String.fromFloat nowPct ++ "%"), style "width" "3px", style "height" "100%", style "background" "#3498db", style "z-index" "2", title ("Teraz: " ++ model.shell.currentDate) ] []
                        ]
                    , div [ style "display" "flex", style "justify-content" "space-between", style "flex-wrap" "wrap", style "gap" "6px", style "font-size" "10px", style "color" (if model.shell.darkMode then "#aaa" else "#666") ]
                        [ span [] [ text ("Teraz: " ++ (if model.shell.currentDate == "" then "-" else model.shell.currentDate)) ]
                        , case ulik.queenIntroducedAt of
                            Just introStr ->
                                span [] [ text ("Podłoż.: " ++ introStr) ]
                            Nothing ->
                                text ""
                        , span [] [ text ("Wygryz.: " ++ ulik.expectedHatchDate) ]
                        , span [] [ text ("Unasien.: " ++ (if ulik.expectedMatingDate == "" then "-" else ulik.expectedMatingDate)) ]
                        , span [] [ text ("+30 dni: " ++ addDaysToDateString 30 ulik.expectedHatchDate) ]
                        ]
                    ]
            _ ->
                text (t.localize "")


ulikDetailTabsBar : UlikDetailTranslations -> Model -> Html Msg
ulikDetailTabsBar t model =
    let
        isMain =
            model.ulikDetail.ulikDetailTab == UlikMainTab
    in
    div [ attribute "data-testid" "ulik-detail-tabs", class "flex flex-wrap gap-2", attribute "role" "tablist" ]
        [ ulikDetailTabButton t model UlikMainTab isMain
        , ulikDetailTabButton t model UlikSettingsTab (not isMain)
        ]


ulikChamberTabsBar : UlikDetailTranslations -> Model -> UlikWeselny -> Html Msg
ulikChamberTabsBar t model ulik =
    let
        activeId =
            model.ulikDetail.activeUlikChamber |> Maybe.withDefault (List.head ulik.chambers |> Maybe.map .id |> Maybe.withDefault "")
    in
    if List.length ulik.chambers <= 1 then
        text ""

    else
        div [ attribute "data-testid" "ulik-chamber-tabs", class "flex flex-wrap gap-2", attribute "role" "tablist", style "margin-bottom" "15px" ]
            (List.map
                (\chamber ->
                    let
                        isActive =
                            chamber.id == activeId
                    in
                    button
                        [ onClick (SetActiveUlikChamber (Just chamber.id))
                        , attribute "data-testid" ("ulik-chamber-tab-" ++ chamber.label)
                        , attribute "aria-selected" (if isActive then "true" else "false")
                        , attribute "role" "tab"
                        , type_ "button"
                        , class
                            ("ui-tab px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer min-h-11 "
                                ++ (if isActive then
                                        "bg-emerald-700 text-white shadow-sm"

                                    else if model.shell.darkMode then
                                        "bg-emerald-900/30 text-emerald-300 hover:bg-emerald-900/50 border border-emerald-800"

                                    else
                                        "bg-emerald-100 text-emerald-800 hover:bg-emerald-200 border border-emerald-300"
                                   )
                            )
                        ]
                        [ text chamber.label ]
                )
                ulik.chambers
            )


ulikDetailTabButton : UlikDetailTranslations -> Model -> UlikDetailTab -> Bool -> Html Msg
ulikDetailTabButton t model tab isActive =
    let
        ( testId, label ) =
            case tab of
                UlikMainTab ->
                    ( "ulik-detail-tab-main", t.ulikMainTab )

                UlikSettingsTab ->
                    ( "ulik-detail-tab-settings", t.ulikSettingsTab )
    in
    button
        [ onClick (SetUlikDetailTab tab)
        , attribute "data-testid" testId
        , attribute "aria-selected"
            (if isActive then
                "true"

             else
                "false"
            )
        , attribute "role" "tab"
        , type_ "button"
        , class
            ("ui-tab px-4 py-2 font-medium rounded-lg text-sm transition-colors cursor-pointer min-h-11 "
                ++ (if isActive then
                        "bg-emerald-700 text-white shadow-sm"

                    else if model.shell.darkMode then
                        "bg-emerald-900/30 text-emerald-300 hover:bg-emerald-900/50 border border-emerald-800"

                    else
                        "bg-emerald-100 text-emerald-800 hover:bg-emerald-200 border border-emerald-300"
                   )
            )
        ]
        [ text label ]


ulikSettingsView : UlikDetailTranslations -> Model -> UlikWeselny -> String -> String -> String -> String -> String -> Html Msg
ulikSettingsView t model ulik actualApiaryId headingColor inputBg inputColor inputBorder =
    div []
        [ label [] [ text (t.localize "Nazwa / Numer uliku:") ]
        , input [ type_ "text", value ulik.name, onInput (\val -> UpdateUlikField actualApiaryId ulik.id "name" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
        , label [] [ text (t.localize "Typ ula:") ]
        , select [ onInput (\val -> UpdateUlikField actualApiaryId ulik.id "hiveType" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
            (List.map (\ut -> option [ value ut.name, selected (ulik.hiveType == ut.name) ] [ text ut.name ]) model.config.ulikTypes)
        , label [] [ text (t.localize "Liczba komór:") ]
        , input [ type_ "number", Html.Attributes.min "1", Html.Attributes.max "4", value (String.fromInt ulik.chambersCount), onInput (\val -> UpdateUlikField actualApiaryId ulik.id "chambersCount" (String.toInt val |> Maybe.withDefault 1 |> String.fromInt)), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
        , label [] [ text (t.localize "Spodziewany termin wygryzienia:") ]
        , input [ type_ "date", value ulik.expectedHatchDate, onInput (\val -> UpdateUlikField actualApiaryId ulik.id "expectedHatchDate" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
        , label [] [ text (t.localize "Spodziewany termin unasiennienia (+10 dni):") ]
        , div [ style "display" "flex", style "align-items" "center", style "gap" "10px", style "margin-bottom" "10px", style "flex-wrap" "wrap" ]
            [ input [ type_ "date", value ulik.expectedMatingDate, readonly True, style "flex" "1", style "min-width" "200px", style "padding" "10px", style "font-size" "16px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
            , matingDateHint t model ulik
            ]
        , label [] [ text (t.localize "Data podłożenia matki:") ]
        , div [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "margin-bottom" "10px", style "flex-wrap" "wrap" ]
            [ input
                [ type_ "date"
                , value (Maybe.withDefault "" ulik.queenIntroducedAt)
                , onInput (\val -> UpdateUlikQueenIntroducedAt actualApiaryId ulik.id (if val == "" then Nothing else Just val))
                , attribute "data-testid" "ulik-queen-introduced-at"
                , if model.shell.currentDate /= "" then Html.Attributes.max model.shell.currentDate else class ""
                , style "flex" "1"
                , style "min-width" "180px"
                , style "padding" "10px"
                , style "font-size" "16px"
                , style "background" inputBg
                , style "color" inputColor
                , style "border" inputBorder
                , style "box-sizing" "border-box"
                ]
                []
            , Ui.actionButton Ui.Secondary
                [ attribute "data-testid" "set-intro-today-btn"
                , onClick (UpdateUlikQueenIntroducedAt actualApiaryId ulik.id (if model.shell.currentDate /= "" then Just model.shell.currentDate else Nothing))
                ]
                [ text (t.localize "Ustaw na dzisiaj") ]
            , if ulik.queenIntroducedAt /= Nothing then
                Ui.actionButton Ui.Destructive
                    [ attribute "data-testid" "clear-intro-date-btn"
                    , onClick (UpdateUlikQueenIntroducedAt actualApiaryId ulik.id Nothing)
                    ]
                    [ text (t.localize "Wyczyść") ]
              else
                text ""
            ]
        , case model.ulikDetail.ulikIntroDateError of
            Just errMsg ->
                p [ style "color" "#e74c3c", style "font-size" "13px", style "margin" "0 0 10px 0", attribute "data-testid" "intro-date-validation-error" ]
                    [ text (t.localize errMsg) ]
            Nothing ->
                text ""
        , label [] [ text (t.localize "Czy jest tam matka:") ]
        , select [ onInput (\val -> UpdateUlikField actualApiaryId ulik.id "hasQueen" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
            [ option [ value "true", selected ulik.hasQueen ] [ text (t.localize "Tak") ]
            , option [ value "false", selected (not ulik.hasQueen) ] [ text (t.localize "Nie") ]
            ]
        , if ulik.hasQueen then
            div []
                [ label [] [ text (t.localize "Rasa i linia matki:") ]
                , let
                    allBreedLines =
                        if List.member ulik.queen.breedLine model.config.breedLines || ulik.queen.breedLine == "" then
                            model.config.breedLines
                        else
                            model.config.breedLines ++ [ ulik.queen.breedLine ]
                  in
                  select [ onInput (\val -> UpdateUlikField actualApiaryId ulik.id "queen.breedLine" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                    (List.map (\bl -> option [ value bl, selected (ulik.queen.breedLine == bl) ] [ text bl ]) allBreedLines)
                , label [] [ text (t.localize "Obecność Opalitka:") ]
                , select [ attribute "data-testid" "ulik-queen-has-opalit", onInput (\val -> UpdateUlikField actualApiaryId ulik.id "queen.hasOpalit" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                    [ option [ value "true", selected ulik.queen.hasOpalit ] [ text (t.localize "Tak (Opalitka)") ]
                    , option [ value "false", selected (not ulik.queen.hasOpalit) ] [ text (t.localize "Nie") ]
                    ]
                , queenOpalitView t ulik inputBg inputColor inputBorder actualApiaryId
                ]
          else
            text (t.localize "")
        , nfcLinkView t ulik inputBg inputColor inputBorder
        ]


matingDateHint : UlikDetailTranslations -> Model -> UlikWeselny -> Html Msg
matingDateHint t model ulik =
    if getUlikState ulik == MatkaWygryziona && ulik.expectedHatchDate /= "" && model.shell.currentDate /= "" then
        let
            hatchParsed = parseDate ulik.expectedHatchDate
            todayParsed = parseDate model.shell.currentDate
        in
        case (hatchParsed, todayParsed) of
            (Just (hy, hm, hd), Just (ty, tm, td)) ->
                let
                    hDays = dateToDays hy hm hd
                    tDays = dateToDays ty tm td
                    diff = tDays - hDays
                in
                if diff < 10 then
                    span [ title (t.localize "Oczekiwanie na unasiennienie (przed terminem)"), style "font-size" "18px" ] [ text (t.localize "❓") ]
                else if diff >= 10 && diff <= 21 then
                    span [ style "background" "#27ae60", style "color" "white", style "padding" "4px 8px", style "border-radius" "4px", style "font-size" "12px", style "font-weight" "bold", title (t.localize "W terminie (10-21 dni od wygryzienia)") ] [ text (t.localize "✓ W terminie") ]
                else
                    span [ style "background" "#e74c3c", style "color" "white", style "padding" "4px 8px", style "border-radius" "4px", style "font-size" "12px", style "font-weight" "bold", title (t.localize "Przekroczono termin (>21 dni)") ] [ text (t.localize "✗ Przekroczony") ]
            _ ->
                text (t.localize "")
    else
        text (t.localize "")


queenOpalitView : UlikDetailTranslations -> UlikWeselny -> String -> String -> String -> String -> Html Msg
queenOpalitView t ulik inputBg inputColor inputBorder actualApiaryId =
    if ulik.queen.hasOpalit then
        div []
            [ label [] [ text (t.localize "Kolor Opalitka:") ]
            , select [ attribute "data-testid" "ulik-queen-color", onInput (\val -> UpdateUlikField actualApiaryId ulik.id "queen.color" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ]
                [ option [ value "Biały", selected (ulik.queen.color == "Biały") ] [ text (t.localize "Biały") ]
                , option [ value "Żółty", selected (ulik.queen.color == "Żółty") ] [ text (t.localize "Żółty") ]
                , option [ value "Czerwony", selected (ulik.queen.color == "Czerwony") ] [ text (t.localize "Czerwony") ]
                , option [ value "Zielony", selected (ulik.queen.color == "Zielony") ] [ text (t.localize "Zielony") ]
                , option [ value "Niebieski", selected (ulik.queen.color == "Niebieski") ] [ text (t.localize "Niebieski") ]
                , option [ value "Czarny", selected (ulik.queen.color == "Czarny") ] [ text (t.localize "Czarny") ]
                ]
            , label [] [ text (t.localize "Numer Opalitka:") ]
            , input [ attribute "data-testid" "ulik-queen-number", type_ "text", value ulik.queen.number, onInput (\val -> UpdateUlikField actualApiaryId ulik.id "queen.number" val), style "width" "100%", style "padding" "10px", style "font-size" "16px", style "background" inputBg, style "color" inputColor, style "border" inputBorder, style "box-sizing" "border-box" ] []
            ]
    else
        text (t.localize "")


nfcLinkView : UlikDetailTranslations -> UlikWeselny -> String -> String -> String -> Html Msg
nfcLinkView t ulik inputBg inputColor inputBorder =
    div []
        [ Ui.fieldLabel (t.localize "Link do NFC:")
        , div [ class "ui-action-group", style "margin-bottom" "10px" ]
            [ input [ class Ui.inputClass, type_ "text", value ulik.nfcLink, placeholder (t.localize "Brak linku"), readonly True, style "flex" "1", style "min-width" "200px" ] []
            , Ui.actionButton Ui.Nfc [ onClick (CopyText ulik.nfcLink) ] [ text (t.localize "📋 Kopiuj link do NFC") ]
            ]
        ]


getActiveChamber : Maybe String -> UlikWeselny -> Chamber
getActiveChamber maybeId ulik =
    let
        fallback =
            { id = "chamber-0"
            , label = "Komora A"
            , state = ulik.state
            , queen = ulik.queen
            , expectedHatchDate = ulik.expectedHatchDate
            , expectedMatingDate = ulik.expectedMatingDate
            , history = ulik.history
            }
    in
    case maybeId of
        Just id ->
            case List.filter (\c -> c.id == id) ulik.chambers of
                c :: _ ->
                    c

                [] ->
                    case List.head ulik.chambers of
                        Just c ->
                            c

                        Nothing ->
                            fallback

        Nothing ->
            case List.head ulik.chambers of
                Just c ->
                    c

                Nothing ->
                    fallback


ulikDetailView : UlikDetailTranslations -> User -> { apiaryId : String, ulikId : String, ulikName : String } -> Model -> Html Msg
ulikDetailView t user info model =
    let
        maybeUlik = List.head (List.filter (\u -> u.id == info.ulikId) model.data.uliki)
        actualApiaryId = case maybeUlik of
            Just ulik -> if ulik.apiaryId /= "" then ulik.apiaryId else info.apiaryId
            Nothing -> info.apiaryId
        maybeApiary = List.head (List.filter (\a -> a.id == actualApiaryId) model.data.apiaries)
        apiaryName = case maybeApiary of
            Just a -> a.name
            Nothing -> "Trutowisko"
        headingColor = if model.shell.darkMode then "#ffffff" else "#2c3e50"
        inputBg = if model.shell.darkMode then "#2a2a2a" else "white"
        inputColor = if model.shell.darkMode then "#e0e0e0" else "#333"
        inputBorder = if model.shell.darkMode then "1px solid #444" else "1px solid #ccc"
    in
    case maybeUlik of
        Just ulik ->
            Ui.card []
                [ Ui.pageHeader
                    [ Ui.backButton [] (NavigateBack (UlikListView { apiaryId = actualApiaryId, apiaryName = apiaryName })) t.back
                    , h2 [ class "text-2xl font-bold", style "margin" "0", style "color" headingColor ] [ text (t.localize "Karta ula: " ++ apiaryName ++ "/" ++ ulik.name) ]
                    ]
                    [ Ui.actionButton (Ui.MatingState "m") [ attribute "data-testid" "MoveMatingHive", onClick (OpenMoveUlikModal actualApiaryId ulik) ] [ text ("🚚 " ++ t.moveMatingHive) ] ]
                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "20px", style "margin-bottom" "20px" ]
                    [ ulikDetailTabsBar t model
                    , ulikChamberTabsBar t model ulik
                    , case model.ulikDetail.ulikDetailTab of
                        UlikMainTab ->
                            let
                                activeChamber =
                                    getActiveChamber model.ulikDetail.activeUlikChamber ulik
                            in
                            div []
                                [ ulikTimelineView t model { ulik | state = activeChamber.state, expectedHatchDate = activeChamber.expectedHatchDate, expectedMatingDate = activeChamber.expectedMatingDate, queen = activeChamber.queen, queenIntroducedAt = ulik.queenIntroducedAt }
                                , div [ attribute "data-testid" "ulik-operational-summary" ]
                                    [ text (t.localize "Komora: " ++ activeChamber.label)
                                    , br [] []
                                    , text (t.localize "Data podłożenia matki: " ++ Maybe.withDefault (t.localize "brak danych") ulik.queenIntroducedAt)
                                    , br [] []
                                    , text (t.localize "Spodziewany termin wygryzienia: " ++ (if activeChamber.expectedHatchDate == "" then "-" else activeChamber.expectedHatchDate))
                                    , br [] []
                                    , text (t.localize "Spodziewany termin unasiennienia: " ++ (if activeChamber.expectedMatingDate == "" then "-" else activeChamber.expectedMatingDate))
                                    , br [] []
                                    , text (if activeChamber.queen.hasOpalit then (t.localize "Opalitek: " ++ t.localize activeChamber.queen.color ++ " #" ++ activeChamber.queen.number) else (t.localize "Brak opalitka"))
                                    ]
                                , div [ style "display" "flex", style "flex-direction" "column", style "gap" "8px" ]
                                    [ p [ style "font-weight" "bold" ]
                                        [ text (t.localize "Aktualny stan: ")
                                        , statusBadge t.localize (getUlikState { ulik | state = activeChamber.state, queen = activeChamber.queen })
                                        ]
                                    , div [ class "state-transition-buttons", style "display" "flex", style "flex-direction" "column", style "gap" "8px", style "margin-bottom" "15px" ]
                                        (case getUlikState { ulik | state = activeChamber.state, queen = activeChamber.queen } of
                                            Bezmatek ->
                                                [ Ui.actionButton (Ui.MatingState "m") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalPoddajMatecznik) ] [ text (t.localize "➕ Poddano matecznik (M)") ]
                                                , Ui.actionButton (Ui.MatingState "n") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalPoddajMatkeNieunasiennioną) ] [ text (t.localize "➕ Poddano matkę nieunasiennioną (N)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            ZMatecznikiem ->
                                                [ Ui.actionButton (Ui.MatingState "n") [ onClick (TransitionUlikState actualApiaryId ulik.id MatkaWygryziona) ] [ text (t.localize "🦋 Matka się wygryzła (N)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "❌ Matecznik się nie wygryzł (B)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            MatkaWygryziona ->
                                                [ Ui.actionButton (Ui.MatingState "unc") [ onClick (TransitionUlikState actualApiaryId ulik.id MatkaCzerwi) ] [ text (t.localize "👑 Matka się unasienniła (UNC)") ]
                                                , if not activeChamber.queen.hasOpalit then
                                                    Ui.actionButton (Ui.MatingState "m") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalZaopalitkuj) ] [ text (t.localize "🏷️ Zaopalitkuj") ]
                                                  else
                                                    text (t.localize "")
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "⚠️ Matka strutowiała / zniknęła (B)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            MatkaCzerwi ->
                                                [ span [ style "color" "#27ae60", style "font-style" "italic", style "display" "block", style "margin-bottom" "10px" ] [ text (t.localize "Matka unasienniona / czerwi (pełny sukces uliku weselnego)") ]
                                                , if not activeChamber.queen.hasOpalit then
                                                    Ui.actionButton (Ui.MatingState "m") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalZaopalitkuj) ] [ text (t.localize "🏷️ Zaopalitkuj") ]
                                                  else
                                                    text (t.localize "")
                                                , Ui.actionButton (Ui.MatingState "b") [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "zabieram matkę (B)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            PotentiallyUnmated ->
                                                [ Ui.actionButton (Ui.MatingState "n") [ onClick (TransitionUlikState actualApiaryId ulik.id MatkaWygryziona) ] [ text (t.localize "🦋 Potwierdź wygryzienie (N)") ]
                                                , Ui.actionButton (Ui.MatingState "unc") [ onClick (TransitionUlikState actualApiaryId ulik.id MatkaCzerwi) ] [ text (t.localize "👑 Matka się unasienniła (UNC)") ]
                                                , if not activeChamber.queen.hasOpalit then
                                                    Ui.actionButton (Ui.MatingState "m") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalZaopalitkuj) ] [ text (t.localize "🏷️ Zaopalitkuj") ]
                                                  else
                                                    text (t.localize "")
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "⚠️ Matka strutowiała / zniknęła (B)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            PotentiallyMatedLaying ->
                                                [ Ui.actionButton (Ui.MatingState "unc") [ onClick (TransitionUlikState actualApiaryId ulik.id MatkaCzerwi) ] [ text (t.localize "👑 Potwierdź unasiennienie (UNC)") ]
                                                , if not activeChamber.queen.hasOpalit then
                                                    Ui.actionButton (Ui.MatingState "m") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalZaopalitkuj) ] [ text (t.localize "🏷️ Zaopalitkuj") ]
                                                  else
                                                    text (t.localize "")
                                                , Ui.actionButton (Ui.MatingState "b") [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "zabieram matkę (B)") ]
                                                , Ui.actionButton Ui.Destructive [ onClick (TransitionUlikState actualApiaryId ulik.id PustyUlik) ] [ text (t.localize "🧹 Opróżnij ulik (P)") ]
                                                ]
                                            PustyUlik ->
                                                [ Ui.actionButton (Ui.MatingState "b") [ onClick (TransitionUlikState actualApiaryId ulik.id Bezmatek) ] [ text (t.localize "➕ Przejdź do Bezmatek (B)") ]
                                                , Ui.actionButton (Ui.MatingState "n") [ onClick (OpenUlikModal actualApiaryId ulik.id ModalPoddajMatkeNieunasiennioną) ] [ text (t.localize "➕ Poddano matkę nieunasiennioną (N)") ]
                                                ]
                                        )
                                    ]
                                ]
                        UlikSettingsTab ->
                            ulikSettingsView t model ulik actualApiaryId headingColor inputBg inputColor inputBorder
                    ]
                , div [ style "margin-top" "20px", style "border-top" ("1px solid " ++ (if model.shell.darkMode then "#333" else "#eee")), style "padding-top" "15px" ]
                    [ h3 [ style "color" headingColor, style "margin-bottom" "10px" ] [ text (t.localize "Historia zmian uliku") ]
                    , if List.isEmpty ulik.history then
                        div [ style "font-size" "13px", style "color" (if model.shell.darkMode then "#888" else "#777"), style "font-style" "italic" ]
                            [ text (t.localize "Brak wpisów w historii") ]
                      else
                        div [ style "display" "flex", style "flex-direction" "column", style "gap" "10px" ]
                            (List.map (historyEntryView t model) ulik.history)
                    ]
                ]
        _ ->
            div [] [ text (if t.matingHives == "Mating hives" then "Loading mating hive..." else "Ładowanie uliku...") ]


historyEntryView : UlikDetailTranslations -> Model -> UlikHistoryEntry -> Html Msg
historyEntryView t model entry =
    let
        cardBg = if model.shell.darkMode then "#1f3326" else "#ecfccb"
        textColor = if model.shell.darkMode then "#e0e0e0" else "#333"
        mutedColor = if model.shell.darkMode then "#95a5a6" else "#7f8c8d"
        prevLabel = ulikStateShortLabel entry.prevState
        newLabel = ulikStateShortLabel entry.state
        matkaText =
            if entry.breedLine /= "" || entry.hasOpalit then
                "Matka: " ++ (if entry.hasOpalit then "Opalit " ++ t.localize entry.color ++ " #" ++ entry.number else "") ++ (if entry.breedLine /= "" then (if entry.hasOpalit then " (" ++ entry.breedLine ++ ")" else entry.breedLine) else "")
            else
                ""
    in
    div [ style "background" cardBg, style "padding" "10px 12px", style "border-radius" "6px", style "border-left" "4px solid #3498db", style "color" textColor, style "font-size" "13px" ]
        [ div [ style "display" "flex", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "4px" ]
            [ span [ style "font-weight" "bold" ] [ text (t.localize prevLabel ++ " - " ++ entry.description ++ " -> " ++ t.localize newLabel) ]
            , span [ style "font-size" "11px", style "color" mutedColor ] [ text entry.timestamp ]
            ]
        , if matkaText /= "" then
            div [ style "font-size" "12px", style "color" mutedColor ] [ text matkaText ]
          else
            text (t.localize "")
        ]
