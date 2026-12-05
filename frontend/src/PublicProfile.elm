module PublicProfile exposing (decodeProfile, reservedSlug, validSlug)

import Json.Decode as Decode
import String
import Types.Core exposing (PublicProfile)


reservedSlug : String -> Bool
reservedSlug slug =
    List.member (String.toLower slug)
        [ "nasze-pasieki", "q", "settings", "api", "login", "assets", "static", "index", "favicon.ico", "performance", "privacy", "terms", "register", "logout" ]


validSlug : String -> Bool
validSlug slug =
    let
        chars =
            String.toList slug

        validCharacter character =
            (character >= 'a' && character <= 'z') || (character >= '0' && character <= '9') || character == '-'
    in
    String.length slug >= 3
        && String.length slug <= 40
        && not (reservedSlug slug)
        && List.all validCharacter chars
        && not (String.startsWith "-" slug)
        && not (String.endsWith "-" slug)
        && not (String.contains "--" slug)


decodeProfile : Decode.Decoder PublicProfile
decodeProfile =
    Decode.succeed PublicProfile
        |> andMap
        (Decode.field "slug" Decode.string)
        |> andMap
        (Decode.field "displayName" Decode.string)
        |> andMap
        (Decode.field "descriptionMarkdown" Decode.string)
        |> andMap
        (Decode.oneOf [ Decode.field "photoDataUrl" Decode.string, Decode.succeed "" ])
        |> andMap
        (Decode.oneOf [ Decode.field "addressText" Decode.string, Decode.succeed "" ])
        |> andMap
        (Decode.oneOf [ Decode.field "phone" Decode.string, Decode.succeed "" ])
        |> andMap
        (Decode.maybe (Decode.at [ "location", "lat" ] Decode.float))
        |> andMap
        (Decode.maybe (Decode.at [ "location", "lng" ] Decode.float))
        |> andMap
        (Decode.field "published" Decode.bool)


andMap : Decode.Decoder a -> Decode.Decoder (a -> b) -> Decode.Decoder b
andMap argument function =
    Decode.map2 (|>) argument function
