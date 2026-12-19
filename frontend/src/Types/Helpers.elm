module Types.Helpers exposing (..)

import Types.Ulik exposing (UlikHistoryEntry, UlikState(..), UlikWeselny)


toggleHiveSection : String -> List String -> List String
toggleHiveSection section expandedSections =
    if List.member section expandedSections then
        List.filter ((/=) section) expandedSections
    else
        section :: expandedSections

ulikStateToString : UlikState -> String
ulikStateToString state =
    case state of
        Bezmatek -> "bezmatek"
        ZMatecznikiem -> "z_matecznikiem"
        MatkaWygryziona -> "matka_wygryziona"
        MatkaCzerwi -> "matka_czerwi"
        PustyUlik -> "pusty_ulik"
        PotentiallyUnmated -> "pnu"
        PotentiallyMatedLaying -> "punc"

ulikStateLabel : UlikState -> String
ulikStateLabel state =
    case state of
        Bezmatek -> "(B) Bezmatek"
        ZMatecznikiem -> "(M) Matecznik"
        MatkaWygryziona -> "(N) Matka nieunasienniona"
        MatkaCzerwi -> "(UNC) Matka unasienniona"
        PustyUlik -> "(P) Pusty ulik"
        PotentiallyUnmated -> "(PNU) Potencjalnie nieunasienniona"
        PotentiallyMatedLaying -> "(PUNC) Potencjalnie unasieniona czerwiąca"

ulikStateFromString : String -> UlikState
ulikStateFromString s =
    case String.toLower s of
        "pusty_ulik" -> PustyUlik
        "p" -> PustyUlik
        "pusty" -> PustyUlik
        "pusty ulik" -> PustyUlik
        "pustyulik" -> PustyUlik
        "z_matecznikiem" -> ZMatecznikiem
        "zmatecznikiem" -> ZMatecznikiem
        "2" -> ZMatecznikiem
        "m" -> ZMatecznikiem
        "matecznik" -> ZMatecznikiem
        "matka_wygryziona" -> MatkaWygryziona
        "matkawygryziona" -> MatkaWygryziona
        "3" -> MatkaWygryziona
        "n" -> MatkaWygryziona
        "matka nieunasienniona" -> MatkaWygryziona
        "matka_czerwi" -> MatkaCzerwi
        "matkaczerwi" -> MatkaCzerwi
        "4" -> MatkaCzerwi
        "unc" -> MatkaCzerwi
        "matka unasienniona" -> MatkaCzerwi
        "b" -> Bezmatek
        "bezmatek" -> Bezmatek
        "pnu" -> PotentiallyUnmated
        "5" -> PotentiallyUnmated
        "punc" -> PotentiallyMatedLaying
        "6" -> PotentiallyMatedLaying
        _ -> Bezmatek

ulikStateShortLabel : String -> String
ulikStateShortLabel s =
    case String.toLower s of
        "pusty_ulik" -> "(P)"
        "p" -> "(P)"
        "pusty" -> "(P)"
        "pusty ulik" -> "(P)"
        "bezmatek" -> "(B)"
        "b" -> "(B)"
        "z_matecznikiem" -> "(M)"
        "m" -> "(M)"
        "matecznik" -> "(M)"
        "matka_wygryziona" -> "(N)"
        "n" -> "(N)"
        "matka nieunasienniona" -> "(N)"
        "matka_czerwi" -> "(UNC)"
        "unc" -> "(UNC)"
        "matka unasienniona" -> "(UNC)"
        "pnu" -> "(PNU)"
        "punc" -> "(PUNC)"
        _ -> "(B)"

workFrameTag : String
workFrameTag =
    "Ramka pracy"


nextWorkFrameSection : Int -> Int
nextWorkFrameSection lastSection =
    if lastSection < 1 || lastSection > 3 then
        1

    else
        modBy 3 lastSection + 1


workFrameNoteText : Int -> String -> String
workFrameNoteText section cutDate =
    "[BeeLog ramka pracy v1] Wycięto sekcję "
        ++ String.fromInt section
        ++ " ramki pracy. [SEKCJA] "
        ++ String.fromInt section
        ++ " [DATA] "
        ++ cutDate


isValidWorkFrameDate : String -> Bool
isValidWorkFrameDate value =
    case parseDate (String.left 10 value) of
        Just ( y, m, d ) ->
            y > 0
                && m >= 1
                && m <= 12
                && d >= 1
                && d <= List.sum (List.take 1 (List.drop (m - 1) (daysInMonthList y)))

        Nothing ->
            False


isFutureWorkFrameDate : String -> String -> Bool
isFutureWorkFrameDate currentDate value =
    case ( parseDate (String.left 10 currentDate), parseDate (String.left 10 value) ) of
        ( Just ( cy, cm, cd ), Just ( vy, vm, vd ) ) ->
            dateToDays vy vm vd > dateToDays cy cm cd

        _ ->
            False


parseDate : String -> Maybe (Int, Int, Int)
parseDate str =
    case String.split "-" str of
        [ y, m, d ] ->
            Maybe.map3 (\year month day -> ( year, month, day ))
                (String.toInt y)
                (String.toInt m)
                (String.toInt d)
        _ ->
            Nothing

daysInMonthList : Int -> List Int
daysInMonthList y =
    let
        leap = (modBy 4 y == 0 && modBy 100 y /= 0) || (modBy 400 y == 0)
    in
    [ 31, (if leap then 29 else 28), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 ]

dateToDays : Int -> Int -> Int -> Int
dateToDays y m d =
    let
        prevYears = y - 1
        leapYears = prevYears // 4 - prevYears // 100 + prevYears // 400
        daysInYears = prevYears * 365 + leapYears
        daysInPrevMonths = List.sum (List.take (m - 1) (daysInMonthList y))
    in
    daysInYears + daysInPrevMonths + d

cumulativeSum : List Int -> List Int
cumulativeSum lst =
    Tuple.second
        (List.foldl
            (\x (acc, res) ->
                let
                    newAcc = acc + x
                in
                (newAcc, res ++ [ newAcc ])
            )
            (0, [])
            lst
        )

daysToDate : Int -> (Int, Int, Int)
daysToDate totalDays =
    let
        approxY = max 1 (totalDays // 365)
        findY yr =
            if dateToDays (yr + 1) 1 1 > totalDays then yr else findY (yr + 1)
        y = findY (approxY - 1)
        dayOfYear = totalDays - dateToDays y 1 1 + 1
        mList = daysInMonthList y
        cumDays = cumulativeSum mList
        findM mo lst prevCum =
            case lst of
                c :: rest ->
                    if dayOfYear <= c then
                        (mo, dayOfYear - prevCum)
                    else
                        findM (mo + 1) rest c
                [] -> (12, 31)
        (m, d) = findM 1 cumDays 0
    in
    (y, m, d)

addDaysToDateString : Int -> String -> String
addDaysToDateString days dateStr =
    case parseDate dateStr of
        Just (y, m, d) ->
            let
                total = dateToDays y m d + days
                (ny, nm, nd) = daysToDate total
                pad n = (if n < 10 then "0" else "") ++ String.fromInt n
            in
            String.fromInt ny ++ "-" ++ pad nm ++ "-" ++ pad nd
        Nothing ->
            ""


defaultVarroaDateRange : String -> ( String, String )
defaultVarroaDateRange currentDate =
    case parseDate currentDate of
        Just (y, _, _) ->
            let
                pad n = (if n < 10 then "0" else "") ++ String.fromInt n
            in
            ( String.fromInt y ++ "-" ++ pad 3 ++ "-01", String.fromInt y ++ "-" ++ pad 11 ++ "-30" )

        Nothing ->
            ( "", "" )


getUlikState : UlikWeselny -> UlikState
getUlikState u =
    ulikStateFromString u.state


isDateReached : String -> String -> Bool
isDateReached expectedDate currentDate =
    case ( parseDate (String.left 10 expectedDate), parseDate (String.left 10 currentDate) ) of
        ( Just ( ey, em, ed ), Just ( cy, cm, cd ) ) ->
            dateToDays ey em ed <= dateToDays cy cm cd

        _ ->
            False


transitionDescription : UlikState -> String
transitionDescription state =
    case state of
        Bezmatek ->
            "Zabrano matkę / zresetowano stan"

        ZMatecznikiem ->
            "Poddano matecznik"

        MatkaWygryziona ->
            "Matka się wygryzła"

        MatkaCzerwi ->
            "Matka się unasienniła (UNC)"

        PustyUlik ->
            "Opróżniono ulik (P)"

        PotentiallyUnmated ->
            "Potencjalnie nieunasienniona"

        PotentiallyMatedLaying ->
            "Potencjalnie unasienniona czerwiąca"


{-| Apply a state transition to a mating hive, returning the updated hive and the appended history entry.
PotentiallyUnmated and PotentiallyMatedLaying retain the current queen and expected dates.
-}
applyUlikTransition : String -> Int -> UlikState -> UlikWeselny -> ( UlikWeselny, UlikHistoryEntry )
applyUlikTransition timestamp maxHistoryLimit newState u =
    let
        newStateStr =
            ulikStateToString newState

        isReset =
            newState == Bezmatek || newState == PustyUlik

        transition =
            if isReset then
                { hasQueen = False, queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, expectedHatchDate = "", expectedMatingDate = "", queenIntroducedAt = Nothing }

            else
                { hasQueen = u.hasQueen, queen = u.queen, expectedHatchDate = u.expectedHatchDate, expectedMatingDate = u.expectedMatingDate, queenIntroducedAt = u.queenIntroducedAt }

        historyEntry =
            { timestamp = timestamp
            , prevState = u.state
            , state = newStateStr
            , description = transitionDescription newState
            , breedLine = transition.queen.breedLine
            , expectedHatchDate = transition.expectedHatchDate
            , expectedMatingDate = transition.expectedMatingDate
            , hasOpalit = transition.queen.hasOpalit
            , color = transition.queen.color
            , number = transition.queen.number
            }

        updatedUlik =
            { u
                | state = newStateStr
                , hasQueen = transition.hasQueen
                , queen = transition.queen
                , expectedHatchDate = transition.expectedHatchDate
                , expectedMatingDate = transition.expectedMatingDate
                , queenIntroducedAt = transition.queenIntroducedAt
                , history = List.take maxHistoryLimit (historyEntry :: u.history)
            }
    in
    ( updatedUlik, historyEntry )


{-| Evaluate automatic date-driven transitions (M -> PNU on expectedHatchDate, N/M/PNU -> PUNC on expectedMatingDate)
until no further transition applies. Returns the updated hive and whether any transition occurred.
-}
evaluateUlikDateTransitions : String -> Int -> UlikWeselny -> ( UlikWeselny, Bool )
evaluateUlikDateTransitions currentDate maxHistoryLimit ulik =
    if parseDate (String.left 10 currentDate) == Nothing then
        ( ulik, False )

    else
        let
            step u changed =
                let
                    st =
                        getUlikState u
                in
                if st == ZMatecznikiem && isDateReached u.expectedHatchDate currentDate then
                    let
                        ( nextUlik, _ ) =
                            applyUlikTransition currentDate maxHistoryLimit PotentiallyUnmated u
                    in
                    step nextUlik True

                else if (st == MatkaWygryziona || st == ZMatecznikiem || st == PotentiallyUnmated) && isDateReached u.expectedMatingDate currentDate then
                    let
                        ( nextUlik, _ ) =
                            applyUlikTransition currentDate maxHistoryLimit PotentiallyMatedLaying u
                    in
                    step nextUlik True

                else
                    ( u, changed )
        in
        step ulik False
