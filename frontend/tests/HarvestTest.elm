module HarvestTest exposing (suite)

import Expect
import Harvest.Collection as Harvest
import Test exposing (..)
import Types.Note exposing (Note)
import Update.Harvest as UpdateHarvest


noteWithText : String -> Note
noteWithText text =
    { id = "n-1"
    , text = text
    , authorId = "user-1"
    , authorEmail = "user@example.test"
    , timestamp = ""
    , timestampEpoch = 0
    , timestampDate = ""
    , tags = []
    , stripsRemoved = False
    , stripsRemovedDate = ""
    }


isErr : Result a b -> Bool
isErr result =
    case result of
        Err _ ->
            True

        Ok _ ->
            False


suite : Test
suite =
    describe "harvest collection (commercial-hive-harvest-statistics)"
        [ describe "Harvest.Collection note format"
            [ test "buildNoteText writes marker, action, date, frames and author" <|
                \_ ->
                    Harvest.buildNoteText { date = "2026-07-15", frames = 8, authorEmail = "a@b.pl" }
                        |> Expect.equal "[BeeLog akcja ula]\n[AKCJA] Miodobranie\n[DATA] 2026-07-15\n[RAMEK] 8\n[AUTOR] a@b.pl"
            , test "parseNote round-trips date and frames" <|
                \_ ->
                    Harvest.parseNote (noteWithText (Harvest.buildNoteText { date = "2026-07-15", frames = 8, authorEmail = "a@b.pl" }))
                        |> Expect.equal (Just { date = "2026-07-15", frames = 8 })
            , test "isHarvestNote requires the marker and Miodobranie action" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal True (Harvest.isHarvestNote (noteWithText "[BeeLog akcja ula]\n[AKCJA] Miodobranie\n[DATA] 2026-07-15\n[RAMEK] 8"))
                        , \_ -> Expect.equal False (Harvest.isHarvestNote (noteWithText "zwykła notatka"))
                        , \_ -> Expect.equal False (Harvest.isHarvestNote (noteWithText "[BeeLog akcja ula]\n[AKCJA] Zsyaniec\n[DATA] 2026-07-15"))
                        , \_ -> Expect.equal Nothing (Harvest.parseNote (noteWithText "zwykła notatka"))
                        ]
                        ()
            , test "parseNote returns Nothing for Miodobranie without RAMEK" <|
                \_ ->
                    Expect.equal Nothing
                        (Harvest.parseNote (noteWithText "[BeeLog akcja ula]\n[AKCJA] Miodobranie\n[DATA] 2026-07-15"))
            , test "parseNote ignores non-harvest action notes" <|
                \_ ->
                    Expect.equal Nothing
                        (Harvest.parseNote (noteWithText "[BeeLog akcja ula]\n[AKCJA] Zsyaniec\n[DATA] 2026-07-15\n[RAMEK] 5"))
            ]
        , describe "Harvest.Collection validation"
            [ test "validateDate rejects future dates and accepts today" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Err "Data zbioru nie może być w przyszłości.") (Harvest.validateDate "2026-07-15" "2026-07-16")
                        , \_ -> Expect.equal (Ok "2026-07-15") (Harvest.validateDate "2026-07-15" "2026-07-15")
                        , \_ -> Expect.equal (Ok "2026-07-01") (Harvest.validateDate "2026-07-15" "2026-07-01")
                        , \_ -> Expect.equal True (isErr (Harvest.validateDate "2026-07-15" ""))
                        , \_ -> Expect.equal True (isErr (Harvest.validateDate "2026-07-15" "nie-data"))
                        ]
                        ()
            , test "validateFrames accepts positive integers and zero, rejects negative and non-numeric" <|
                \_ ->
                    Expect.all
                        [ \_ -> Expect.equal (Ok 100) (Harvest.validateFrames "100")
                        , \_ -> Expect.equal (Ok 0) (Harvest.validateFrames "0")
                        , \_ -> Expect.equal True (isErr (Harvest.validateFrames "-5"))
                        , \_ -> Expect.equal True (isErr (Harvest.validateFrames "abc"))
                        , \_ -> Expect.equal True (isErr (Harvest.validateFrames ""))
                        ]
                        ()
            ]
        , describe "harvestSeasonRange"
            [ test "season is calendar year Jan 1 - Dec 31" <|
                \_ ->
                    Expect.equal ( "2026-01-01", "2026-12-31" ) (UpdateHarvest.harvestSeasonRange "2026-07-15")
            ]
        ]
