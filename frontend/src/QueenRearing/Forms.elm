module QueenRearing.Forms exposing (clearQueenResourceForm, queenFormValue, queenResourceFields)

import Dict
import Json.Encode as Encode
import Types.Core exposing (Model)


queenFormValue : String -> Model -> String
queenFormValue key model =
    Dict.get key model.queenRearing.queenRearingForm |> Maybe.withDefault ""


queenResourceFields : String -> Bool -> Model -> Encode.Value
queenResourceFields kind _ model =
    let
        breedLine =
            queenFormValue "breederQueens.breedLine" model

        ( breed, line ) =
            case String.trim breedLine of
                "" ->
                    ( "", "" )

                bl ->
                    case String.split " " bl of
                        [ b ] ->
                            ( b, "" )

                        b :: ls ->
                            ( b, String.join " " ls )

                        _ ->
                            ( "", "" )

        pairs =
            case kind of
                "breederQueens" ->
                    [ ( "breed", Encode.string breed )
                    , ( "line", Encode.string line )
                    , ( "markingColor", Encode.string (queenFormValue "breederQueens.markingColor" model) )
                    , ( "markingCode", Encode.string (queenFormValue "breederQueens.markingCode" model) )
                    , ( "hiveNumber", Encode.string (queenFormValue "breederQueens.hiveNumber" model) )
                    ]

                "breedingFrames" ->
                    [ ( "number", Encode.string (queenFormValue "breedingFrames.number" model) )
                    , ( "larvaeCount", Encode.int (String.toInt (queenFormValue "breedingFrames.larvaeCount" model) |> Maybe.withDefault 0) )
                    , ( "nfcTagId", Encode.string (queenFormValue "breedingFrames.nfcTagId" model) )
                    ]

                _ ->
                    [ ( "hiveNumber", Encode.string (queenFormValue (kind ++ ".hiveNumber") model) )
                    , ( "name", Encode.string (queenFormValue (kind ++ ".name") model) )
                    ]
    in
    Encode.object pairs


clearQueenResourceForm : String -> Dict.Dict String String -> Dict.Dict String String
clearQueenResourceForm kind form =
    case kind of
        "breederQueens" ->
            Dict.remove "breederQueens.breedLine"
                (Dict.remove "breederQueens.markingColor"
                    (Dict.remove "breederQueens.markingCode"
                        (Dict.remove "breederQueens.hiveNumber" form)
                    )
                )

        "breedingFrames" ->
            Dict.remove "breedingFrames.number"
                (Dict.remove "breedingFrames.larvaeCount"
                    (Dict.remove "breedingFrames.nfcTagId" form)
                )

        _ ->
            Dict.remove (kind ++ ".hiveNumber")
                (Dict.remove (kind ++ ".name") form)
