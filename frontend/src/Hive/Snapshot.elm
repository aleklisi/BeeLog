module Hive.Snapshot exposing (hiveSnapshotText, snapshotKorpusText, ulikSnapshotText, encodeUlikFields, encodeUlikHistoryEntry, encodeChamber)

import Json.Encode as Encode
import List exposing (..)
import Types.Core
import Types.Hive exposing (Hive, Korpus)
import Types.Ulik exposing (Chamber, UlikWeselny, UlikHistoryEntry)
import Types.Helpers exposing (ulikStateLabel, getUlikState)


encodeUlikHistoryEntry : UlikHistoryEntry -> Encode.Value
encodeUlikHistoryEntry h =
    Encode.object
        [ ( "timestamp", Encode.string h.timestamp )
        , ( "prevState", Encode.string h.prevState )
        , ( "state", Encode.string h.state )
        , ( "description", Encode.string h.description )
        , ( "breedLine", Encode.string h.breedLine )
        , ( "expectedHatchDate", Encode.string h.expectedHatchDate )
        , ( "expectedMatingDate", Encode.string h.expectedMatingDate )
        , ( "hasOpalit", Encode.bool h.hasOpalit )
        , ( "color", Encode.string h.color )
        , ( "number", Encode.string h.number )
        ]


encodeChamber : Chamber -> Encode.Value
encodeChamber c =
    Encode.object
        [ ( "id", Encode.string c.id )
        , ( "label", Encode.string c.label )
        , ( "state", Encode.string c.state )
        , ( "queen"
          , Encode.object
                [ ( "breedLine", Encode.string c.queen.breedLine )
                , ( "hasOpalit", Encode.bool c.queen.hasOpalit )
                , ( "color", Encode.string c.queen.color )
                , ( "number", Encode.string c.queen.number )
                ]
          )
        , ( "expectedHatchDate", Encode.string c.expectedHatchDate )
        , ( "expectedMatingDate", Encode.string c.expectedMatingDate )
        , ( "history", Encode.list encodeUlikHistoryEntry c.history )
        ]

opalitColorLabel : String -> String
opalitColorLabel color =
    case String.toLower color of
        "blue" ->
            "🔵 Niebieski"

        "white" ->
            "⚪ Biały"

        "yellow" ->
            "🟡 Żółty"

        "red" ->
            "🔴 Czerwony"

        "green" ->
            "🟢 Zielony"

        "black" ->
            "⚫ Czarny"

        "zielony" ->
            "🟢 Zielony"

        "biały" ->
            "⚪ Biały"

        "żółty" ->
            "🟡 Żółty"

        "czerwony" ->
            "🔴 Czerwony"

        "niebieski" ->
            "🔵 Niebieski"

        "czarny" ->
            "⚫ Czarny"

        _ ->
            color


encodeUlikFields : UlikWeselny -> Encode.Value
encodeUlikFields u =
    Encode.object
        [ ( "state", Encode.string u.state )
        , ( "hasQueen", Encode.bool u.hasQueen )
        , ( "queen"
          , Encode.object
                [ ( "breedLine", Encode.string u.queen.breedLine )
                , ( "hasOpalit", Encode.bool u.queen.hasOpalit )
                , ( "color", Encode.string u.queen.color )
                , ( "number", Encode.string u.queen.number )
                ]
          )
        , ( "expectedHatchDate", Encode.string u.expectedHatchDate )
        , ( "expectedMatingDate", Encode.string u.expectedMatingDate )
        , ( "queenIntroducedAt"
          , case u.queenIntroducedAt of
                Just d ->
                    Encode.string d

                Nothing ->
                    Encode.null
          )
        , ( "history", Encode.list encodeUlikHistoryEntry u.history )
        , ( "chambers", Encode.list encodeChamber u.chambers )
        , ( "chambersCount", Encode.int u.chambersCount )
        ]


ulikSnapshotText : UlikWeselny -> String
ulikSnapshotText ulik =
    let
        queenText =
            if ulik.hasQueen then
                "Tak (Rasa/Linia: "
                    ++ ulik.queen.breedLine
                    ++ ", Opalit: "
                    ++ (if ulik.queen.hasOpalit then
                            opalitColorLabel ulik.queen.color ++ " #" ++ ulik.queen.number

                        else
                            "Nie"
                       )
                    ++ ")"

            else
                "Brak"
    in
    String.join "\n"
        [ "📸 Zrzut Stanu Uliku Weselnego:"
        , "Nazwa: " ++ ulik.name
        , "Typ ula: " ++ ulik.hiveType
        , "Stan: " ++ ulikStateLabel (getUlikState ulik)
        , "Link NFC: "
            ++ (if ulik.nfcLink == "" then
                    "Brak"

                else
                    ulik.nfcLink
               )
        , "Matka pszczela: " ++ queenText
        ]


snapshotKorpusText : Korpus -> String
snapshotKorpusText korpus =
    let
        yesNo value =
            if value then
                "tak"

            else
                "nie"
    in
    "Korpus #"
        ++ korpus.id
        ++ ": matka "
        ++ yesNo korpus.hasQueen
        ++ ", krata nad korpusem "
        ++ yesNo korpus.hasExcluderAbove
        ++ ", folia nad korpusem "
        ++ yesNo korpus.hasFoilAbove
        ++ ", otwarty wylotek "
        ++ yesNo korpus.hasOpenEntrance


hiveSnapshotText : Hive -> String
hiveSnapshotText hive =
    let
        opalitText =
            if hive.queen.hasOpalit then
                "Tak (Kolor: " ++ opalitColorLabel hive.queen.color ++ ", Nr: " ++ hive.queen.number ++ ")"

            else
                "Nie"

        pollenText =
            case hive.pollenTrap of
                "powałkowy" ->
                    "Powałkowy"

                "dennicowy" ->
                    "Dennicowy"

                _ ->
                    "Brak"

        hiveSpecificText =
            if hive.hiveType == "lezak" then
                [ "Gniazdo: " ++ hive.broodFrameType ++ ", " ++ String.fromInt hive.broodFrameCount ++ " / " ++ String.fromInt hive.maxBroodFrames ++ " ramek"
                , if hive.hasSuper then
                    "Nadstawka: Tak — " ++ hive.superFrameType ++ ", " ++ String.fromInt hive.superFrameCount ++ " / " ++ String.fromInt hive.maxSuperFrames ++ " ramek"

                  else
                    "Nadstawka: Nie"
                ]

            else if hive.hiveType == "kombinowany" then
                [ "Gniazdo: " ++ hive.broodFrameType ++ ", " ++ String.fromInt hive.broodFrameCount ++ " ramek"
                , "Nadstawki: " ++ String.fromInt hive.superCount ++ " (ramka: " ++ hive.superFrameType ++ ")"
                ]

            else if hive.hiveType == "korpusowy" then
                [ "Typ ramki: " ++ hive.frameType, "Korpusy (od góry):" ]
                    ++ List.map snapshotKorpusText hive.korpusy

            else
                [ "Typ ramki: " ++ hive.frameType ]
    in
    String.join "\n"
        ([ "📸 Zrzut Stanu Ula:"
         , "Nazwa: " ++ hive.name
         , "Typ ula: " ++ hive.hiveType
         ]
            ++ hiveSpecificText
            ++ [ "Poławiacz pyłku: " ++ pollenText
               , "Matka pszczela (opalitek): " ++ opalitText
               ]
        )
