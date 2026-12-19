module Hive.NewHiveValidation exposing (NewHiveInput, customBreedLineMarker, newHiveBreedLineError, resolveBreedLine, validateNewHive)

import String


type alias NewHiveInput =
    { name : String
    , breedLine : String
    , customBreedLine : String
    }


customBreedLineMarker : String
customBreedLineMarker =
    "__custom__"


resolveBreedLine : NewHiveInput -> String
resolveBreedLine input =
    if input.breedLine == customBreedLineMarker then
        String.trim input.customBreedLine

    else
        input.breedLine


newHiveBreedLineError : NewHiveInput -> Maybe String
newHiveBreedLineError input =
    if input.breedLine == customBreedLineMarker && String.isEmpty (resolveBreedLine input) then
        Just "Linia matki jest wymagana"

    else
        Nothing


validateNewHive : NewHiveInput -> Result String String
validateNewHive input =
    if String.isEmpty (String.trim input.name) then
        Err "Nazwa ula jest wymagana"

    else
        case newHiveBreedLineError input of
            Just error ->
                Err error

            Nothing ->
                Ok (resolveBreedLine input)