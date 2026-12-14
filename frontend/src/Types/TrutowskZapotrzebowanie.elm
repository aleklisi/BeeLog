module Types.TrutowskZapotrzebowanie exposing
    ( DemandEntry
    , DemandGroup
    , DemandResult(..)
    , SearchMode(..)
    , ZapotrzebowanieInput
    , calculateDemand
    , defaultInput
    , emptyResult
    , flat
    , grouped
    , searchModeFromString
    , searchModeToString
    , sortUlikiByEmergenceDate
    )


import Dict exposing (Dict)
import Types.Core
import Types.Ulik exposing (UlikWeselny)
import Types.Helpers exposing (dateToDays, parseDate)


type SearchMode
    = SzukajUlikiMateczniki
    | SzukajMatkiCzerwi


searchModeToString : SearchMode -> String
searchModeToString mode =
    case mode of
        SzukajUlikiMateczniki ->
            "szukajUliki"

        SzukajMatkiCzerwi ->
            "szukajMatkiCzerwi"


searchModeFromString : String -> Maybe SearchMode
searchModeFromString value =
    case value of
        "szukajUliki" ->
            Just SzukajUlikiMateczniki

        "szukajMatkiCzerwi" ->
            Just SzukajMatkiCzerwi

        _ ->
            Nothing


type alias ZapotrzebowanieInput =
    { liczbaMatek : Int
    , searchMode : SearchMode
    , grupaPoTrutowiskach : Bool
    , uwzglednijPunc : Bool
    }


defaultInput : ZapotrzebowanieInput
defaultInput =
    { liczbaMatek = 0
    , searchMode = SzukajUlikiMateczniki
    , grupaPoTrutowiskach = False
    , uwzglednijPunc = False
    }


type DemandResult
    = DemandResult
        { flat : List DemandEntry
        , grouped : Maybe (List DemandGroup)
        }


type alias DemandEntry =
    { ulik : UlikWeselny
    , matchReason : String
    }


type alias DemandGroup =
    { trutowisko : String
    , entries : List DemandEntry
    , total : Int
    }


emptyResult : DemandResult
emptyResult =
    DemandResult { flat = [], grouped = Nothing }


flat : DemandResult -> List DemandEntry
flat (DemandResult r) =
    r.flat


grouped : DemandResult -> Maybe (List DemandGroup)
grouped (DemandResult r) =
    r.grouped


qualifyingStates : SearchMode -> Bool -> List String
qualifyingStates mode includePunc =
    case mode of
        SzukajUlikiMateczniki ->
            [ "bezmatek", "z_matecznikiem", "matka_wygryziona", "pusty_ulik" ]

        SzukajMatkiCzerwi ->
            if includePunc then
                [ "matka_czerwi", "punc" ]

            else
                [ "matka_czerwi" ]


matchesState : List String -> UlikWeselny -> Bool
matchesState states ulik =
    List.member ulik.state states


qualifyingUliki : ZapotrzebowanieInput -> List UlikWeselny -> List UlikWeselny
qualifyingUliki input uliki =
    let
        states =
            qualifyingStates input.searchMode input.uwzglednijPunc
    in
    List.filter (matchesState states) uliki


matchReason : SearchMode -> Bool -> UlikWeselny -> String
matchReason mode includePunc ulik =
    case mode of
        SzukajUlikiMateczniki ->
            case ulik.state of
                "bezmatek" ->
                    "Brak matki – gotowy na poddanie matecznika lub matki nieunasiennionej"

                "z_matecznikiem" ->
                    "Matecznik poddany – oczekiwanie na wygryzienie matki"

                "matka_wygryziona" ->
                    "Matka wygryziona – oczekiwanie na unasiennienie"

                "pusty_ulik" ->
                    "Ulik pusty – gotowy na nową rodzinę"

                _ ->
                    "Dostępny do poddania"

        SzukajMatkiCzerwi ->
            if includePunc && ulik.state == "punc" then
                "Potencjalnie unasienniona czerwiąca (PUNC) – do weryfikacji"

            else
                "Matka unasienniona i czerwiąca – gotowa do zabrania"


groupByTrutowisko : SearchMode -> Bool -> List UlikWeselny -> List DemandGroup
groupByTrutowisko mode includePunc uliki =
    let
        insert : UlikWeselny -> Dict String (List DemandEntry) -> Dict String (List DemandEntry)
        insert ulik acc =
            let
                entry =
                    { ulik = ulik, matchReason = matchReason mode includePunc ulik }
            in
            Dict.update ulik.apiaryId
                (\existing -> Just (entry :: Maybe.withDefault [] existing))
                acc

        dict =
            List.foldl insert Dict.empty uliki
    in
    Dict.toList dict
        |> List.map
            ( \( apiaryId, entries ) ->
                { trutowisko = apiaryId
                , entries = List.reverse entries
                , total = List.length entries
                }
            )


calculateDemand : ZapotrzebowanieInput -> List UlikWeselny -> DemandResult
calculateDemand input uliki =
    let
        qualified =
            sortUlikiByEmergenceDate (qualifyingUliki input uliki)

        entries =
            List.map
                (\u ->
                    { ulik = u
                    , matchReason =
                        matchReason input.searchMode input.uwzglednijPunc u
                    }
                )
                qualified

        groupedResult =
            if input.grupaPoTrutowiskach then
                Just (groupByTrutowisko input.searchMode input.uwzglednijPunc qualified)

            else
                Nothing
    in
    DemandResult { flat = entries, grouped = groupedResult }


sortUlikiByEmergenceDate : List UlikWeselny -> List UlikWeselny
sortUlikiByEmergenceDate uliki =
    List.sortBy
        (\u ->
            case parseDate u.expectedHatchDate of
                Just ( y, m, d ) ->
                    ( 0, dateToDays y m d, ( u.order, u.id ) )

                Nothing ->
                    ( 1, 0, ( u.order, u.id ) )
        )
        uliki
