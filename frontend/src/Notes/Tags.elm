module Notes.Tags exposing (addTag, canonicalTag, cleanTag, containsTag, distinctTags, filterNotes, hasTodoTag, maxNoteTags, normalize, predefinedTags, removeTag, resolveTag, sortTags, tagColorClass, todoTag, togglePredefinedTag)

import Types.Core
import Types.Note exposing (Note)


todoTag : String
todoTag =
    "todo"


predefinedTags : List String
predefinedTags =
    [ "warroza", "karmienie", "matka", "przeglad", "leczenie", "pylek", "todo", "pogoda" ]


maxNoteTags : Int
maxNoteTags =
    8


tagAliases : List ( String, List String )
tagAliases =
    [ ( "warroza", [ "warroza", "varroa" ] )
    , ( "karmienie", [ "karmienie", "feeding" ] )
    , ( "matka", [ "matka", "queen" ] )
    , ( "przeglad", [ "przeglad", "przegląd", "inspection" ] )
    , ( "leczenie", [ "leczenie", "treatment" ] )
    , ( "pylek", [ "pylek", "pyłek", "pollen" ] )
    , ( "todo", [ "todo", "to do", "do zrobienia" ] )
    , ( "pogoda", [ "pogoda", "weather" ] )
    ]


cleanTag : String -> String
cleanTag input =
    String.words input |> String.join " "


normalize : String -> String
normalize input =
    cleanTag input |> String.toLower


resolveTag : String -> Maybe String
resolveTag input =
    let
        normalized =
            normalize input
    in
    tagAliases
        |> List.filter (\(_, aliases) -> List.member normalized aliases)
        |> List.head
        |> Maybe.map Tuple.first


canonicalTag : String -> String
canonicalTag input =
    case resolveTag input of
        Just key ->
            key

        Nothing ->
            normalize input


tagColorClass : String -> String
tagColorClass input =
    case resolveTag input of
        Just key ->
            "note-tag-" ++ key

        Nothing ->
            "note-tag-legacy"


containsTag : String -> List String -> Bool
containsTag tag tags =
    List.any (\t -> canonicalTag t == canonicalTag tag) tags


addTag : String -> List String -> Result String (List String)
addTag input current =
    let
        cleaned =
            cleanTag input
    in
    if String.isEmpty cleaned then
        Err "empty"

    else
        case resolveTag cleaned of
            Nothing ->
                Err "unknown"

            Just key ->
                if containsTag key current then
                    Err "duplicate"

                else if List.length current >= maxNoteTags then
                    Err "limit"

                else
                    Ok (sortTags (current ++ [ key ]))


togglePredefinedTag : String -> List String -> Result String (List String)
togglePredefinedTag key current =
    if containsTag key current then
        Ok (removeTag key current)

    else
        addTag key current


removeTag : String -> List String -> List String
removeTag tag current =
    List.filter (\t -> canonicalTag t /= canonicalTag tag) current


sortTags : List String -> List String
sortTags tags =
    let
        indexed =
            List.indexedMap (\i t -> ( i, t )) tags

        rank entry =
            case resolveTag (Tuple.second entry) of
                Just key ->
                    ( List.indexedMap (\i k -> ( k, i )) predefinedTags
                        |> List.filter (\( k, _ ) -> k == key)
                        |> List.head
                        |> Maybe.map Tuple.second
                        |> Maybe.withDefault (List.length predefinedTags)
                    , 0
                    )

                Nothing ->
                    ( List.length predefinedTags, Tuple.first entry )

        deduped =
            List.foldl
                (\entry acc ->
                    let
                        stored =
                            case resolveTag (Tuple.second entry) of
                                Just key ->
                                    key

                                Nothing ->
                                    Tuple.second entry
                    in
                    if containsTag stored acc then
                        acc

                    else
                        acc ++ [ stored ]
                )
                []
                indexed
    in
    deduped
        |> List.indexedMap (\i t -> ( i, t ))
        |> List.sortBy (\entry -> ( rank ( Tuple.first entry, Tuple.second entry ), Tuple.first entry ))
        |> List.map Tuple.second


distinctTags : List Note -> List String
distinctTags notes =
    sortTags (List.concatMap .tags notes)


filterNotes : Maybe String -> List Note -> List Note
filterNotes maybeTag notes =
    case maybeTag of
        Nothing ->
            notes

        Just tag ->
            List.filter (\n -> containsTag tag n.tags) notes


hasTodoTag : List Note -> Bool
hasTodoTag notes =
    List.any (\note -> containsTag todoTag note.tags) notes
