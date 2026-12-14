module Varroa.Treatment exposing (Stage(..), TreatmentMeasurement, TreatmentPair, ValidationError(..), buildMeasurement, efficacyForPair, efficacyPercent, latestBefore, latestPair, measurementsFromNotes, parseNote, stageFromString, stageKey)

import Types.Helpers exposing (isFutureWorkFrameDate, isValidWorkFrameDate)
import Types.Note exposing (Note)
import Varroa.Measurement as Measurement


type Stage
    = BeforeTreatment
    | AfterTreatment


type alias TreatmentMeasurement =
    { stage : Stage
    , method : String
    , date : String
    , result : Float
    }


type alias TreatmentPair =
    { before : TreatmentMeasurement
    , after : TreatmentMeasurement
    }


type ValidationError
    = NegativeMites
    | InvalidMiteCount
    | EmptyDates
    | InvalidDates
    | FutureDates
    | RemovalBeforeInsertion
    | ZeroDayPeriod
    | InvalidPowderDate
    | FuturePowderDate
    | MissingBeeCount


stageKey : Stage -> String
stageKey stage =
    case stage of
        BeforeTreatment ->
            "przed"

        AfterTreatment ->
            "po"


stageFromString : String -> Maybe Stage
stageFromString value =
    case value of
        "przed" ->
            Just BeforeTreatment

        "po" ->
            Just AfterTreatment

        _ ->
            Nothing


stageLabel : Stage -> String
stageLabel stage =
    stageKey stage


parseNote : Note -> Maybe TreatmentMeasurement
parseNote note =
    let
        lines =
            String.lines note.text
                |> List.map String.trim

        field key =
            List.filterMap
                (\line ->
                    let
                        prefix =
                            "[" ++ key ++ "]"
                    in
                    if String.startsWith prefix line then
                        Just (String.trim (String.dropLeft (String.length prefix) line))

                    else
                        Nothing
                )
                lines
                |> List.head
                |> Maybe.withDefault ""

        stage =
            stageFromString (field "LECZENIE")
    in
    case ( stage, Measurement.parseNote note ) of
        ( Just validStage, Just measurement ) ->
            let
                method =
                    if field "METODA" == "na100pszczol" then
                        "na100pszczol"

                    else
                        "osyp"
            in
            Just
                { stage = validStage
                , method = method
                , date = measurement.date
                , result = measurement.result
                }

        _ ->
            Nothing


measurementsFromNotes : List Note -> List TreatmentMeasurement
measurementsFromNotes notes =
    List.filterMap parseNote notes


isBefore : TreatmentMeasurement -> Bool
isBefore measurement =
    measurement.stage == BeforeTreatment


isAfter : TreatmentMeasurement -> Bool
isAfter measurement =
    measurement.stage == AfterTreatment


latestBefore : List TreatmentMeasurement -> Maybe TreatmentMeasurement
latestBefore measurements =
    List.filter isBefore measurements
        |> List.sortBy .date
        |> List.reverse
        |> List.head


latestBeforeFor : TreatmentMeasurement -> List TreatmentMeasurement -> Maybe TreatmentMeasurement
latestBeforeFor after measurements =
    List.filter (\m -> isBefore m && m.method == after.method && m.date <= after.date) measurements
        |> List.sortBy .date
        |> List.reverse
        |> List.head


latestPair : List TreatmentMeasurement -> Maybe TreatmentPair
latestPair measurements =
    let
        afterCandidates =
            List.filter isAfter measurements
                |> List.sortBy .date
                |> List.reverse
    in
    List.filterMap
        (\after ->
            Maybe.map (\before -> { before = before, after = after })
                (latestBeforeFor after measurements)
        )
        afterCandidates
        |> List.head


efficacyPercent : Float -> Float -> Maybe Int
efficacyPercent before after =
    if before > 0 then
        Just (round ((before - after) / before * 100))

    else
        Nothing


efficacyForPair : TreatmentPair -> Maybe Int
efficacyForPair pair =
    if pair.before.method == pair.after.method then
        efficacyPercent pair.before.result pair.after.result

    else
        Nothing


buildMeasurement : Stage -> String -> String -> String -> String -> Int -> String -> Result ValidationError { text : String, result : Float, date : String }
buildMeasurement stage method insertionDate removalDate miteCountStr beeCount currentDate =
    let
        miteCount =
            String.toFloat (String.replace "," "." (String.trim miteCountStr))

        stageLine =
            "\n[LECZENIE] " ++ stageLabel stage
    in
    case miteCount of
        Nothing ->
            Err InvalidMiteCount

        Just mc ->
            if mc < 0 then
                Err NegativeMites

            else if method == "na100pszczol" then
                let
                    date =
                        if String.trim insertionDate == "" then
                            currentDate

                        else
                            insertionDate
                in
                if not (isValidWorkFrameDate date) then
                    Err InvalidPowderDate

                else if isFutureWorkFrameDate currentDate date then
                    Err FuturePowderDate

                else if beeCount <= 0 then
                    Err MissingBeeCount

                else
                    let
                        result =
                            Measurement.calcPowderResult mc beeCount
                    in
                    Ok
                        { text = Measurement.formatNotePowder date beeCount mc result ++ stageLine
                        , result = result
                        , date = date
                        }

            else if String.trim insertionDate == "" || String.trim removalDate == "" then
                Err EmptyDates

            else if not (isValidWorkFrameDate insertionDate) || not (isValidWorkFrameDate removalDate) then
                Err InvalidDates

            else if isFutureWorkFrameDate currentDate insertionDate || isFutureWorkFrameDate currentDate removalDate then
                Err FutureDates

            else if removalDate < insertionDate then
                Err RemovalBeforeInsertion

            else if removalDate == insertionDate then
                Err ZeroDayPeriod

            else
                let
                    days =
                        Measurement.dateDifference insertionDate removalDate

                    result =
                        Measurement.calcOsypResult mc days
                in
                Ok
                    { text = Measurement.formatNoteOsyp insertionDate removalDate mc result ++ stageLine
                    , result = result
                    , date = removalDate
                    }
