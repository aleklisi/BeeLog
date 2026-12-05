module HiveSectionsTest exposing (suite)

import Expect
import Test exposing (..)
import Types.Helpers exposing (toggleHiveSection)


suite : Test
suite =
    describe "hive section state"
        [ test "opens the single settings section" <|
            \_ ->
                Expect.equal [ "settings" ] (toggleHiveSection "settings" [])
        , test "closes the single settings section" <|
            \_ ->
                Expect.equal [] (toggleHiveSection "settings" [ "settings" ])
        ]
