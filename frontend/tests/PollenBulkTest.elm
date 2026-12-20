module PollenBulkTest exposing (suite)

import Expect
import Pollen.Bulk
import Test exposing (..)
import Types.Hive exposing (Hive)


hive : String -> String -> String -> String -> Hive
hive id apiaryId trap since =
    { id = id
    , apiaryId = apiaryId
    , name = "Ul " ++ id
    , hiveType = "korpusowy"
    , frameType = "Wielkopolska"
    , broodFrameType = "Wielkopolska"
    , broodFrameCount = 10
    , maxBroodFrames = 24
    , hasSuper = False
    , superFrameType = "Wielkopolska 1/2"
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 18
    , nfcLink = ""
    , queen = { hasOpalit = False, color = "biały", number = "", breedLine = "" }
    , pollenTrap = trap
    , pollenTrapSince = since
    , lastPollenCollectionDate = ""
    , order = 0
    , korpusy = []
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


suite : Test
suite =
    describe "Pollen.Bulk (zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej)"
        [ describe "normalizeTrap"
            [ test "przepuszcza pułkowy bez zmian" <|
                \_ ->
                    Expect.equal "powałkowy" (Pollen.Bulk.normalizeTrap "powałkowy")

            , test "przepuszcza dennicowy bez zmian" <|
                \_ ->
                    Expect.equal "dennicowy" (Pollen.Bulk.normalizeTrap "dennicowy")

            , test "normalizuje brak na brak" <|
                \_ ->
                    Expect.equal "brak" (Pollen.Bulk.normalizeTrap "brak")

            , test "normalizuje pustą wartość na brak" <|
                \_ ->
                    Expect.equal "brak" (Pollen.Bulk.normalizeTrap "")

            , test "normalizuje nieznany typ na brak" <|
                \_ ->
                    Expect.equal "brak" (Pollen.Bulk.normalizeTrap "cos-innego")
            ]
        , describe "applyTrap"
            [ test "nowy typ ustawia datę i czyści lastPollenCollectionDate" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "brak" "" ]
                    in
                    Pollen.Bulk.applyTrap "2026-06-10" "dennicowy" hives
                        |> List.head
                        |> Maybe.map (\h -> ( h.pollenTrap, h.pollenTrapSince, h.lastPollenCollectionDate ))
                        |> Expect.equal (Just ( "dennicowy", "2026-06-10", "" ))

            , test "ten sam typ zachowuje oba pola daty" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "dennicowy" "2026-06-01" ]
                    in
                    Pollen.Bulk.applyTrap "2026-06-10" "dennicowy" hives
                        |> List.head
                        |> Maybe.map (\h -> ( h.pollenTrap, h.pollenTrapSince, h.lastPollenCollectionDate ))
                        |> Expect.equal (Just ( "dennicowy", "2026-06-01", "" ))

            , test "zmiana typu resetuje datę i czyści lastPollenCollectionDate" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "dennicowy" "2026-06-01" ]
                    in
                    Pollen.Bulk.applyTrap "2026-06-10" "powałkowy" hives
                        |> List.head
                        |> Maybe.map (\h -> ( h.pollenTrap, h.pollenTrapSince, h.lastPollenCollectionDate ))
                        |> Expect.equal (Just ( "powałkowy", "2026-06-10", "" ))

            , test "brak czyści trzy pola" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "dennicowy" "2026-06-01" ]
                    in
                    Pollen.Bulk.applyTrap "2026-06-10" "brak" hives
                        |> List.head
                        |> Maybe.map (\h -> ( h.pollenTrap, h.pollenTrapSince, h.lastPollenCollectionDate ))
                        |> Expect.equal (Just ( "brak", "", "" ))

            , test "idempotentna: ponowne zastosowanie tego samego typu nie resetuje dat" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "powałkowy" "2026-06-01" ]
                        afterFirst =
                            Pollen.Bulk.applyTrap "2026-06-01" "powałkowy" hives
                        afterSecond =
                            Pollen.Bulk.applyTrap "2026-06-10" "powałkowy" afterFirst
                    in
                    afterSecond
                        |> List.head
                        |> Maybe.map (\h -> h.pollenTrapSince)
                        |> Expect.equal (Just "2026-06-01")

            , test "nie dotyka uli innej pasieki (przekazana lista jest lokalna)" <|
                \_ ->
                    let
                        hives =
                            [ hive "h-1" "a-1" "brak" ""
                            , hive "h-2" "a-2" "dennicowy" "2026-05-01" ]
                    in
                    Pollen.Bulk.applyTrap "2026-06-10" "dennicowy" hives
                        |> List.filter (\h -> h.apiaryId == "a-2")
                        |> List.head
                        |> Maybe.map (\h -> ( h.pollenTrap, h.pollenTrapSince ))
                        |> Expect.equal (Just ( "dennicowy", "2026-05-01" ))
            ]
        , describe "apiaryEnabledAfterApply"
            [ test "powałkowy włącza bramkę" <|
                \_ ->
                    Expect.equal True (Pollen.Bulk.apiaryEnabledAfterApply "powałkowy")

            , test "dennicowy włącza bramkę" <|
                \_ ->
                    Expect.equal True (Pollen.Bulk.apiaryEnabledAfterApply "dennicowy")

            , test "brak wyłącza bramkę" <|
                \_ ->
                    Expect.equal False (Pollen.Bulk.apiaryEnabledAfterApply "brak")

            , test "pusta wartość wyłącza bramkę" <|
                \_ ->
                    Expect.equal False (Pollen.Bulk.apiaryEnabledAfterApply "")
            ]
        ]
