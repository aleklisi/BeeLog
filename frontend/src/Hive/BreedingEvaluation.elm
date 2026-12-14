module Hive.BreedingEvaluation exposing
    ( BreedingReview
    , ChoiceOption
    , ExportEntry
    , Question
    , QuestionKind(..)
    , Section
    , allKeys
    , buildCsv
    , decodeExportPayload
    , defaultRange
    , diseaseOptions
    , effectiveDate
    , exportRows
    , fileNameForAll
    , fileNameForHive
    , formatHoneyList
    , formatNote
    , formatNumber
    , honeyTotal
    , isValidDate
    , normalizeDecimal
    , parseNote
    , parseDecimal
    , questions
    , recommendationOptions
    , sections
    , setDiseaseSelection
    , validateForm
    , validateRange
    )

import Dict exposing (Dict)
import Json.Decode as Decode
import List
import QueenRearing.Csv as QueenCsv
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.Note exposing (..)
import Types.Decoders exposing (decodeNotes)


marker : String
marker =
    "[BeeLog ocena hodowlana v1]"


blank : String
blank =
    "—"


type QuestionKind
    = IntKind
    | DecimalKind
    | PercentKind
    | ScaleKind
    | ChoiceKind
    | YesNoKind
    | HoneyKind
    | DiseasesKind


type alias ChoiceOption =
    { value : String
    , labelPl : String
    , labelEn : String
    , placeholder : Bool
    }


type alias Question =
    { key : String
    , sectionIndex : Int
    , labelPl : String
    , labelEn : String
    , kind : QuestionKind
    , options : List ChoiceOption
    , scaleLowPl : String
    , scaleLowEn : String
    , scaleHighPl : String
    , scaleHighEn : String
    }


type alias Section =
    { index : Int
    , labelPl : String
    , labelEn : String
    }


sections : List Section
sections =
    [ { index = 1, labelPl = "Czerwienie i dynamika rozwoju rodziny", labelEn = "Brood and colony development dynamics" }
    , { index = 2, labelPl = "Nastrój rojowy i skłonność do cichej wymiany", labelEn = "Swarming mood and tendency to quiet queen replacement" }
    , { index = 3, labelPl = "Łagodność i zachowanie na plastrach", labelEn = "Gentleness and behaviour on the frames" }
    , { index = 4, labelPl = "Miodność i gospodarka zapasami", labelEn = "Honey production and stores management" }
    , { index = 5, labelPl = "Higieniczność i zdrowotność (odporność)", labelEn = "Hygienic behaviour and health (resistance)" }
    ]


opt : String -> String -> ChoiceOption
opt value en =
    { value = value, labelPl = value, labelEn = en, placeholder = False }


optPl : ChoiceOption
optPl =
    { value = "", labelPl = "—", labelEn = "—", placeholder = True }


yesNoOptions : List ChoiceOption
yesNoOptions =
    [ optPl, opt "Tak" "Yes", opt "Nie" "No" ]


q : String -> Int -> String -> String -> QuestionKind -> Question
q key sectionIndex labelPl labelEn kind =
    { key = key
    , sectionIndex = sectionIndex
    , labelPl = labelPl
    , labelEn = labelEn
    , kind = kind
    , options = []
    , scaleLowPl = ""
    , scaleLowEn = ""
    , scaleHighPl = ""
    , scaleHighEn = ""
    }


withOptions : List ChoiceOption -> Question -> Question
withOptions options question =
    { question | options = options }


withScale : String -> String -> String -> String -> Question -> Question
withScale lowPl lowEn highPl highEn question =
    { question | scaleLowPl = lowPl, scaleLowEn = lowEn, scaleHighPl = highPl, scaleHighEn = highEn }


questions : List Question
questions =
    [ q "Q1" 1 "Ile ramek czerwiu krytego znajduje się w gnieździe?" "How many frames of sealed brood are in the nest?" IntKind
    , q "Q2" 1 "Ile ramek czerwiu otwartego (jajeczek i larw) jest w gnieździe?" "How many frames of open brood (eggs and larvae) are in the nest?" IntKind
    , withScale "rozstrzelony" "scattered" "zwarty" "compact"
        (q "Q3" 1 "Jaka jest zwartość czerwiu (czerw zwarty vs. rozstrzelony)?" "How compact is the brood (compact vs. scattered brood)?" ScaleKind)
    , withOptions [ optPl, opt "Czerw w różnym wieku na jednej ramce" "Brood of different ages on one frame", opt "Plastry zaczerwione od dechy do dechy" "Frames brooded end to end", opt "Mieszany / trudno ocenić" "Mixed / hard to tell" ]
        (q "Q4" 1 "Czy na jednej ramce znajduje się czerw w różnym wieku, czy plastry są zaczerwione „od dechy do dechy”?" "Is there brood of different ages on one frame, or are frames brooded “end to end”?" ChoiceKind)
    , q "Q5" 1 "Ile łącznie ramek obsiadają pszczoły na czarno?" "How many frames do the bees cover in total?" IntKind
    , withScale "znacznie wolniejszy" "much slower" "znacznie szybszy" "much faster"
        (q "Q6" 1 "Jak dynamiczny jest rozwój wiosenny rodziny w porównaniu do średniej w pasiece?" "How dynamic is the spring development compared with the apiary average?" ScaleKind)
    , withOptions yesNoOptions
        (q "Q7" 2 "Czy w rodzinie występuje nastrój rojowy?" "Is the colony in a swarming mood?" YesNoKind)
    , withOptions [ optPl, opt "Brak miseczek" "No queen cups", opt "Puste miseczki" "Empty cups", opt "Miseczki z mleczkiem" "Cups with royal jelly", opt "Miseczki z czerwiem" "Cups with brood" ]
        (q "Q8" 2 "Czy pszczoły budują miseczki matecznikowe? Jeśli tak – czy są puste, czy podlane mleczkiem/zaczerwione?" "Are the bees building queen cups? If so, are they empty, charged with royal jelly, or with brood?" ChoiceKind)
    , q "Q9a" 2 "Ile mateczników rojowych założono – otwarte?" "How many swarm queen cells were started – open?" IntKind
    , q "Q9b" 2 "Ile mateczników rojowych założono – zasklepione?" "How many swarm queen cells were started – sealed?" IntKind
    , withOptions [ optPl, opt "Tak, nastrój ustąpił" "Yes, the mood subsided", opt "Częściowo" "Partly", opt "Nie, nadal nastrój rojowy" "No, still swarming mood", opt "Nie stosowano zabiegów" "No measures were used" ]
        (q "Q10" 2 "Czy rodzina reaguje na zabiegi przeciwrojowe (poszerzanie gniazda, podawanie węzy), czy nadal wchodzi w nastrój rojowy?" "Does the colony respond to swarm-control measures (expanding the nest, adding foundation), or is it still in a swarming mood?" ChoiceKind)
    , withOptions [ optPl, opt "Brak" "None", opt "1–3 mateczniki na środku plastra" "1–3 queen cells in the middle of the frame", opt "Więcej niż 3 mateczniki" "More than 3 queen cells", opt "Trudno ocenić" "Hard to tell" ]
        (q "Q11" 2 "Czy widoczne są oznaki cichej wymiany matki?" "Are there signs of quiet queen replacement?" ChoiceKind)
    , withScale "silna agresja" "strong aggression" "całkowity spokój" "complete calm"
        (q "Q12" 3 "Jak pszczoły reagują na otwarcie ula i wyjmowanie ramek?" "How do the bees react to opening the hive and removing frames?" ScaleKind)
    , withScale "biegają i spływają" "running and flowing off" "spokojnie trzymają się plastra" "staying calmly on the frame"
        (q "Q13" 3 "Czy pszczoły spokojnie trzymają się plastra podczas przeglądu, czy biegają nerwowo i spływają z ramki?" "Do the bees stay calmly on the frame during inspection, or run nervously and flow off it?" ScaleKind)
    , withOptions [ optPl, opt "Tak, łatwo" "Yes, easily", opt "Trudno" "Difficult", opt "Nie znaleziono matki" "Queen not found" ]
        (q "Q14" 3 "Czy łatwo jest odnaleźć matkę na plastrze?" "Is the queen easy to find on the frame?" ChoiceKind)
    , withOptions yesNoOptions
        (q "Q15" 3 "Czy pszczoły atakują przy pracach w pobliżu wylotka (bez otwierania ula)?" "Do the bees attack during work near the entrance (without opening the hive)?" YesNoKind)
    , q "Q16a" 4 "Ile korpusów miodni pszczoły aktualnie zajmują i zalewają nakropem?" "How many honey supers are the bees currently occupying and filling with nectar?" IntKind
    , q "Q16b" 4 "Ile nadstawek pszczoły aktualnie zajmują i zalewają nakropem?" "How many supers are the bees currently occupying and filling with nectar?" IntKind
    , q "Q17" 4 "Jaka jest masa odwirowanego miodu z poszczególnych pożytków (w kg) oraz łączny zbiór z całego sezonu?" "What is the mass of extracted honey from individual flows (in kg) and the total for the whole season?" HoneyKind
    , withOptions [ optPl, opt "W nadstawkach" "In the supers", opt "W gnieździe" "In the nest", opt "Częściowo w gnieździe, częściowo w nadstawkach" "Partly in the nest, partly in the supers", opt "Trudno ocenić" "Hard to tell" ]
        (q "Q18" 4 "Gdzie pszczoły składają miód i pierzgę?" "Where do the bees store honey and pollen?" ChoiceKind)
    , q "Q19a" 4 "Ile ramek rodzina odbudowała w sezonie?" "How many frames has the colony drawn this season?" IntKind
    , withScale "bardzo wolno" "very slowly" "bardzo szybko" "very quickly"
        (q "Q19b" 4 "Jak szybko rodzina odbudowuje węzę?" "How quickly does the colony draw foundation?" ScaleKind)
    , q "Q20" 5 "Czy w rodzinie występują objawy chorób czerwiu lub dorosłych pszczół?" "Are there symptoms of brood diseases or adult bee diseases in the colony?" DiseasesKind
    , q "Q21a" 5 "Jaki jest poziom porażenia roztoczem Varroa destructor? (wynik pomiaru)" "What is the level of Varroa destructor infestation? (measurement result)" DecimalKind
    , withOptions [ optPl, opt "Naturalny osyp na dennicy" "Natural mite drop on the bottom board", opt "Test cukrem pudrem" "Powdered sugar test", opt "Test alkoholem" "Alcohol test", opt "Inne / nie badano" "Other / not tested" ]
        (q "Q21b" 5 "Jaka jest metoda pomiaru poziomu Varroa?" "What method was used to measure the Varroa level?" ChoiceKind)
    , q "Q22" 5 "Jak szybko rodzina usuwa martwy lub uszkodzony czerw (test higieniczności – np. test igłowy)? (Odsetek oczyszczonych komórek po 24 godzinach)." "How quickly does the colony remove dead or damaged brood (hygienic test – e.g. needle test)? (Percentage of cleaned cells after 24 hours)." PercentKind
    , withScale "brak kitowania" "no propolising" "bardzo silne kitowanie" "very strong propolising"
        (q "Q23" 5 "Czy pszczoły silnie kitują (propolisują) ramki i beleczki?" "Do the bees propolise frames and top bars heavily?" ScaleKind)
    ]


diseaseOptions : List ChoiceOption
diseaseOptions =
    [ opt "Brak" "None"
    , opt "Grzybica wapienna" "Chalkbrood"
    , opt "Zgnilec" "Foulbrood"
    , opt "Choroba woreczkowa" "Sacbrood"
    , opt "Nosemoza" "Nosemosis"
    , opt "Inne" "Other"
    ]


recommendationOptions : List ChoiceOption
recommendationOptions =
    [ optPl, opt "Zostawić matkę" "Keep the queen", opt "Obserwować" "Observe", opt "Wymienić matkę" "Replace the queen" ]


allKeys : List String
allKeys =
    [ "DATA", "OCENA", "REKOMENDACJA" ]
        ++ List.map .key questions
        ++ [ "Q17T", "Q20I", "UWAGI" ]


questionByKey : String -> Maybe Question
questionByKey key =
    List.head (List.filter (\question -> question.key == key) questions)


labelFor : Bool -> String -> String
labelFor english key =
    case key of
        "DATA" ->
            if english then "Review date" else "Data przeglądu"

        "OCENA" ->
            if english then "Overall score (1-10)" else "Ocena ogólna (1–10)"

        "REKOMENDACJA" ->
            if english then "Recommendation" else "Rekomendacja"

        "Q17T" ->
            if english then "Total honey mass (kg)" else "Łączna masa miodu (kg)"

        "Q20I" ->
            if english then "Other symptoms" else "Inne objawy"

        "UWAGI" ->
            if english then "Notes" else "Uwagi"

        _ ->
            case questionByKey key of
                Just question ->
                    if english then question.labelEn else question.labelPl

                Nothing ->
                    key


valueOrBlank : Dict String String -> String -> String
valueOrBlank form key =
    case Dict.get key form of
        Just value ->
            if String.trim value == "" then blank else String.trim value

        Nothing ->
            blank


normalizeDecimal : String -> String
normalizeDecimal value =
    String.trim value |> String.replace "," "."


parseDecimal : String -> Maybe Float
parseDecimal value =
    String.toFloat (normalizeDecimal value)


formatNumber : Float -> String
formatNumber value =
    let
        rounded =
            toFloat (round (value * 100)) / 100
    in
    String.fromFloat rounded


nonEmptyFlows : List BreedingHoneyFlow -> List BreedingHoneyFlow
nonEmptyFlows flows =
    List.filter (\flow -> String.trim flow.name /= "" || String.trim flow.kg /= "") flows


honeyTotal : List BreedingHoneyFlow -> Float
honeyTotal flows =
    nonEmptyFlows flows
        |> List.filterMap (\flow -> parseDecimal flow.kg)
        |> List.sum


formatHoneyList : List BreedingHoneyFlow -> String
formatHoneyList flows =
    let
        rows =
            nonEmptyFlows flows
                |> List.map (\flow -> String.trim flow.name ++ ": " ++ normalizeDecimal flow.kg ++ " kg")
    in
    if List.isEmpty rows then blank else String.join "; " rows


formatNote : Bool -> Dict String String -> List BreedingHoneyFlow -> String
formatNote english form flows =
    let
        line key value =
            "[" ++ key ++ "] " ++ labelFor english key ++ ": " ++ value

        scalarValue key =
            let
                raw =
                    valueOrBlank form key
            in
            case questionByKey key of
                Just question ->
                    if question.kind == DecimalKind && raw /= blank then
                        normalizeDecimal raw

                    else
                        raw

                Nothing ->
                    raw

        metadataLines =
            [ line "DATA" (valueOrBlank form "DATA")
            , line "OCENA" (valueOrBlank form "OCENA")
            , line "REKOMENDACJA" (valueOrBlank form "REKOMENDACJA")
            ]

        fieldLineFor question =
            if question.key == "Q17" then
                [ line "Q17" (formatHoneyList flows)
                , line "Q17T"
                    (if List.isEmpty (nonEmptyFlows flows) then blank else formatNumber (honeyTotal flows))
                ]

            else if question.key == "Q20" then
                [ line "Q20" (valueOrBlank form "Q20")
                , line "Q20I" (valueOrBlank form "Q20I")
                ]

            else
                [ line question.key (scalarValue question.key) ]

        fieldLines =
            sections
                |> List.concatMap
                    (\section ->
                        [ ""
                        , String.fromInt section.index
                            ++ ". "
                            ++ (if english then section.labelEn else section.labelPl)
                        ]
                            ++ (questions
                                    |> List.filter (\question -> question.sectionIndex == section.index)
                                    |> List.concatMap fieldLineFor
                               )
                    )

        bodyLines =
            [ marker ] ++ metadataLines ++ fieldLines ++ [ line "UWAGI" (valueOrBlank form "UWAGI") ]
    in
    String.join "\n" bodyLines


isLeapYear : Int -> Bool
isLeapYear year =
    (modBy 4 year == 0 && modBy 100 year /= 0) || modBy 400 year == 0


daysInMonth : Int -> Int -> Int
daysInMonth year month =
    case month of
        1 -> 31
        2 -> if isLeapYear year then 29 else 28
        3 -> 31
        4 -> 30
        5 -> 31
        6 -> 30
        7 -> 31
        8 -> 31
        9 -> 30
        10 -> 31
        11 -> 30
        12 -> 31
        _ -> 0


isValidDate : String -> Bool
isValidDate value =
    let
        parts =
            String.split "-" (String.trim value)
    in
    case parts of
        [ yearText, monthText, dayText ] ->
            case ( String.toInt yearText, String.toInt monthText, String.toInt dayText ) of
                ( Just year, Just month, Just day ) ->
                    String.length yearText == 4
                        && String.length monthText == 2
                        && String.length dayText == 2
                        && month >= 1
                        && month <= 12
                        && day >= 1
                        && day <= daysInMonth year month

                _ ->
                    False

        _ ->
            False


validateForm : String -> Dict String String -> List BreedingHoneyFlow -> Dict String String
validateForm today form flows =
    let
        get key =
            Dict.get key form |> Maybe.withDefault "" |> String.trim

        nonNegativeIntError =
            "Podaj liczbę całkowitą nieujemną."

        scaleError =
            "Podaj wartość od 1 do 10."

        checkInt key =
            case String.toInt (get key) of
                Just number ->
                    if number < 0 then Just nonNegativeIntError else Nothing

                Nothing ->
                    Just nonNegativeIntError

        checkScale key =
            case String.toInt (get key) of
                Just number ->
                    if number < 1 || number > 10 then Just scaleError else Nothing

                Nothing ->
                    Just scaleError

        fieldError question =
            if get question.key == "" then
                Nothing

            else
                case question.kind of
                    IntKind ->
                        checkInt question.key

                    PercentKind ->
                        case String.toInt (get question.key) of
                            Just number ->
                                if number < 0 || number > 100 then Just "Podaj liczbę od 0 do 100." else Nothing

                            Nothing ->
                                Just "Podaj liczbę od 0 do 100."

                    ScaleKind ->
                        checkScale question.key

                    DecimalKind ->
                        case parseDecimal (get question.key) of
                            Just number ->
                                if number < 0 then Just "Podaj liczbę nieujemną." else Nothing

                            Nothing ->
                                Just "Podaj liczbę nieujemną."

                    _ ->
                        Nothing

        fieldErrors =
            questions
                |> List.filterMap
                    (\question ->
                        fieldError question |> Maybe.map (\message -> ( question.key, message ))
                    )

        dateError =
            if get "DATA" == "" then
                Just "Data przeglądu jest wymagana."

            else if not (isValidDate (get "DATA")) then
                Just "Podaj prawidłową datę (RRRR-MM-DD)."

            else if isValidDate today && get "DATA" > today then
                Just "Data przeglądu nie może być w przyszłości."

            else
                Nothing

        scoreError =
            if get "OCENA" == "" then
                Nothing

            else
                checkScale "OCENA"

        pairError =
            if (get "Q21a" == "") /= (get "Q21b" == "") then
                Just "Podaj wynik i metodę pomiaru Varroa."

            else
                Nothing

        pairErrors =
            case pairError of
                Just message ->
                    if get "Q21a" == "" then
                        [ ( "Q21a", message ) ]

                    else
                        [ ( "Q21b", message ) ]

                Nothing ->
                    []

        honeyErrors =
            if List.any (\flow -> String.trim flow.name == "" || String.trim flow.kg == "" || (parseDecimal flow.kg |> Maybe.map (\n -> n < 0) |> Maybe.withDefault True)) (nonEmptyFlows flows) then
                [ ( "Q17", "Podaj nazwę pożytku i masę w kg dla każdego wiersza." ) ]

            else
                []

        diseaseValues =
            get "Q20"
                |> String.split ","
                |> List.map String.trim
                |> List.filter (\value -> value /= "")

        diseaseError =
            if List.member "Brak" diseaseValues && List.length (List.filter (\value -> value /= "Brak") diseaseValues) > 0 then
                [ ( "Q20", "Wybierz „Brak” albo objawy chorób, nie oba." ) ]

            else
                []

        dateEntries =
            dateError |> Maybe.map (\message -> [ ( "DATA", message ) ]) |> Maybe.withDefault []

        scoreEntries =
            scoreError |> Maybe.map (\message -> [ ( "OCENA", message ) ]) |> Maybe.withDefault []
    in
    Dict.fromList (dateEntries ++ scoreEntries ++ fieldErrors ++ pairErrors ++ honeyErrors ++ diseaseError)


setDiseaseSelection : List String -> String -> Bool -> List String
setDiseaseSelection selected option checked =
    if option == "Brak" then
        if checked then
            [ "Brak" ]

        else
            List.filter (\value -> value /= "Brak") selected

    else if checked then
        (List.filter (\value -> value /= "Brak") selected) ++ [ option ]

    else
        List.filter (\value -> value /= option) selected


type alias BreedingReview =
    { values : Dict String String
    , reviewDate : String
    , savedDate : String
    }


effectiveDate : BreedingReview -> String
effectiveDate review =
    if isValidDate review.reviewDate then
        review.reviewDate

    else
        review.savedDate


parseNote : Note -> Maybe BreedingReview
parseNote note =
    let
        trimmed =
            String.trim note.text

        firstLine =
            trimmed
                |> String.split "\n"
                |> List.head
                |> Maybe.withDefault ""
                |> String.trim
    in
    if firstLine /= marker then
        Nothing

    else
        let
            lines =
                String.split "\n" trimmed

            parseLine lineText =
                if String.startsWith "[" lineText then
                    case String.split "]" lineText of
                        ( bracketPart :: restParts ) ->
                            let
                                key =
                                    String.dropLeft 1 bracketPart |> String.trim

                                rest =
                                    String.join "]" restParts
                            in
                            if List.member key allKeys then
                                let
                                    trimmedRest =
                                        String.trim rest

                                    afterLabel =
                                        case String.split ": " trimmedRest of
                                            (_ :: first :: valueParts) ->
                                                String.join ": " (first :: valueParts)

                                            _ ->
                                                trimmedRest
                                in
                                Just ( key, afterLabel )

                            else
                                Nothing

                        _ ->
                            Nothing

                else
                    Nothing

            collected =
                List.foldl
                    (\lineText acc ->
                        if Tuple.first acc == Just "UWAGI" then
                            ( Just "UWAGI"
                            , Dict.insert "UWAGI"
                                ((Dict.get "UWAGI" (Tuple.second acc) |> Maybe.withDefault "") ++ "\n" ++ lineText)
                                (Tuple.second acc)
                            )

                        else
                            case parseLine lineText of
                                Just ( key, value ) ->
                                    ( if key == "UWAGI" then Just "UWAGI" else Tuple.first acc
                                    , Dict.insert key value (Tuple.second acc)
                                    )

                                Nothing ->
                                    acc
                    )
                    ( Nothing, Dict.empty )
                    lines

            values =
                Tuple.second collected

            rawDate =
                Dict.get "DATA" values |> Maybe.withDefault ""

            reviewDate =
                if isValidDate rawDate then rawDate else ""
        in
        Just
            { values = values
            , reviewDate = reviewDate
            , savedDate =
                if isValidDate note.timestampDate then
                    note.timestampDate

                else
                    ""
            }


type alias ExportEntry =
    { apiaryId : String
    , apiaryName : String
    , hiveId : String
    , hiveName : String
    , note : Note
    , review : BreedingReview
    }


exportRows : String -> String -> List BreedingExportGroup -> List ExportEntry
exportRows from to groups =
    let
        entries =
            List.concatMap
                (\group ->
                    List.filterMap
                        (\note ->
                            case parseNote note of
                                Just review ->
                                    let
                                        date =
                                            effectiveDate review
                                    in
                                    if isValidDate date && date >= from && date <= to then
                                        Just
                                            { apiaryId = group.apiaryId
                                            , apiaryName = group.apiaryName
                                            , hiveId = group.hiveId
                                            , hiveName = group.hiveName
                                            , note = note
                                            , review = review
                                            }

                                    else
                                        Nothing

                                Nothing ->
                                    Nothing
                        )
                        group.notes
                )
                groups
    in
    List.sortWith compareEntries entries


compareEntries : ExportEntry -> ExportEntry -> Order
compareEntries left right =
    case compare (effectiveDate left.review) (effectiveDate right.review) of
        LT ->
            LT

        GT ->
            GT

        EQ ->
            case compare left.apiaryName right.apiaryName of
                LT ->
                    LT

                GT ->
                    GT

                EQ ->
                    case compare left.hiveName right.hiveName of
                        LT ->
                            LT

                        GT ->
                            GT

                        EQ ->
                            compare left.note.id right.note.id


csvColumns : List String
csvColumns =
    [ "Q1", "Q2", "Q3", "Q4", "Q5", "Q6", "Q7", "Q8", "Q9a", "Q9b", "Q10", "Q11", "Q12", "Q13", "Q14", "Q15", "Q16a", "Q16b", "Q17", "Q17T", "Q18", "Q19a", "Q19b", "Q20", "Q20I", "Q21a", "Q21b", "Q22", "Q23" ]


buildCsv : Bool -> List ExportEntry -> String
buildCsv english entries =
    let
        baseHeaders =
            if english then
                [ "Review date", "Note date", "Apiary ID", "Apiary name", "Hive ID", "Hive name", "Note ID", "Author" ]

            else
                [ "Data przeglądu", "Data zapisu notatki", "Identyfikator pasieczyska", "Nazwa pasieczyska", "Identyfikator ula", "Nazwa ula", "Identyfikator notatki", "Autor" ]

        tailHeaders =
            if english then
                [ "Overall score", "Recommendation", "Notes" ]

            else
                [ "Ocena ogólna", "Rekomendacja", "Uwagi" ]

        headers =
            baseHeaders ++ csvColumns ++ tailHeaders

        valueOf entry key =
            Dict.get key entry.review.values |> Maybe.withDefault ""

        rows =
            List.map
                (\entry ->
                    [ effectiveDate entry.review
                    , entry.note.timestampDate
                    , entry.apiaryId
                    , entry.apiaryName
                    , entry.hiveId
                    , entry.hiveName
                    , entry.note.id
                    , if entry.note.authorEmail /= "" then entry.note.authorEmail else entry.note.authorId
                    ]
                        ++ List.map (valueOf entry) csvColumns
                        ++ [ valueOf entry "OCENA", valueOf entry "REKOMENDACJA", valueOf entry "UWAGI" ]
                )
                entries

        encodeRow row =
            List.map QueenCsv.escapeField row |> String.join ";"
    in
    "\u{FEFF}" ++ String.join "\r\n" (List.map encodeRow (headers :: rows)) ++ "\r\n"


defaultRange : String -> ( String, String )
defaultRange today =
    (String.left 4 today ++ "-01-01", today)


validateRange : String -> String -> Result String ()
validateRange from to =
    if not (isValidDate from) || not (isValidDate to) then
        Err "Podaj prawidłowe daty zakresu (RRRR-MM-DD)."

    else if to < from then
        Err "Data „Do” nie może być wcześniejsza niż „Od”."

    else
        Ok ()


safeNamePart : String -> String
safeNamePart value =
    String.toList value
        |> List.filter (\ch -> Char.isAlphaNum ch || ch == '-')
        |> String.fromList


fileNameForHive : String -> String -> String -> String
fileNameForHive hiveId from to =
    "beelog-ocena-hodowlana-" ++ safeNamePart hiveId ++ "-" ++ from ++ "-" ++ to ++ ".csv"


fileNameForAll : String -> String -> String
fileNameForAll from to =
    "beelog-ocena-hodowlana-wszystkie-ule-" ++ from ++ "-" ++ to ++ ".csv"


decodeExportPayload : Decode.Decoder BreedingExportPayload
decodeExportPayload =
    Decode.map2 BreedingExportPayload
        (Decode.field "scope" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        (Decode.field "groups" (Decode.list decodeGroup) |> Decode.maybe |> Decode.map (Maybe.withDefault []))


decodeGroup : Decode.Decoder BreedingExportGroup
decodeGroup =
    Decode.map5 BreedingExportGroup
        (Decode.field "apiaryId" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        (Decode.field "apiaryName" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        (Decode.field "hiveId" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        (Decode.field "hiveName" Decode.string |> Decode.maybe |> Decode.map (Maybe.withDefault ""))
        (Decode.field "notes" decodeNotes |> Decode.maybe |> Decode.map (Maybe.withDefault []))
