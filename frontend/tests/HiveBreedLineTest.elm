module HiveBreedLineTest exposing (suite)

import Expect
import Hive.NewHiveValidation as NewHiveValidation
import Json.Decode as Decode
import Test exposing (..)
import Types.Decoders exposing (decodeHives, decodeQueen)


suite : Test
suite =
    describe "Queen breed line"
        [ describe "NewHiveValidation"
            [ test "resolves a configured line" <|
                \() ->
                    NewHiveValidation.resolveBreedLine
                        { name = "Ul 1"
                        , breedLine = "Carnianska"
                        , customBreedLine = ""
                        }
                        |> Expect.equal "Carnianska"
            , test "trims a custom line" <|
                \() ->
                    NewHiveValidation.resolveBreedLine
                        { name = "Ul 1"
                        , breedLine = NewHiveValidation.customBreedLineMarker
                        , customBreedLine = "  Lokalna linia A  "
                        }
                        |> Expect.equal "Lokalna linia A"
            , test "rejects an empty custom line" <|
                \() ->
                    NewHiveValidation.newHiveBreedLineError
                        { name = "Ul 1"
                        , breedLine = NewHiveValidation.customBreedLineMarker
                        , customBreedLine = ""
                        }
                        |> Expect.equal (Just "Linia matki jest wymagana")
            , test "rejects a whitespace-only custom line" <|
                \() ->
                    NewHiveValidation.newHiveBreedLineError
                        { name = "Ul 1"
                        , breedLine = NewHiveValidation.customBreedLineMarker
                        , customBreedLine = "   "
                        }
                        |> Expect.equal (Just "Linia matki jest wymagana")
            , test "allows an empty configured line" <|
                \() ->
                    NewHiveValidation.newHiveBreedLineError
                        { name = "Ul 1"
                        , breedLine = ""
                        , customBreedLine = ""
                        }
                        |> Expect.equal Nothing
            , test "validates the hive name first" <|
                \() ->
                    NewHiveValidation.validateNewHive
                        { name = "   "
                        , breedLine = NewHiveValidation.customBreedLineMarker
                        , customBreedLine = ""
                        }
                        |> Expect.equal (Err "Nazwa ula jest wymagana")
            , test "validates creation with a custom line" <|
                \() ->
                    NewHiveValidation.validateNewHive
                        { name = "Ul 1"
                        , breedLine = NewHiveValidation.customBreedLineMarker
                        , customBreedLine = "Lokalna linia A"
                        }
                        |> Expect.equal (Ok "Lokalna linia A")
            , test "accepts a hive name with a leading circle emoji" <|
                \() ->
                    NewHiveValidation.validateNewHive
                        { name = "🔴 Mój ul"
                        , breedLine = "Carnianska"
                        , customBreedLine = ""
                        }
                        |> Expect.equal (Ok "Carnianska")
            , test "accepts a hive name with a circle emoji in the middle" <|
                \() ->
                    NewHiveValidation.validateNewHive
                        { name = "Ul 🟢 weselny nr 1"
                        , breedLine = ""
                        , customBreedLine = ""
                        }
                        |> Expect.equal (Ok "")
            , test "accepts a hive name with multiple leading circle emojis" <|
                \() ->
                    NewHiveValidation.validateNewHive
                        { name = "🔴🟡🟢 Ul testowy"
                        , breedLine = ""
                        , customBreedLine = ""
                        }
                        |> Expect.equal (Ok "")
            ]
        , describe "Decoding"
            [ test "decodeQueen defaults a missing breedLine to an empty string" <|
                \() ->
                    case Decode.decodeString decodeQueen "{\"hasOpalit\": false, \"color\": \"Biały\", \"number\": \"\"}" of
                        Ok queen ->
                            queen.breedLine |> Expect.equal ""

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodeHives defaults a missing queen.breedLine to an empty string" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"hive-1\",\"apiaryId\":\"ap-1\",\"name\":\"Ul 1\",\"queen\":{\"hasOpalit\":false,\"color\":\"Biały\",\"number\":\"\"}}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case hives of
                                hive :: _ ->
                                    hive.queen.breedLine |> Expect.equal ""

                                [] ->
                                    Expect.fail "Expected at least one hive"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodeHives reads queen.breedLine" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"hive-1\",\"apiaryId\":\"ap-1\",\"name\":\"Ul 1\",\"queen\":{\"hasOpalit\":false,\"color\":\"Biały\",\"number\":\"\",\"breedLine\":\"Carnianska\"}}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case hives of
                                hive :: _ ->
                                    hive.queen.breedLine |> Expect.equal "Carnianska"

                                [] ->
                                    Expect.fail "Expected at least one hive"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodeHives defaults missing isActive to true" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"hive-1\",\"apiaryId\":\"ap-1\",\"name\":\"Ul 1\"}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case hives of
                                hive :: _ ->
                                    hive.isActive |> Expect.equal True

                                [] ->
                                    Expect.fail "Expected at least one hive"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            , test "decodeHives reads isActive false" <|
                \() ->
                    let
                        json =
                            "[{\"id\":\"hive-1\",\"apiaryId\":\"ap-1\",\"name\":\"Ul 1\",\"isActive\":false}]"
                    in
                    case Decode.decodeString decodeHives json of
                        Ok hives ->
                            case hives of
                                hive :: _ ->
                                    hive.isActive |> Expect.equal False

                                [] ->
                                    Expect.fail "Expected at least one hive"

                        Err err ->
                            Expect.fail (Decode.errorToString err)
            ]
        ]