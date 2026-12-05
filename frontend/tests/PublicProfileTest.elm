module PublicProfileTest exposing (suite)

import Expect
import Json.Decode as Decode
import Json.Encode as Encode
import PublicProfile
import String
import Test exposing (..)


suite : Test
suite =
    describe "Public profile"
        [ test "accepts valid slugs and rejects invalid, reserved, and boundary formats" <|
            \_ ->
                Expect.all
                    [ \_ -> Expect.equal True (PublicProfile.validSlug "pasieka-lisiecka-2026")
                    , \_ -> Expect.equal True (PublicProfile.validSlug "bee123")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "ab")
                    , \_ -> Expect.equal False (PublicProfile.validSlug (String.repeat 41 "a"))
                    , \_ -> Expect.equal False (PublicProfile.validSlug "-pasieka")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "pasieka-")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "pasieka--lis")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "Pasieka")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "łąka-pszczela")
                    , \_ -> Expect.equal False (PublicProfile.validSlug "nasze-pasieki")
                    ]
                    ()
        , test "decodes an optional photo, address, phone, and location" <|
            \_ ->
                let
                    value =
                        Encode.object
                            [ ( "slug", Encode.string "apiary-one" )
                            , ( "displayName", Encode.string "Apiary One" )
                            , ( "descriptionMarkdown", Encode.string "About" )
                            , ( "published", Encode.bool True )
                            , ( "location", Encode.object [ ( "lat", Encode.float 52.1 ), ( "lng", Encode.float 21.0 ) ] )
                            ]
                in
                case Decode.decodeValue PublicProfile.decodeProfile value of
                    Ok profile ->
                        Expect.equal
                            { slug = "apiary-one", displayName = "Apiary One", latitude = Just 52.1, longitude = Just 21.0, published = True }
                            { slug = profile.slug, displayName = profile.displayName, latitude = profile.latitude, longitude = profile.longitude, published = profile.published }

                    Err error ->
                        Expect.fail (Decode.errorToString error)
        ]
