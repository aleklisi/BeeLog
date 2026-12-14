module Todo.UlikRules exposing (isStrictlyAfter, ulikRules)

import Dict exposing (Dict)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Ulik exposing (..)
import Types.Helpers exposing (addDaysToDateString, dateToDays, isDateReached, parseDate)
import Types.Todo exposing (..)
import Views.Trutowisko exposing (ulikAttentionReasons)


ulikRules : Bool -> String -> Dict String Apiary -> UlikWeselny -> List TodoItem
ulikRules english currentDate apiaryDict ulik =
    let
        apiaryId =
            ulik.apiaryId

        _ =
            Dict.get apiaryId apiaryDict

        target =
            TodoUlik { apiaryId = apiaryId, ulikId = ulik.id, ulikName = ulik.name }

        reasons =
            ulikAttentionReasons currentDate ulik

        reasonToItem reason =
            if reason == "Brak matki w ulu" then
                let
                    bezmatekEntries =
                        List.filter (\h -> String.contains "bezmatek" (String.toLower h.state)) ulik.history
                            |> List.sortBy .timestamp
                            |> List.reverse

                    latestBezmatek =
                        List.head bezmatekEntries
                in
                case latestBezmatek of
                    Just h ->
                        let
                            startDate =
                                String.left 10 h.timestamp

                            dueDate =
                                addDaysToDateString 3 startDate
                        in
                        if dueDate /= "" && isStrictlyAfter currentDate dueDate then
                            Just
                                { id = todoItemId "ulik" ulik.id "bezmatek-3days"
                                , severity = Critical
                                , title =
                                    if english then
                                        "Queenless mating hive (>3 days): " ++ ulik.name

                                    else
                                        "Bezmatek w uliku (>3 dni): " ++ ulik.name
                                , description =
                                    if english then
                                        "Mating hive without queen for over 3 days."

                                    else
                                        "Ulik bez matki trwający ponad 3 dni."
                                , target = target
                                , dueDate = Just dueDate
                                , actionLabel =
                                    if english then
                                        "Open Mating Hive"

                                    else
                                        "Otwórz ulik"
                                }

                        else
                            Nothing

                    Nothing ->
                        Nothing

            else if reason == "Sprawdź, czy matka się wygryzła" then
                Just
                    { id = todoItemId "ulik" ulik.id "hatch-exceeded"
                    , severity = Warning
                    , title =
                        if english then
                            "Queen cell hatch overdue: " ++ ulik.name

                        else
                            "Matecznik po terminie wygryzienia: " ++ ulik.name
                    , description =
                        if english then
                            "Expected hatch date has passed. Check if queen has hatched."

                        else
                            "Termin wygryzienia minął. Sprawdź, czy matka się wygryzła."
                    , target = target
                    , dueDate =
                        if ulik.expectedHatchDate /= "" then
                            Just ulik.expectedHatchDate

                        else
                            Nothing
                    , actionLabel =
                        if english then
                            "Open Mating Hive"

                        else
                            "Otwórz ulik"
                    }

            else if reason == "Minął oczekiwany termin unasiennienia matki" then
                Just
                    { id = todoItemId "ulik" ulik.id "mating-exceeded"
                    , severity = Warning
                    , title =
                        if english then
                            "Unmated queen overdue: " ++ ulik.name

                        else
                            "Matka nieunasienniona po terminie: " ++ ulik.name
                    , description =
                        if english then
                            "Expected mating date has passed."

                        else
                            "Oczekiwany termin unasiennienia minął."
                    , target = target
                    , dueDate =
                        if ulik.expectedMatingDate /= "" then
                            Just ulik.expectedMatingDate

                        else
                            Nothing
                    , actionLabel =
                        if english then
                            "Open Mating Hive"

                        else
                            "Otwórz ulik"
                    }

            else if reason == "Minął deadline 30 dni od wygryzienia – matka nadal nieunasienniona" then
                let
                    dueDate =
                        addDaysToDateString 30 ulik.expectedHatchDate
                in
                Just
                    { id = todoItemId "ulik" ulik.id "deadline-30days"
                    , severity = Critical
                    , title =
                        if english then
                            "30-day mating deadline exceeded: " ++ ulik.name

                        else
                            "Przekroczony deadline 30 dni: " ++ ulik.name
                    , description =
                        if english then
                            "30 days after expected hatch date have passed and the queen is still unmated."

                        else
                            "Minęło ponad 30 dni od wygryzienia — matka nadal jest nieunasienniona."
                    , target = target
                    , dueDate =
                        if dueDate /= "" then
                            Just dueDate

                        else
                            Nothing
                    , actionLabel =
                        if english then
                            "Open Mating Hive"

                        else
                            "Otwórz ulik"
                    }

            else
                Nothing

        attentionItems =
            List.filterMap reasonToItem reasons

        readyItem =
            if Types.Helpers.getUlikState ulik == MatkaCzerwi && ulik.expectedMatingDate /= "" && isDateReached ulik.expectedMatingDate currentDate then
                [ { id = todoItemId "ulik" ulik.id "queen-ready"
                  , severity = Info
                  , title =
                        if english then
                            "Mated queen ready for transfer: " ++ ulik.name

                        else
                            "Matka unasienniona gotowa do przeniesienia: " ++ ulik.name
                  , description =
                        if english then
                            "Mated queen is laying and ready to be transferred."

                        else
                            "Matka czerwiąca jest gotowa do przeniesienia."
                  , target = target
                  , dueDate = Just ulik.expectedMatingDate
                  , actionLabel =
                        if english then
                            "Transfer queen"

                        else
                            "Przenieś matkę"
                  }
                ]

            else
                []
    in
    attentionItems ++ readyItem


isStrictlyAfter : String -> String -> Bool
isStrictlyAfter laterDate earlierDate =
    case ( parseDate (String.left 10 laterDate), parseDate (String.left 10 earlierDate) ) of
        ( Just ( ly, lm, ld ), Just ( ey, em, ed ) ) ->
            dateToDays ly lm ld > dateToDays ey em ed

        _ ->
            False



-- Queen Rearing Rules
