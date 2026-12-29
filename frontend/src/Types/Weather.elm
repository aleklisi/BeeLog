module Types.Weather exposing (WeatherData, WeatherResponse, decodeWeatherResponse, weatherResponseDecoder)

import Json.Decode as Decode exposing (Decoder)


type alias WeatherData =
    { tempC : Float
    , windKmh : Float
    , precipMm : Float
    , code : Int
    , summary : String
    , city : String
    }


type alias WeatherResponse =
    { target : String
    , data : Result String WeatherData
    }


decodeWeatherResponse : Decode.Value -> Result String WeatherResponse
decodeWeatherResponse value =
    Decode.decodeValue weatherResponseDecoder value
        |> Result.mapError Decode.errorToString


weatherResponseDecoder : Decoder WeatherResponse
weatherResponseDecoder =
    Decode.map2 WeatherResponse
        (Decode.oneOf
            [ Decode.field "target" Decode.string
            , Decode.succeed "note"
            ]
        )
        (Decode.field "ok" Decode.bool
            |> Decode.andThen
                (\ok ->
                    if ok then
                        Decode.field "weather" weatherDataDecoder
                            |> Decode.map Ok

                    else
                        Decode.oneOf
                            [ Decode.field "reason" Decode.string
                            , Decode.succeed "network"
                            ]
                            |> Decode.map Err
                )
        )


weatherDataDecoder : Decoder WeatherData
weatherDataDecoder =
    Decode.map6 WeatherData
        (Decode.field "tempC" (Decode.oneOf [ Decode.float, Decode.int |> Decode.map toFloat ]))
        (Decode.field "windKmh" (Decode.oneOf [ Decode.float, Decode.int |> Decode.map toFloat ]))
        (Decode.field "precipMm" (Decode.oneOf [ Decode.float, Decode.int |> Decode.map toFloat ]))
        (Decode.oneOf
            [ Decode.field "code" Decode.int
            , Decode.field "code" (Decode.float |> Decode.map round)
            , Decode.succeed 0
            ]
        )
        (Decode.oneOf
            [ Decode.field "summary" Decode.string
            , Decode.succeed ""
            ]
        )
        (Decode.oneOf
            [ Decode.field "city" Decode.string
            , Decode.succeed ""
            ]
        )
