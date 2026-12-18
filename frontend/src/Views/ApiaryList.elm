module Views.ApiaryList exposing (apiariesView)

import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as Decode
import Dict
import Types.Core exposing (..)
import Types.Ulik exposing (..)
import Types.Decoders exposing (..)
import Types.Helpers exposing (..)
import Views.Trutowisko exposing (attentionSummaryText, attentionUlikNames, trutowskoTabs)
import I18n.ApiaryList exposing (ApiaryListTranslations)
import Ui.Components as Ui

apiariesView : ApiaryListTranslations -> Model -> Html Msg
apiariesView t model =
    let
        filteredApiaries =
            List.filter
                (\a ->
                    if not model.enablePasieczyskaTowarowe && a.apiaryType == "towarowe" then
                        False
                    else if not model.enableTrutowiska && a.apiaryType == "trutowisko" then
                        False
                    else if model.apiaryFilter == "towarowe" && model.enablePasieczyskaTowarowe then
                        a.apiaryType == "towarowe"
                    else if model.apiaryFilter == "trutowisko" && model.enableTrutowiska then
                        a.apiaryType == "trutowisko"
                    else
                        True
                )
                model.apiaries
        showZapotrzebowanie =
            model.enableTrutowiska
                && (model.apiaryFilter == "trutowisko"
                        || (model.apiaryFilter == "all" && List.any (\a -> a.apiaryType == "trutowisko") filteredApiaries)
                   )
        trutowskContent =
            div []
                [ if not model.apiariesLoaded then
                    div [ attribute "role" "status", attribute "aria-label" (if t.isEnglish then "Loading apiaries" else "Ładowanie pasieczysk"), style "display" "flex", style "justify-content" "center", style "padding" "24px" ]
                        [ span [ class "loading-spinner", attribute "aria-hidden" "true" ] [] ]

                  else if List.isEmpty filteredApiaries then
                    p [ attribute "data-testid" "apiary-empty-state" ] [ text (if model.apiaryFilter == "trutowisko" then t.noMatingApiaries else if model.apiaryFilter == "towarowe" then t.noCommercialApiaries else t.noApiaries) ]

                  else
                    div [ style "display" "flex", style "flex-direction" "column", style "gap" "15px" ]
                        (List.map (apiaryCardView t model) filteredApiaries)
                ]
    in
    div []
        [ Ui.pageHeader
            [ h2 [ class "text-2xl font-bold", style "margin" "0", style "color" (if model.darkMode then "#ffffff" else "inherit") ] [ text (if model.apiaryFilter == "trutowisko" then t.matingApiariesHeading else if model.apiaryFilter == "towarowe" then t.commercialApiariesHeading else t.apiaries) ] ]
            [ Ui.actionButton Ui.Primary [ onClick OpenNewApiaryModal ] [ text t.addApiary ] ]
        , if showZapotrzebowanie then
            trutowskoTabs t model trutowskContent

          else
            trutowskContent
        ]

apiaryCardView : ApiaryListTranslations -> Model -> Apiary -> Html Msg
apiaryCardView t model apiary =
    let
        cardBg = if model.darkMode then "#17231b" else "#f0fdf4"
        textColor = if model.darkMode then "#e0e0e0" else "#333"
        headingColor = if model.darkMode then "#ffffff" else "#2c3e50"
        isTrutowisko = apiary.apiaryType == "trutowisko"
        typeLabel = if isTrutowisko then t.matingApiaries else t.commercialApiaries
        typeBadgeBg = if isTrutowisko then "#8e44ad" else "#2980b9"
        navTarget = if isTrutowisko then
                        UlikListView { apiaryId = apiary.id, apiaryName = apiary.name }
                    else
                        HiveListView { apiaryId = apiary.id, apiaryName = apiary.name }

        attentionNames =
            if isTrutowisko then
                attentionUlikNames model.currentDate apiary.uliki

            else
                []

        stateCount state =
            if Dict.isEmpty apiary.ulikStateCounts then
                List.length (List.filter (\u -> getUlikState u == state) apiary.uliki)

            else
                Dict.get (ulikStateKey state) apiary.ulikStateCounts |> Maybe.withDefault 0

        bezmatekCount = stateCount Bezmatek
        matecznikCount = stateCount ZMatecznikiem
        pustyUlikCount = stateCount PustyUlik
        nieunasiennionaCount = stateCount MatkaWygryziona
        unasiennionaCount = stateCount MatkaCzerwi
        pnuCount = stateCount PotentiallyUnmated
        puncCount = stateCount PotentiallyMatedLaying
        totalUlikiCount =
            if apiary.ulikCount > 0 || not (Dict.isEmpty apiary.ulikStateCounts) then
                apiary.ulikCount

            else
                List.length apiary.uliki

        totalHivesCount =
            if apiary.hiveCount > 0 || not (Dict.isEmpty apiary.frameTypeCounts) then
                apiary.hiveCount

            else
                List.length apiary.hives

        frameTypeCounts =
            if Dict.isEmpty apiary.frameTypeCounts then
                List.map
                    (\ft ->
                        ( ft, List.length (List.filter (\h -> h.frameType == ft) apiary.hives) )
                    )
                    model.frameTypes
                    |> List.filter (\( _, count ) -> count > 0)

            else
                List.filterMap
                    (\ft ->
                        Dict.get ft apiary.frameTypeCounts
                            |> Maybe.andThen (\count -> if count > 0 then Just ( ft, count ) else Nothing)
                    )
                    model.frameTypes

        otherFrameTypes =
            if Dict.isEmpty apiary.frameTypeCounts then
                apiary.hives
                    |> List.map .frameType
                    |> List.filter (\ft -> not (List.member ft model.frameTypes))
                    |> List.foldl (\ft acc -> if List.member ft acc then acc else acc ++ [ ft ]) []

            else
                Dict.keys apiary.frameTypeCounts
                    |> List.filter (\ft -> not (List.member ft model.frameTypes))

        extraCounts =
            List.map
                (\ft ->
                    ( ft, Dict.get ft apiary.frameTypeCounts |> Maybe.withDefault 0 )
                )
                otherFrameTypes
                |> List.filter (\( _, count ) -> count > 0)

        allHivesTypeCounts = frameTypeCounts ++ extraCounts
        isDragging =
            model.draggedOrderItem == Just { collection = Apiaries, apiaryId = "", id = apiary.id }
    in
    div [ class ("ui-card ui-card-interactive" ++ (if isDragging then " ui-card-dragging" else ""))
        , draggable "true"
        , on "dragstart" (Decode.succeed (StartOrderDrag Apiaries "" apiary.id))
        , preventDefaultOn "dragover" (Decode.succeed ( OrderDragOver Apiaries "" apiary.id, True ))
        , on "dragend" (Decode.succeed EndOrderDrag)
        , attribute "data-testid" "apiary-card"
        , attribute "data-apiary-id" apiary.id
        , attribute "data-order-collection" "apiaries"
        , attribute "data-order-apiary-id" ""
        , attribute "data-order-id" apiary.id
        ]
        [ div [ onClick (NavigateCard navTarget), on "mousedown" (Decode.succeed ResetCardClickSuppression) ]
            [ div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "8px", style "justify-content" "space-between", style "align-items" "center", style "margin-bottom" "8px" ]
                [ div [ style "display" "flex", style "align-items" "center", style "gap" "8px", style "min-width" "0" ]
                    ([ h3 [ style "margin" "0", style "color" headingColor, style "overflow-wrap" "anywhere" ] [ text apiary.name ] ]
                        ++ (if not (List.isEmpty attentionNames) then
                                let
                                    alertText =
                                        attentionSummaryText t.localize attentionNames
                                in
                                [ button
                                    [ type_ "button"
                                    , title alertText
                                    , attribute "aria-label" alertText
                                    , attribute "data-testid" "apiary-attention-alert"
                                    , stopPropagationOn "click" (Decode.succeed ( NoOp, True ))
                                    , style "color" "#e74c3c"
                                    , style "background" "transparent"
                                    , style "border" "none"
                                    , style "font-size" "22px"
                                    , style "font-weight" "bold"
                                    , style "cursor" "help"
                                    , style "padding" "4px 8px"
                                    ]
                                    [ text (t.localize "!") ]
                                ]

                            else
                                []
                           )
                    )
                , div [ style "display" "flex", style "align-items" "center", style "gap" "8px" ]
                    [ span [ style "background" typeBadgeBg, style "color" "white", style "padding" "2px 8px", style "border-radius" "12px", style "font-size" "11px" ] [ text typeLabel ]
                    , div [ class "ui-item-actions", stopPropagationOn "click" (Decode.succeed ( NoOp, True )) ]
                        [ Ui.compactButton Ui.Primary [ onClick (OpenEditApiaryModal apiary), title t.edit, attribute "aria-label" t.edit, attribute "data-testid" "apiary-edit" ] [ text "✏️" ]
                        , Ui.compactButton Ui.Destructive [ onClick (OpenDeleteApiaryModal apiary), title t.delete, attribute "aria-label" t.delete ] [ text "🗑️" ]
                        ]
                    ]
                ]
            , if isTrutowisko then
                div [ style "margin-top" "8px", style "font-size" "12px", style "background" (if model.darkMode then "#1f3326" else "#ecfccb"), style "padding" "8px", style "border-radius" "6px", style "color" textColor ]
                    [ div [ style "font-weight" "bold", style "margin-bottom" "4px" ] [ text (t.matingHivesTotal ++ String.fromInt totalUlikiCount ++ ")") ]
                    , div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px" ]
                        [ span [ title t.stateQueenless ] [ text ("(B) Bezmatek: " ++ String.fromInt bezmatekCount) ]
                        , span [ title t.stateCell ] [ text ("(M) Matecznik: " ++ String.fromInt matecznikCount) ]
                        , span [ title t.stateEmptyMatingHive ] [ text ("(P) Pusty: " ++ String.fromInt pustyUlikCount) ]
                        , span [ title t.stateUnmated ] [ text ("(N) Nieunasienniona: " ++ String.fromInt nieunasiennionaCount) ]
                        , span [ title t.stateMated ] [ text ("(UNC) Unasienniona: " ++ String.fromInt unasiennionaCount) ]
                        , span [ title t.statePotentiallyUnmated ] [ text (t.localize "(PNU) Potencjalnie nieunasienniona" ++ ": " ++ String.fromInt pnuCount) ]
                        , span [ title t.statePotentiallyMatedLaying ] [ text (t.localize "(PUNC) Potencjalnie unasieniona czerwiąca" ++ ": " ++ String.fromInt puncCount) ]
                        ]
                    ]
              else
                div [ style "margin-top" "8px", style "font-size" "12px", style "background" (if model.darkMode then "#1f3326" else "#ecfccb"), style "padding" "8px", style "border-radius" "6px", style "color" textColor ]
                    [ div [ style "font-weight" "bold", style "margin-bottom" "4px" ] [ text (t.commercialHivesTotal ++ String.fromInt totalHivesCount ++ ")") ]
                    , if List.isEmpty allHivesTypeCounts then
                        div [ style "color" (if model.darkMode then "#888" else "#777"), style "font-style" "italic" ] [ text t.noHivesShort ]
                      else
                        div [ style "display" "flex", style "flex-wrap" "wrap", style "gap" "10px" ]
                            (List.map
                                (\(ft, count) ->
                                    span [ title ft ] [ text (ft ++ ": " ++ String.fromInt count) ]
                                )
                                allHivesTypeCounts
                            )
                    ]
            ]
        ]


ulikStateKey : UlikState -> String
ulikStateKey state =
    case state of
        Bezmatek ->
            "bezmatek"

        ZMatecznikiem ->
            "z_matecznikiem"

        MatkaWygryziona ->
            "matka_wygryziona"

        MatkaCzerwi ->
            "matka_czerwi"

        PustyUlik ->
            "pusty_ulik"

        PotentiallyUnmated ->
            "pnu"

        PotentiallyMatedLaying ->
            "punc"
