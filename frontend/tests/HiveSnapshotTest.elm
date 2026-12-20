module HiveSnapshotTest exposing (suite)

import Expect
import Hive.Snapshot exposing (hiveSnapshotText, ulikSnapshotText)
import String
import Test exposing (..)
import Types.Hive exposing (Hive, Queen, Korpus)
import Types.Ulik exposing (UlikWeselny, UlikQueen)


testHive : Hive
testHive =
    { id = "hive-1"
    , apiaryId = "ap-1"
    , name = "🔵 Ul zielony"
    , hiveType = "korpusowy"
    , frameType = "Dańska"
    , broodFrameType = "Dańska"
    , broodFrameCount = 10
    , maxBroodFrames = 10
    , hasSuper = False
    , superFrameType = ""
    , superCount = 0
    , superFrameCount = 0
    , maxSuperFrames = 0
    , nfcLink = ""
    , queen = { hasOpalit = True, color = "zielony", number = "5", breedLine = "Carnianska" }
    , pollenTrap = "Brak"
    , pollenTrapSince = ""
    , lastPollenCollectionDate = ""
    , order = 1
    , korpusy = []
    , usesWorkFrame = False
    , workFrameEnabledAt = ""
    , lastWorkFrameSection = 0
    , lastWorkFrameCutDate = ""
    , breedingEvaluationEnabled = False
    , varroaMonitoringEnabled = False
    , isActive = True
    }


testUlik : UlikWeselny
testUlik =
    { id = "ulik-1"
    , apiaryId = "ap-1"
    , name = "🟢 Ulik testowy"
    , hiveType = "weselny"
    , hasQueen = True
    , queen = { breedLine = "Carnianska", hasOpalit = True, color = "czerwony", number = "7" }
    , state = "MatkaCzerwi"
    , expectedHatchDate = ""
    , expectedMatingDate = ""
    , queenIntroducedAt = Nothing
    , nfcLink = ""
    , order = 1
    , history = []
    , chambers = [ { id = "chamber-0", label = "Komora A", state = "bezmatek", queen = { breedLine = "", hasOpalit = False, color = "", number = "" }, expectedHatchDate = "", expectedMatingDate = "", history = [] } ]
    , chambersCount = 1
    }


suite : Test
suite =
    describe "Hive Snapshot"
        [ test "hiveSnapshotText contains emoji in hive name" <|
            \() ->
                hiveSnapshotText testHive
                |> String.contains "🔵 Ul zielony"
                |> Expect.equal True

        , test "ulikSnapshotText contains emoji in ulik name" <|
            \() ->
                ulikSnapshotText testUlik
                |> String.contains "🟢 Ulik testowy"
                |> Expect.equal True
        ]
