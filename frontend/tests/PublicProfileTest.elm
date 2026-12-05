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
        , test "decodes an optional photo, address, and phone" <|
            \_ ->
                let
                    value =
                        Encode.object
                            [ ( "slug", Encode.string "apiary-one" )
                            , ( "displayName", Encode.string "Apiary One" )
                            , ( "descriptionMarkdown", Encode.string "About" )
                            , ( "addressText", Encode.string "Kraków" )
                            , ( "phone", Encode.string "+48123456789" )
                            , ( "published", Encode.bool True )
                            ]
                in
                case Decode.decodeValue PublicProfile.decodeProfile value of
                    Ok profile ->
                        Expect.equal
                            { slug = "apiary-one", displayName = "Apiary One", addressText = "Kraków", phone = "+48123456789", published = True }
                            { slug = profile.slug, displayName = profile.displayName, addressText = profile.addressText, phone = profile.phone, published = profile.published }

                    Err error ->
                        Expect.fail (Decode.errorToString error)
        ]
