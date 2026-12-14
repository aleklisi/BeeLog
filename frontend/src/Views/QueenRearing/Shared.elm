module Views.QueenRearing.Shared exposing (actionButton, breedingFrameLabel, activeQueens, availableFinishers, availableStarters, detailId, fieldStyles, filteredBatches, formValue, input, inputBg, inputBorder, inputColor, section, selectField, selectFieldWithDefault, sortedBatches, tr)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Batches as Batches
import QueenRearing.Occupancy as Occupancy
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing


tr : CommonTranslations -> String -> String -> String
tr t en pl =
    if t.isEnglish then
        en

    else
        pl


formValue : Model -> String -> String
formValue model key =
    Dict.get key model.queenRearingForm |> Maybe.withDefault ""


inputBg : Model -> String
inputBg model =
    if model.darkMode then
        "#2a2a2a"

    else
        "white"


inputColor : Model -> String
inputColor model =
    if model.darkMode then
        "#e0e0e0"

    else
        "#333"


inputBorder : Model -> String
inputBorder model =
    if model.darkMode then
        "1px solid #444"

    else
        "1px solid #ccc"


fieldStyles : Model -> List (Attribute Msg)
fieldStyles model =
    [ style "width" "100%", style "padding" "10px", style "font-size" "16px", style "margin-bottom" "10px", style "background" (inputBg model), style "color" (inputColor model), style "border" (inputBorder model), style "box-sizing" "border-box" ]


input : Model -> String -> String -> String -> Html Msg
input model key labelText inputType =
    label []
        [ text labelText
        , Html.input ([ type_ inputType, value (formValue model key), onInput (QueenRearingInput key), attribute "data-testid" ("qr-input-" ++ key) ] ++ fieldStyles model) []
        ]


selectField : Model -> String -> String -> List (Html Msg) -> Html Msg
selectField model key testId options =
    select ([ value (formValue model key), onInput (QueenRearingInput key), attribute "data-testid" testId ] ++ fieldStyles model) options


selectFieldWithDefault : Model -> String -> String -> String -> List (Html Msg) -> Html Msg
selectFieldWithDefault model key defaultVal testId options =
    let
        currentVal =
            Dict.get key model.queenRearingForm |> Maybe.withDefault defaultVal
    in
    select ([ value currentVal, onInput (QueenRearingInput key), attribute "data-testid" testId ] ++ fieldStyles model) options


actionButton : String -> Msg -> Html Msg
actionButton label msg =
    button [ onClick msg, style "padding" "8px 12px", style "margin" "4px", style "cursor" "pointer" ] [ text label ]


section : Model -> String -> List (Html Msg) -> Html Msg
section model title children =
    div
        [ class
            ("mb-4 rounded-xl border p-4 shadow-sm "
                ++ (if model.darkMode then
                        "border-slate-700 bg-slate-900 text-slate-100"

                    else
                        "border-slate-200 bg-white text-slate-900"
                   )
            )
        ]
        (h3 [ class "mb-4 mt-0 text-lg font-semibold" ] [ text title ] :: children)


availableStarters : Model -> List QueenRearing.Colony
availableStarters model =
    List.filter (\colony -> colony.availability == Occupancy.Available) model.queenRearingData.starterColonies


availableFinishers : Model -> List QueenRearing.Colony
availableFinishers model =
    List.filter (\colony -> colony.availability == Occupancy.Available) model.queenRearingData.finisherColonies


activeQueens : Model -> List QueenRearing.BreederQueen
activeQueens model =
    List.filter .active model.queenRearingData.breederQueens


sortedBatches : Model -> List QueenRearing.RepeatingBatch
sortedBatches model =
    let
        sortedNumbers =
            model.queenRearingData.rearingBatches
                |> List.map (\batch -> { number = batch.number, status = batch.status, nextActionAt = batch.deadlineEpoch })
                |> Batches.sortBatches model.currentEpoch
                |> List.map .number
    in
    List.filterMap (\number -> List.filter (\batch -> batch.number == number) model.queenRearingData.rearingBatches |> List.head) sortedNumbers


filteredBatches : Model -> List QueenRearing.RepeatingBatch
filteredBatches model =
    Batches.filterBatches
        model.queenRearingBatchSearch
        (Batches.batchStatusFromFilterString model.queenRearingBatchStatusFilter)
        model.queenRearingData.breederQueens
        (sortedBatches model)


detailId : Model -> Maybe String
detailId model =
    case model.viewState of
        QueenRearingBatchView identifier ->
            Just identifier

        _ ->
            Nothing


breedingFrameLabel : CommonTranslations -> QueenRearing.BreedingFrame -> String
breedingFrameLabel t frame =
    frame.number ++ " (" ++ String.fromInt frame.larvaeCount ++ " " ++ tr t "larvae" "larw" ++ " · NFC: " ++ frame.nfcTagId ++ ")"
