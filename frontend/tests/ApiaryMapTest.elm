module ApiaryMapTest exposing (suite)

import ApiaryMap exposing (MapLocation)
import Expect
import Test exposing (..)
import Types.Core
import Types.User exposing (PublicProfile)


profile : String -> String -> PublicProfile
profile slug addressText =
    { slug = slug
    , displayName = "Apiary " ++ slug
    , descriptionMarkdown = ""
    , photoDataUrl = ""
    , addressText = addressText
    , phone = ""
    , published = True
    }


location : String -> Float -> Float -> MapLocation
location slug lat lng =
    { slug = slug
    , displayName = "Apiary " ++ slug
    , addressText = "Address " ++ slug
    , lat = lat
    , lng = lng
    }


suite : Test
suite =
    describe "Apiary map"
        [ test "keeps only trimmed, non-empty addresses as geocode candidates" <|
            \_ ->
                let
                    candidates =
                        ApiaryMap.candidatesFromProfiles
                            [ profile "one" "  Kraków  "
                            , profile "two" ""
                            , profile "three" "   "
                            , profile "four" "Gdańsk"
                            ]
                in
                Expect.equal
                    [ { slug = "one", displayName = "Apiary one", addressText = "Kraków" }
                    , { slug = "four", displayName = "Apiary four", addressText = "Gdańsk" }
                    ]
                    candidates
        , test "merges a location by slug without duplicating entries" <|
            \_ ->
                let
                    merged =
                        ApiaryMap.mergeLocation (location "one" 52.0 21.0)
                            [ location "one" 50.0 19.0, location "two" 51.0 20.0 ]
                in
                Expect.equal
                    [ ( "one", 52.0, 21.0 ), ( "two", 51.0, 20.0 ) ]
                    (List.map (\item -> ( item.slug, item.lat, item.lng )) merged)
        , test "reports an empty directory address state in Polish and English" <|
            \_ ->
                Expect.all
                    [ \_ ->
                        Expect.equal
                            "Żadna pasieka w katalogu nie ma adresu do wyświetlenia na mapie."
                            (ApiaryMap.statusText { english = False, total = 0, located = 0, pending = 0, failed = 0 })
                    , \_ ->
                        Expect.equal
                            "No apiary in the directory has an address to show on the map."
                            (ApiaryMap.statusText { english = True, total = 0, located = 0, pending = 0, failed = 0 })
                    ]
                    ()
        , test "reports progress and final counts in both languages" <|
            \_ ->
                Expect.all
                    [ \_ ->
                        Expect.equal
                            "Lokalizowanie pasiek… (pozostało: 3)"
                            (ApiaryMap.statusText { english = False, total = 3, located = 0, pending = 3, failed = 0 })
                    , \_ ->
                        Expect.equal
                            "Na mapie: 1 z 3 pasiek. Lokalizowanie… (pozostało: 2)"
                            (ApiaryMap.statusText { english = False, total = 3, located = 1, pending = 2, failed = 0 })
                    , \_ ->
                        Expect.equal
                            "On the map: 2 of 3 apiaries."
                            (ApiaryMap.statusText { english = True, total = 3, located = 2, pending = 0, failed = 1 })
                    ]
                    ()
        , test "reports that no address could be located" <|
            \_ ->
                Expect.all
                    [ \_ ->
                        Expect.equal
                            "Nie udało się ustalić lokalizacji żadnej pasieki na podstawie adresów."
                            (ApiaryMap.statusText { english = False, total = 2, located = 0, pending = 0, failed = 2 })
                    , \_ ->
                        Expect.equal
                            "Could not locate any apiary from the published addresses."
                            (ApiaryMap.statusText { english = True, total = 2, located = 0, pending = 0, failed = 2 })
                    ]
                    ()
        ]
