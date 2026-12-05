module HiveSectionsTest exposing (suite)

import Expect
import Test exposing (..)
import Types.Helpers exposing (toggleHiveSection)


suite : Test
suite =
    describe "hive section state"
        [ test "expands a section without changing other sections" <|
            \_ ->
                Expect.equal [ "queen", "data" ] (toggleHiveSection "queen" [ "data" ])
        , test "collapses only the selected section" <|
            \_ ->
                Expect.equal [ "nfc" ] (toggleHiveSection "data" [ "data", "nfc" ])
        ]
