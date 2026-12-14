module QueenRearingCsvTest exposing (suite)

import Expect
import QueenRearing.Csv as Csv
import QueenRearing.Schedule as Schedule
import String
import Test exposing (..)


suite : Test
suite =
    describe "Queen rearing CSV"
        [ test "quotes delimiters, quotes and line breaks while preserving Polish text" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal "\"A; B\"" (Csv.escapeField "A; B")
                    , \_ -> Expect.equal "\"A \"\"quoted\"\"\"" (Csv.escapeField "A \"quoted\"")
                    , \_ -> Expect.equal "\"A\r\nB\"" (Csv.escapeField "A\r\nB")
                    , \_ -> Expect.equal "Łódź" (Csv.escapeField "Łódź")
                    , \_ -> Expect.equal "" (Csv.escapeField "")
                    ]
                    ()
        , test "series CSV has a BOM, fixed headers, localized status and local date" <|
            \_ ->
                let
                    batch =
                        { id = "b1", number = "2026/01", status = Schedule.InStarter, breederQueenId = "q1"
                        , breedingFrameId = Nothing, starterColonyId = Nothing, finisherColonyId = Nothing
                        , graftCount = 24, acceptedCount = Just 18, emergedCount = Nothing, incubatorBar = Nothing
                        , graftedAt = "2026-05-10T23:30:00-07:00", timeZone = "America/Los_Angeles", starterDurationDays = 1
                        , isolationDay = 10, emergenceDay = 12, starterTransferAt = Nothing, isolationAt = Nothing
                        , emergenceAt = Nothing, deadlineEpoch = Nothing, trelloCardId = Nothing, trelloCardUrl = Nothing, trelloListId = Nothing, notes = "", combinedFrom = [], combinedInto = Nothing
                        }
                    data = { breederQueens = [], starterColonies = [], finisherColonies = [], breedingFrames = [], rearingBatches = [ batch ] }
                    output = Csv.series True data
                in
                Expect.all
                    [ \_ -> Expect.equal True (String.startsWith "\u{FEFF}Series number;Status;Breed/line" output)
                    , \_ -> Expect.equal True (String.contains "2026/01;In starter;;" output)
                    , \_ -> Expect.equal True (String.contains ";2026-05-10;" output)
                    , \_ -> Expect.equal True (String.endsWith "\r\n" output)
                    ]
                    ()
        , test "resource CSV includes inactive queens and type-specific frame fields" <|
            \_ ->
                let
                    queen = { id = "q1", breed = "car.", line = "Łódź", markingColor = "blue", markingCode = "12", hiveNumber = 7, active = False }
                    frame = { id = "f1", number = "F-1", larvaeCount = 20, nfcTagId = "tag-1", nfcLink = "https://example.test/f1" }
                    data = { breederQueens = [ queen ], starterColonies = [], finisherColonies = [], breedingFrames = [ frame ], rearingBatches = [] }
                    output = Csv.resources False data
                    englishOutput = Csv.resources True data
                in
                Expect.all
                    [ \_ -> Expect.equal True (String.contains "Matka reproduktorka;q1;7;;car.;Łódź;blue;12;Nieaktywna" output)
                    , \_ -> Expect.equal True (String.contains "Ramka hodowlana;f1;;;;;;;" output)
                    , \_ -> Expect.equal True (String.contains "F-1;20;tag-1;https://example.test/f1" output)
                    , \_ -> Expect.equal True (String.startsWith "\u{FEFF}Resource type;Identifier;Hive number" englishOutput)
                    , \_ -> Expect.equal True (String.contains "Breeder queen;q1;7;;car.;Łódź;blue;12;Inactive" englishOutput)
                    ]
                    ()
        , test "availability CSV exports localized headers and rows" <|
            \_ ->
                let
                    rows =
                        [ { date = "2026-06-13"
                          , line = "car. Galicja"
                          , virginCount = 20
                          , matedCount = 0
                          , totalCount = 20
                          , details = []
                          }
                        ]

                    plOutput =
                        Csv.availability False rows

                    enOutput =
                        Csv.availability True rows
                in
                Expect.all
                    [ \_ -> Expect.equal True (String.startsWith "\u{FEFF}Data;Linia;Nieunasiennione (N);Unasiennione (UNC);Suma" plOutput)
                    , \_ -> Expect.equal True (String.contains "2026-06-13;car. Galicja;20;0;20" plOutput)
                    , \_ -> Expect.equal True (String.startsWith "\u{FEFF}Date;Line;Virgin (N);Mated (UNC);Total" enOutput)
                    , \_ -> Expect.equal True (String.endsWith "\r\n" enOutput)
                    ]
                    ()
        ]
