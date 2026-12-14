module ApiaryMap exposing (GeocodeCandidate, MapLocation, candidatesFromProfiles, decodeSnapshot, isAddressUsable, mergeLocation, statusText)

import Json.Decode as Decode
import Types.Core
import Types.User exposing (ApiaryMapLocation, ApiaryMapSnapshot, PublicProfile)


type alias GeocodeCandidate =
    { slug : String
    , displayName : String
    , addressText : String
    }


type alias MapLocation =
    ApiaryMapLocation


isAddressUsable : String -> Bool
isAddressUsable addressText =
    String.trim addressText /= ""


candidatesFromProfiles : List PublicProfile -> List GeocodeCandidate
candidatesFromProfiles profiles =
    profiles
        |> List.filterMap
            (\profile ->
                let
                    addressText =
                        String.trim profile.addressText
                in
                if addressText == "" then
                    Nothing

                else
                    Just
                        { slug = profile.slug
                        , displayName = profile.displayName
                        , addressText = addressText
                        }
            )


mergeLocation : MapLocation -> List MapLocation -> List MapLocation
mergeLocation location locations =
    location :: List.filter (\existing -> existing.slug /= location.slug) locations


decodeSnapshot : Decode.Decoder ApiaryMapSnapshot
decodeSnapshot =
    Decode.map3 ApiaryMapSnapshot
        (Decode.field "locations" (Decode.list decodeLocation))
        (Decode.field "pending" Decode.int)
        (Decode.field "failed" Decode.int)


decodeLocation : Decode.Decoder ApiaryMapLocation
decodeLocation =
    Decode.map5 ApiaryMapLocation
        (Decode.field "slug" Decode.string)
        (Decode.field "displayName" Decode.string)
        (Decode.field "addressText" Decode.string)
        (Decode.field "lat" Decode.float)
        (Decode.field "lng" Decode.float)


statusText : { english : Bool, total : Int, located : Int, pending : Int, failed : Int } -> String
statusText summary =
    if summary.total == 0 then
        if summary.english then
            "No apiary in the directory has an address to show on the map."

        else
            "Żadna pasieka w katalogu nie ma adresu do wyświetlenia na mapie."

    else if summary.located == 0 then
        if summary.pending > 0 then
            if summary.english then
                "Locating apiaries… (" ++ String.fromInt summary.pending ++ " remaining)"

            else
                "Lokalizowanie pasiek… (pozostało: " ++ String.fromInt summary.pending ++ ")"

        else if summary.english then
            "Could not locate any apiary from the published addresses."

        else
            "Nie udało się ustalić lokalizacji żadnej pasieki na podstawie adresów."

    else if summary.pending > 0 then
        if summary.english then
            "On the map: " ++ String.fromInt summary.located ++ " of " ++ String.fromInt summary.total ++ " apiaries. Locating… (" ++ String.fromInt summary.pending ++ " remaining)"

        else
            "Na mapie: " ++ String.fromInt summary.located ++ " z " ++ String.fromInt summary.total ++ " pasiek. Lokalizowanie… (pozostało: " ++ String.fromInt summary.pending ++ ")"

    else if summary.english then
        "On the map: " ++ String.fromInt summary.located ++ " of " ++ String.fromInt summary.total ++ " apiaries."

    else
        "Na mapie: " ++ String.fromInt summary.located ++ " z " ++ String.fromInt summary.total ++ " pasiek."
