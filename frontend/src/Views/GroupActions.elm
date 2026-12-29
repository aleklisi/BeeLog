module Views.GroupActions exposing (view)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick, onInput)
import Types.Core exposing (..)
import Types.Language exposing (Language(..))
import Varroa.TreatmentForm as Treatment


view : { a | localize : String -> String } -> { apiaryId : String, apiaryName : String } -> Model -> Html Msg
view t info model =
    let
        s = model.commercialHive
        hives = List.filter (\h -> h.apiaryId == info.apiaryId) model.data.hives
        selected = List.filter (\h -> List.member h.id s.groupSelectedHiveIds) hives
    in
    section [ class "p-4 rounded-lg border border-gray-300 dark:border-gray-700 space-y-4", attribute "data-testid" "group-actions-view" ]
        [ h2 [ class "text-xl font-semibold" ] [ text (t.localize "Akcje grupowe") ]
        , p [] [ text (t.localize "Wybierz ule i zapisz osobną notatkę w każdym ulu."), text (" " ++ String.fromInt (List.length selected) ++ " " ++ t.localize "wybranych uli") ]
        , if not (List.isEmpty hives) && List.isEmpty selected then
            p [ class "text-red-700 dark:text-red-300", attribute "role" "alert", attribute "data-testid" "group-action-empty-selection" ] [ text (t.localize "Wybierz co najmniej jeden ul.") ]

          else
            text ""
        , emptyState t hives
        , div [ class "grid gap-2 sm:grid-cols-2" ] (List.map (hiveCheckbox s) hives)
        , label [ class "block space-y-1" ]
            [ span [] [ text (t.localize "Typ akcji") ]
            , select [ value s.groupActionType, onInput UpdateGroupActionType, class "w-full p-2 border rounded dark:bg-gray-800", attribute "data-testid" "group-action-type" ] (actionOptions model.shell.language)
            ]
        , label [ class "block space-y-1" ]
            [ span [] [ text (t.localize "Data") ]
            , input [ type_ "date", value s.groupDate, onInput UpdateGroupDate, class "w-full p-2 border rounded", attribute "data-testid" "group-action-date" ] []
            ]
        , feedingFields t s
        , treatmentFields t model.shell.language s
        , perHiveFields t s selected
        , groupError s
        , button [ type_ "button", onClick (SubmitGroupAction info.apiaryId), disabled (s.groupBusy || List.isEmpty selected), class "ui-btn ui-btn-primary focus:outline-none focus:ring-2 focus:ring-emerald-600", attribute "data-testid" "group-action-submit" ] [ text (if s.groupBusy then t.localize "Zapisywanie…" else t.localize "Zapisz akcję") ]
        , resultsView t s selected info.apiaryId
        ]


emptyState t hives =
    if List.isEmpty hives then
        p [ attribute "data-testid" "group-actions-empty" ] [ text (t.localize "Brak uli w tej pasiece.") ]

    else
        text ""


hiveCheckbox s hive =
    label [ class "flex items-center gap-2 p-2 rounded focus-within:ring-2 focus-within:ring-emerald-600" ]
        [ input [ type_ "checkbox", checked (List.member hive.id s.groupSelectedHiveIds), onClick (ToggleGroupHive hive.id), attribute "aria-label" hive.name ] []
        , span [] [ text hive.name ]
        ]


actionOptions language =
    let
        english = language == EN
        choices = [ ( "feeding", "Karmienie", "Feeding" ), ( "package", "Zsypaniec", "Package bees" ), ( "pollen", "Pobranie pyłku", "Pollen collection" ), ( "treatment", "Leczenie", "Treatment" ), ( "split", "Odkład bez matki", "Split without queen" ), ( "cut", "Ścinanie mateczników", "Queen cell cutting" ), ( "harvest", "Miodobranie", "Honey harvest" ) ]
    in
    List.map (\( key, polish, englishLabel ) -> option [ value key ] [ text (if english then englishLabel else polish) ]) choices


feedingFields t s =
    if s.groupActionType == "feeding" then
        div [ class "grid gap-2 sm:grid-cols-3" ]
            [ input [ value s.groupCommonType, onInput UpdateGroupCommonType, placeholder (t.localize "Typ pokarmu"), class "p-2 border rounded", attribute "aria-label" (t.localize "Typ pokarmu") ] []
            , input [ type_ "number", value s.groupAmount, onInput UpdateGroupAmount, placeholder (t.localize "Ilość"), class "p-2 border rounded", attribute "aria-label" (t.localize "Ilość") ] []
            , select [ value s.groupUnit, onInput UpdateGroupUnit, class "p-2 border rounded" ] [ option [ value "l" ] [ text "l" ], option [ value "kg" ] [ text "kg" ] ]
            ]

    else
        text ""


treatmentFields t language s =
    if s.groupActionType == "treatment" then
        div [ class "grid gap-2 sm:grid-cols-3" ]
            [ select [ value s.groupCommonType, onInput UpdateGroupCommonType, class "p-2 border rounded", attribute "aria-label" (t.localize "Rodzaj zabiegu") ]
                (List.map
                    (\kind -> option [ value (Treatment.treatmentTypeKey kind) ] [ text (Treatment.treatmentTypeLabel (language == EN) kind) ])
                    Treatment.allTreatmentTypes
                )
            , input [ type_ "date", value s.groupDateTo, onInput UpdateGroupDateTo, class "p-2 border rounded", attribute "aria-label" (t.localize "Data do") ] []
            , input [ type_ "number", value s.groupAmount, onInput UpdateGroupAmount, placeholder (t.localize "Ilość środka"), class "p-2 border rounded", attribute "aria-label" (t.localize "Ilość środka") ] []
            ]

    else
        text ""


perHiveFields t s hives =
    if List.member s.groupActionType [ "pollen", "split", "harvest" ] then
        let
            labelText = if s.groupActionType == "pollen" then "Ilość (g)" else "Liczba ramek"
        in
        div [ class "space-y-2" ]
            (List.map
                (\hive ->
                    label [ class "grid grid-cols-2 gap-2 items-center" ]
                        [ span [] [ text (hive.name ++ " — " ++ t.localize labelText) ]
                        , input [ type_ "number", value (Dict.get hive.id s.groupPerHiveValues |> Maybe.withDefault ""), onInput (UpdateGroupPerHiveValue hive.id), class "p-2 border rounded", attribute "min" "1", attribute "data-testid" ("group-value-" ++ hive.id) ] []
                        ]
                )
                hives
            )

    else
        text ""


groupError s =
    case s.groupError of
        Just error ->
            p [ class "text-red-700 dark:text-red-300", attribute "role" "alert", attribute "data-testid" "group-action-error" ] [ text error ]

        Nothing ->
            text ""


resultsView t s hives apiaryId =
    if Dict.isEmpty s.groupResults then
        text ""

    else
        let
            failed = List.filter (\hive -> (Dict.get hive.id s.groupResults |> Maybe.map Result.toMaybe |> Maybe.withDefault Nothing) == Nothing) hives
            resultRow hive =
                let
                    outcome = Dict.get hive.id s.groupResults
                    label =
                        case outcome of
                            Just (Ok _) ->
                                t.localize "zapisano"

                            Just (Err err) ->
                                t.localize "błąd" ++ " — " ++ err

                            Nothing ->
                                t.localize "oczekuje"

                    color =
                        case outcome of
                            Just (Ok _) ->
                                "text-green-700 dark:text-green-300"

                            _ ->
                                "text-red-700 dark:text-red-300"
                in
                p [ class color, attribute "data-testid" ("group-result-" ++ hive.id) ] [ text (hive.name ++ ": " ++ label) ]
        in
        div [ attribute "data-testid" "group-action-results", class "space-y-2" ]
            ([ h3 [] [ text (t.localize "Wyniki zapisów") ] ] ++ List.map resultRow hives ++ (if List.isEmpty failed then [] else [ button [ type_ "button", onClick (RetryGroupAction apiaryId), disabled s.groupBusy, class "ui-btn ui-btn-secondary focus:outline-none focus:ring-2 focus:ring-emerald-600", attribute "data-testid" "group-action-retry" ] [ text (t.localize "Ponów błędne zapisy") ] ]))
