module Performance exposing
    ( ApiaryInseminationMetrics
    , ApiaryMetrics
    , BucketMetrics
    , InseminationBucket(..)
    , InseminationMetrics
    , Period(..)
    , SeriesMetrics
    , Tab(..)
    , apiaryInseminationMetrics
    , apiaryMetrics
    , bucketForDays
    , bucketLabel
    , cacheKey
    , dateInPeriod
    , dataFingerprint
    , daysSinceIntroduction
    , exportApiaries
    , exportSeries
    , filterByIntroductionDate
    , inseminationMetrics
    , periodStart
    , periodFromString
    , seriesMetrics
    )

import QueenRearing.Batches as Batches
import QueenRearing.Dates as Dates
import QueenRearing.Schedule as Schedule
import QueenRearing.Csv as Csv
import Types.Core as Core exposing (Apiary)
import Types.Language as Language exposing (Language(..))
import Types.Note exposing (Note)
import Types.Ulik as Ulik exposing (UlikWeselny)
import Types.QueenRearing exposing (QueenRearingData, RepeatingBatch)
import Types.Helpers as Helpers exposing (ulikStateFromString)


type Period
    = Last30
    | Last90
    | CurrentSeason
    | AllTime


type Tab
    = ApiariesTab
    | SeriesTab


cacheKey : String -> Tab -> Period -> Language -> String
cacheKey fingerprint tab period language =
    String.join ":"
        [ fingerprint
        , tabName tab
        , periodCode period
        , languageCode language
        ]


tabName : Tab -> String
tabName tab =
    case tab of
        ApiariesTab -> "apiaries"
        SeriesTab -> "series"


periodCode : Period -> String
periodCode period =
    case period of
        Last30 -> "last30"
        Last90 -> "last90"
        CurrentSeason -> "currentSeason"
        AllTime -> "allTime"


languageCode : Language -> String
languageCode language =
    case language of
        Language.PL -> "pl"
        Language.EN -> "en"


type alias ApiaryMetrics =
    { apiary : Apiary
    , hiveCount : Int
    , ulikCount : Int
    , bezmatekCount : Int
    , matecznikCount : Int
    , unmatedCount : Int
    , matedCount : Int
    , emptyCount : Int
    , potentiallyUnmatedCount : Int
    , potentiallyMatedLayingCount : Int
    , attentionCount : Int
    , matingSuccessRate : Maybe Float
    , notesInPeriod : Maybe Int
    , lastNoteDate : Maybe String
    , averageNotesPerHive : Maybe Float
    , notesPartial : Bool
    }


type InseminationBucket
    = Bucket0To7
    | Bucket7To14
    | Bucket14To21
    | Bucket21To30
    | Bucket30Plus


type alias BucketMetrics =
    { bucket : InseminationBucket
    , totalActive : Int
    , matedCount : Int
    , overdueCount : Int
    , successRate : Maybe Float
    }


type alias InseminationMetrics =
    { totalUliki : Int
    , withIntroDateCount : Int
    , withoutIntroDateCount : Int
    , buckets : List BucketMetrics
    , averageTimeToInseminationDays : Maybe Float
    , overallInseminationRate : Maybe Float
    }


type alias ApiaryInseminationMetrics =
    { apiary : Apiary
    , metrics : InseminationMetrics
    }


type alias SeriesMetrics =
    { batchCount : Int
    , totalGrafted : Int
    , totalAccepted : Maybe Int
    , totalEmerged : Maybe Int
    , acceptanceRate : Maybe Float
    , emergenceRate : Maybe Float
    , plannedCount : Int
    , inStarterCount : Int
    , inFinisherCount : Int
    , inIncubatorCount : Int
    , completedCount : Int
    , averageDurationDays : Maybe Float
    , onTimeCompletionRate : Maybe Float
    , starterUtilization : Maybe Float
    , finisherUtilization : Maybe Float
    , starterSeriesPerUsed : Maybe Float
    , finisherSeriesPerUsed : Maybe Float
    , topLines : List ( String, Int, Int )
    }


periodStart : Period -> String -> String
periodStart period today =
    case period of
        Last30 ->
            Dates.addCalendarDays -30 today

        Last90 ->
            Dates.addCalendarDays -90 today

        CurrentSeason ->
            String.left 4 today ++ "-01-01"

        AllTime ->
            "0000-01-01"


dateInPeriod : Period -> String -> String -> Bool
dateInPeriod period today date =
    let
        day = String.left 10 date
        start = periodStart period today
    in
    day /= "" && (period == AllTime || (day >= start && day <= today))


apiaryMetrics : String -> Period -> List Apiary -> DictLike -> List ApiaryMetrics
apiaryMetrics today period apiaries notesByHive =
    List.map (oneApiary today period notesByHive) (List.filter (\apiary -> apiary.apiaryType == "trutowisko") apiaries)


type alias DictLike =
    List ( String, List Note )


oneApiary : String -> Period -> DictLike -> Apiary -> ApiaryMetrics
oneApiary today period notesByHive apiary =
    let
        isMatingApiary = apiary.apiaryType == "trutowisko"
        hives = apiary.hives
        uliki = apiary.uliki
        counts = List.foldl countUlik { b = 0, m = 0, n = 0, unc = 0, p = 0, pnu = 0, punc = 0 } uliki
        hiveNotes =
            uliki
                |> List.filterMap (\ulik -> List.filter (Tuple.first >> (==) ulik.id) notesByHive |> List.head |> Maybe.map Tuple.second)
        allNotes = List.concat hiveNotes
        knownHiveCount = List.length hiveNotes
        filteredNotes = List.filter (\note -> dateInPeriod period today note.timestampDate) allNotes
        latest = allNotes |> List.filter (\note -> note.timestampDate /= "") |> List.map .timestampDate |> List.sort |> List.reverse |> List.head
    in
    { apiary = apiary
    , hiveCount = List.length hives
    , ulikCount = List.length uliki
    , bezmatekCount = counts.b
    , matecznikCount = counts.m
    , unmatedCount = counts.n
    , matedCount = counts.unc
    , emptyCount = counts.p
    , potentiallyUnmatedCount = counts.pnu
    , potentiallyMatedLayingCount = counts.punc
    , attentionCount = counts.b + counts.m
    , matingSuccessRate = if List.isEmpty uliki then Nothing else Just (toFloat counts.unc * 100 / toFloat (List.length uliki))
    , notesInPeriod = if isMatingApiary && knownHiveCount > 0 then Just (List.length filteredNotes) else Nothing
    , lastNoteDate = if isMatingApiary then latest else Nothing
    , averageNotesPerHive = if isMatingApiary && knownHiveCount > 0 then Just (toFloat (List.length allNotes) / toFloat knownHiveCount) else Nothing
    , notesPartial = isMatingApiary
    }


countUlik : UlikWeselny -> { b : Int, m : Int, n : Int, unc : Int, p : Int, pnu : Int, punc : Int } -> { b : Int, m : Int, n : Int, unc : Int, p : Int, pnu : Int, punc : Int }
countUlik ulik counts =
    case ulikStateFromString ulik.state of
        Ulik.Bezmatek -> { counts | b = counts.b + 1 }
        Ulik.ZMatecznikiem -> { counts | m = counts.m + 1 }
        Ulik.MatkaWygryziona -> { counts | n = counts.n + 1 }
        Ulik.MatkaCzerwi -> { counts | unc = counts.unc + 1 }
        Ulik.PustyUlik -> { counts | p = counts.p + 1 }
        Ulik.PotentiallyUnmated -> { counts | pnu = counts.pnu + 1 }
        Ulik.PotentiallyMatedLaying -> { counts | punc = counts.punc + 1 }


daysSinceIntroduction : String -> UlikWeselny -> Maybe Int
daysSinceIntroduction today ulik =
    case ulik.queenIntroducedAt of
        Just introDate ->
            Maybe.map2 (\introDays todayDays -> todayDays - introDays)
                (validDate introDate)
                (validDate today)
                |> Maybe.andThen (\d -> if d >= 0 then Just d else Nothing)

        Nothing ->
            Nothing


bucketForDays : Int -> InseminationBucket
bucketForDays days =
    if days <= 7 then
        Bucket0To7
    else if days <= 14 then
        Bucket7To14
    else if days <= 21 then
        Bucket14To21
    else if days <= 30 then
        Bucket21To30
    else
        Bucket30Plus


bucketLabel : Bool -> InseminationBucket -> String
bucketLabel english bucket =
    case bucket of
        Bucket0To7 -> if english then "0-7 days" else "0-7 dni"
        Bucket7To14 -> if english then "7-14 days" else "7-14 dni"
        Bucket14To21 -> if english then "14-21 days" else "14-21 dni"
        Bucket21To30 -> if english then "21-30 days" else "21-30 dni"
        Bucket30Plus -> if english then "30+ days" else "30+ dni"


filterByIntroductionDate : Period -> String -> List UlikWeselny -> List UlikWeselny
filterByIntroductionDate period today uliki =
    List.filter
        (\u ->
            case u.queenIntroducedAt of
                Just introDate ->
                    dateInPeriod period today introDate

                Nothing ->
                    False
        )
        uliki


inseminationMetrics : String -> Period -> List UlikWeselny -> InseminationMetrics
inseminationMetrics today period uliki =
    let
        totalUliki = List.length uliki
        withIntro = filterByIntroductionDate period today uliki
        anyIntroCount = List.length (List.filter (\u -> u.queenIntroducedAt /= Nothing) uliki)
        withoutIntroCount = totalUliki - anyIntroCount
        isActiveState st =
            st == Ulik.ZMatecznikiem || st == Ulik.MatkaWygryziona || st == Ulik.MatkaCzerwi
        allActive = List.filter (\u -> isActiveState (ulikStateFromString u.state)) uliki
        allMated = List.filter (\u -> ulikStateFromString u.state == Ulik.MatkaCzerwi) allActive
        overallRate =
            if List.isEmpty allActive then
                Nothing
            else
                Just (toFloat (List.length allMated) * 100 / toFloat (List.length allActive))

        ulikiWithDays =
            List.filterMap
                (\u -> Maybe.map (\d -> ( u, d, bucketForDays d )) (daysSinceIntroduction today u))
                withIntro

        allBuckets = [ Bucket0To7, Bucket7To14, Bucket14To21, Bucket21To30, Bucket30Plus ]
        buildBucket b =
            let
                inBucket = List.filter (\( _, _, bk ) -> bk == b) ulikiWithDays
                activeInBucket = List.filter (\( u, _, _ ) -> isActiveState (ulikStateFromString u.state)) inBucket
                matedInBucket = List.filter (\( u, _, _ ) -> ulikStateFromString u.state == Ulik.MatkaCzerwi) activeInBucket
                overdueInBucket =
                    if b == Bucket30Plus then
                        List.filter
                            (\( u, _, _ ) ->
                                let
                                    st = ulikStateFromString u.state
                                in
                                st == Ulik.ZMatecznikiem || st == Ulik.MatkaWygryziona
                            )
                            activeInBucket
                    else
                        []
                activeCount = List.length activeInBucket
                matedCount = List.length matedInBucket
            in
            { bucket = b
            , totalActive = activeCount
            , matedCount = matedCount
            , overdueCount = List.length overdueInBucket
            , successRate =
                if activeCount == 0 then
                    Nothing
                else
                    Just (toFloat matedCount * 100 / toFloat activeCount)
            }

        uncDurations =
            List.filterMap
                (\u ->
                    if ulikStateFromString u.state == Ulik.MatkaCzerwi then
                        case u.queenIntroducedAt of
                            Just introDate ->
                                let
                                    maybeUncEntry =
                                        u.history
                                            |> List.filter (\h -> h.state == "matka_czerwi")
                                            |> List.head
                                in
                                case maybeUncEntry of
                                    Just entry ->
                                        Maybe.map2 (\introDays uncDays -> toFloat (uncDays - introDays))
                                            (validDate introDate)
                                            (validDate entry.timestamp)
                                            |> Maybe.andThen (\d -> if d >= 0 then Just d else Nothing)

                                    Nothing ->
                                        Nothing

                            Nothing ->
                                Nothing
                    else
                        Nothing
                )
                withIntro
    in
    { totalUliki = totalUliki
    , withIntroDateCount = List.length withIntro
    , withoutIntroDateCount = withoutIntroCount
    , buckets = List.map buildBucket allBuckets
    , averageTimeToInseminationDays = mean uncDurations
    , overallInseminationRate = overallRate
    }


apiaryInseminationMetrics : String -> Period -> List Apiary -> List ApiaryInseminationMetrics
apiaryInseminationMetrics today period apiaries =
    apiaries
        |> List.filter (\apiary -> apiary.apiaryType == "trutowisko")
        |> List.map (\apiary -> { apiary = apiary, metrics = inseminationMetrics today period apiary.uliki })


seriesMetrics : String -> Period -> QueenRearingData -> SeriesMetrics
seriesMetrics today period data =
    let
        batches = List.filter (\batch -> dateInPeriod period today batch.graftedAt) data.rearingBatches
        knownAccepted = List.filterMap (\batch -> Maybe.map (\value -> ( batch.graftCount, value )) batch.acceptedCount) batches
        knownEmerged = List.filterMap (\batch -> Maybe.map (\value -> ( batch.graftCount, value )) batch.emergedCount) batches
        durations = List.filterMap duration batches
        completedWithDates = List.filterMap onTime batches
        usedStarters = batches |> List.filterMap .starterColonyId |> unique
        usedFinishers = batches |> List.filterMap .finisherColonyId |> unique
        lineRows =
            batches
                |> List.filterMap (\batch -> data.breederQueens |> List.filter (\queen -> queen.id == batch.breederQueenId) |> List.head |> Maybe.map (\queen -> ( queen.breed ++ " " ++ queen.line, batch.emergedCount |> Maybe.withDefault 0, 1 )))
                |> aggregateLines
        inStarter = countStatus Schedule.InStarter batches
        inFinisher = countStatus Schedule.InFinisher batches
        inIncubator = countStatus Schedule.InIncubator batches
        completed = countStatus Schedule.Completed batches
    in
    { batchCount = List.length batches
    , totalGrafted = List.sum (List.map .graftCount batches)
    , totalAccepted = if List.isEmpty knownAccepted then Nothing else Just (List.sum (List.map Tuple.second knownAccepted))
    , totalEmerged = if List.isEmpty knownEmerged then Nothing else Just (List.sum (List.map Tuple.second knownEmerged))
    , acceptanceRate = rate knownAccepted
    , emergenceRate = rate knownEmerged
    , plannedCount = countStatus Schedule.Planned batches
    , inStarterCount = inStarter
    , inFinisherCount = inFinisher
    , inIncubatorCount = inIncubator
    , completedCount = completed
    , averageDurationDays = mean durations
    , onTimeCompletionRate = if List.isEmpty completedWithDates then Nothing else Just (toFloat (List.filter identity completedWithDates |> List.length) * 100 / toFloat (List.length completedWithDates))
    , starterUtilization = if List.isEmpty data.starterColonies then Nothing else Just (toFloat (List.length usedStarters) * 100 / toFloat (List.length data.starterColonies))
    , finisherUtilization = if List.isEmpty data.finisherColonies then Nothing else Just (toFloat (List.length usedFinishers) * 100 / toFloat (List.length data.finisherColonies))
    , starterSeriesPerUsed = if List.isEmpty usedStarters then Nothing else Just (toFloat (List.filter (\batch -> batch.starterColonyId /= Nothing) batches |> List.length) / toFloat (List.length usedStarters))
    , finisherSeriesPerUsed = if List.isEmpty usedFinishers then Nothing else Just (toFloat (List.filter (\batch -> batch.finisherColonyId /= Nothing) batches |> List.length) / toFloat (List.length usedFinishers))
    , topLines = List.take 5 (List.sortWith compareLines lineRows)
    }


duration : RepeatingBatch -> Maybe Float
duration batch =
    case batch.emergenceAt of
        Just date ->
            if batch.status == Schedule.Completed then
                Maybe.map2 (\a b -> toFloat (b - a)) (validDate batch.graftedAt) (validDate date)
            else
                Nothing
        Nothing ->
            Nothing


onTime : RepeatingBatch -> Maybe Bool
onTime batch =
    case batch.emergenceAt of
        Just date ->
            if batch.status == Schedule.Completed then
                Maybe.map2 (\grafted emerged -> emerged <= grafted + batch.emergenceDay) (validDate batch.graftedAt) (validDate date)
            else
                Nothing
        Nothing ->
            Nothing


validDate : String -> Maybe Int
validDate date =
    case String.split "-" (String.left 10 date) |> List.filterMap String.toInt of
        [ year, month, day ] -> Just (Helpers.dateToDays year month day)
        _ -> Nothing


rate : List ( Int, Int ) -> Maybe Float
rate values =
    let
        denominator = List.sum (List.map Tuple.first values)
    in
    if denominator == 0 then Nothing else Just (toFloat (List.sum (List.map Tuple.second values)) * 100 / toFloat denominator)


mean : List Float -> Maybe Float
mean values =
    if List.isEmpty values then Nothing else Just (List.sum values / toFloat (List.length values))


countStatus : Schedule.BatchStatus -> List RepeatingBatch -> Int
countStatus status batches = List.filter (\batch -> batch.status == status) batches |> List.length


unique : List String -> List String
unique values = List.foldl (\value acc -> if List.member value acc then acc else value :: acc) [] values


aggregateLines : List ( String, Int, Int ) -> List ( String, Int, Int )
aggregateLines rows =
    rows
        |> List.map (\( line, _, _ ) -> line)
        |> unique
        |> List.map
            (\line ->
                let
                    matches = List.filter (\( rowLine, _, _ ) -> rowLine == line) rows
                in
                ( line, List.map (\( _, emerged, _ ) -> emerged) matches |> List.sum, List.length matches )
            )


compareLines : ( String, Int, Int ) -> ( String, Int, Int ) -> Order
compareLines ( left, leftEmerged, leftCount ) ( right, rightEmerged, rightCount ) =
    case compare rightEmerged leftEmerged of
        EQ ->
            case compare rightCount leftCount of
                EQ -> compare left right
                other -> other
        other -> other


dataFingerprint : List Apiary -> DictLike -> QueenRearingData -> String
dataFingerprint apiaries notesByHive data =
    String.join "|"
        (List.concatMap
            (\apiary ->
                ("a:" ++ apiary.id ++ ":" ++ apiary.name ++ ":" ++ apiary.apiaryType)
                    :: (List.map (\hive -> "h:" ++ hive.id ++ ":" ++ String.join "," (List.map (\korpus -> korpus.id ++ boolCode korpus.hasQueen) hive.korpusy)) apiary.hives)
                    ++ List.map (\ulik -> "u:" ++ ulik.id ++ ":" ++ ulik.state ++ ":" ++ Maybe.withDefault "" ulik.queenIntroducedAt) apiary.uliki
            )
            apiaries
            ++ List.map (\( hiveId, notes ) -> "n:" ++ hiveId ++ ":" ++ String.join "," (List.map (\note -> note.id ++ ":" ++ String.fromInt note.timestampEpoch) notes)) notesByHive
            ++ List.map (\queen -> "q:" ++ queen.id ++ ":" ++ queen.breed ++ ":" ++ queen.line) data.breederQueens
            ++ List.map (\colony -> "s:" ++ colony.id) data.starterColonies
            ++ List.map (\colony -> "f:" ++ colony.id) data.finisherColonies
            ++ List.map (\batch -> "b:" ++ batch.id ++ ":" ++ Batches.batchStatusToFilterString batch.status ++ ":" ++ batch.breederQueenId ++ ":" ++ batch.graftedAt ++ ":" ++ String.fromInt batch.graftCount ++ ":" ++ Maybe.withDefault "?" batch.starterColonyId ++ ":" ++ Maybe.withDefault "?" batch.finisherColonyId ++ ":" ++ Maybe.withDefault "?" (Maybe.map String.fromInt batch.acceptedCount) ++ ":" ++ Maybe.withDefault "?" (Maybe.map String.fromInt batch.emergedCount) ++ ":" ++ Maybe.withDefault "?" batch.emergenceAt) data.rearingBatches
        )


boolCode : Bool -> String
boolCode value = if value then "1" else "0"


exportApiaries : Bool -> String -> Period -> List Apiary -> DictLike -> Maybe String -> String
exportApiaries english today period apiaries notesByHive selectedApiary =
    let
        headers =
            if english then
                [ "Period", "Apiary", "Hives", "Mating hives", "B", "M", "N", "UNC", "P", "Attention", "Mating success %", "Notes in period", "Last note", "Average notes per mating hive", "Data completeness", "PNU", "PUNC", "With intro date", "Avg days to insemination", "0-7d success %", "7-14d success %", "14-21d success %", "21-30d success %", "30+d success %" ]
            else
                [ "Okres", "Pasieczysko", "Ule", "Uliki", "B", "M", "N", "UNC", "P", "Uwaga", "Skuteczność unasiennienia %", "Notatki w okresie", "Ostatnia notatka", "Średnia notatek na ulik", "Kompletność danych", "PNU", "PUNC", "Z datą podłożenia", "Średni czas do unasiennienia (dni)", "Skuteczność 0-7d %", "Skuteczność 7-14d %", "Skuteczność 14-21d %", "Skuteczność 21-30d %", "Skuteczność 30+d %" ]
        value maybe = Maybe.map formatFloat maybe |> Maybe.withDefault "—"
        metrics =
            apiaryMetrics today period apiaries notesByHive
                |> List.filter (\row -> selectedApiary == Nothing || selectedApiary == Just row.apiary.id)
        bucketRate b metricsRec =
            metricsRec.buckets
                |> List.filter (\bm -> bm.bucket == b)
                |> List.head
                |> Maybe.andThen .successRate
                |> value
        rows =
            List.map
                (\m ->
                    let
                        ins = inseminationMetrics today period m.apiary.uliki
                    in
                    [ periodName english period today, m.apiary.name, String.fromInt m.hiveCount, String.fromInt m.ulikCount
                    , String.fromInt m.bezmatekCount, String.fromInt m.matecznikCount, String.fromInt m.unmatedCount, String.fromInt m.matedCount, String.fromInt m.emptyCount
                    , String.fromInt m.attentionCount, value m.matingSuccessRate
                    , if m.notesPartial then Maybe.map String.fromInt m.notesInPeriod |> Maybe.withDefault "—" else ""
                    , Maybe.withDefault "—" m.lastNoteDate, value m.averageNotesPerHive
                    , if m.notesPartial then (if english then "Partial" else "Częściowe") else "—"
                    , String.fromInt m.potentiallyUnmatedCount, String.fromInt m.potentiallyMatedLayingCount
                    , String.fromInt ins.withIntroDateCount
                    , value ins.averageTimeToInseminationDays
                    , bucketRate Bucket0To7 ins
                    , bucketRate Bucket7To14 ins
                    , bucketRate Bucket14To21 ins
                    , bucketRate Bucket21To30 ins
                    , bucketRate Bucket30Plus ins
                    ]
                )
                metrics
        allSelectedUliki = List.concatMap (.apiary >> .uliki) metrics
        overallIns = inseminationMetrics today period allSelectedUliki
        summaryRow =
            [ periodName english period today
            , if english then "Summary (Insemination time)" else "Podsumowanie (Czas unasienniania)"
            , "", String.fromInt overallIns.totalUliki
            , "", "", "", "", ""
            , "", value overallIns.overallInseminationRate
            , "", "", "", "", "", ""
            , String.fromInt overallIns.withIntroDateCount
            , value overallIns.averageTimeToInseminationDays
            , bucketRate Bucket0To7 overallIns
            , bucketRate Bucket7To14 overallIns
            , bucketRate Bucket14To21 overallIns
            , bucketRate Bucket21To30 overallIns
            , bucketRate Bucket30Plus overallIns
            ]
    in
    if List.isEmpty rows then "" else encodeCsv headers (rows ++ [ summaryRow ])


exportSeries : Bool -> String -> Period -> QueenRearingData -> String
exportSeries english today period data =
    let
        m = seriesMetrics today period data
        headers = if english then [ "Period", "Batches", "Grafted", "Accepted", "Emerged", "Acceptance rate %", "Emergence rate %", "Planned", "In starter", "In finisher", "In incubator", "Completed", "Average duration days", "On time %", "Starter utilization %", "Series per used starter", "Finisher utilization %", "Series per used finisher", "Top lines" ] else [ "Okres", "Serie", "Przełożone", "Przyjęte", "Wygryzione", "Skuteczność przyjęcia %", "Skuteczność wygryzienia %", "Zaplanowane", "W starterze", "W finisherze", "W cieplarce", "Zakończone", "Średni czas trwania dni", "Terminowo %", "Wykorzystanie starterów %", "Serie na użyty starter", "Wykorzystanie finiszerów %", "Serie na użyty finisher", "Najlepsze linie" ]
        value maybe = Maybe.map formatFloat maybe |> Maybe.withDefault "—"
        lines = String.join ", " (List.map (\( name, emerged, count ) -> name ++ " (" ++ String.fromInt emerged ++ ", " ++ String.fromInt count ++ ")") m.topLines)
        row =
            [ periodName english period today, String.fromInt m.batchCount, String.fromInt m.totalGrafted, Maybe.map String.fromInt m.totalAccepted |> Maybe.withDefault "—", Maybe.map String.fromInt m.totalEmerged |> Maybe.withDefault "—"
            , value m.acceptanceRate, value m.emergenceRate, String.fromInt m.plannedCount, String.fromInt m.inStarterCount, String.fromInt m.inFinisherCount, String.fromInt m.inIncubatorCount, String.fromInt m.completedCount
            , value m.averageDurationDays, value m.onTimeCompletionRate, value m.starterUtilization, value m.starterSeriesPerUsed, value m.finisherUtilization, value m.finisherSeriesPerUsed, lines
            ]
    in
    if m.batchCount == 0 then "" else encodeCsv headers [ row ]


encodeCsv : List String -> List (List String) -> String
encodeCsv headers rows =
    "\u{FEFF}" ++ String.join "\r\n" (List.map (List.map Csv.escapeField >> String.join ";") (headers :: rows)) ++ "\r\n"


formatFloat : Float -> String
formatFloat value =
    String.fromFloat (toFloat (round (value * 10)) / 10)


periodName : Bool -> Period -> String -> String
periodName english period today =
    case period of
        Last30 -> if english then "Last 30 days" else "Ostatnie 30 dni"
        Last90 -> if english then "Last 90 days" else "Ostatnie 90 dni"
        CurrentSeason -> (if english then "Season " else "Sezon ") ++ String.left 4 today
        AllTime -> if english then "All time" else "Cały czas"


periodFromString : String -> Period
periodFromString value =
    case value of
        "last30" -> Last30
        "currentSeason" -> CurrentSeason
        "allTime" -> AllTime
        _ -> Last90
