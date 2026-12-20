module Views.QueenRearing.Shared exposing (breedingFrameLabel, activeQueens, availableFinishers, availableStarters, detailId, fieldStyles, filteredBatches, formValue, input, inputBg, inputBorder, inputColor, section, selectField, selectFieldWithDefault, sortedBatches, tr)

import Dict
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import I18n.Common exposing (CommonTranslations)
import QueenRearing.Batches as Batches
import QueenRearing.Occupancy as Occupancy
import Types.Core exposing (..)
import Types.QueenRearing as QueenRearing
import Ui.Components as Ui


tr : CommonTranslations -> String -> String -> String
tr t en pl =
    if t.isEnglish then
        en

    else
        pl


formValue : Model -> String -> String
formValue model key =
    Dict.get key model.queenRearing.queenRearingForm |> Maybe.withDefault ""


inputBg : Model -> String
inputBg model =
    if model.shell.darkMode then
        "#2a2a2a"

    else
        "white"


inputColor : Model -> String
inputColor model =
    if model.shell.darkMode then
        "#e0e0e0"

    else
        "#333"


inputBorder : Model -> String
inputBorder model =
    if model.shell.darkMode then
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
            Dict.get key model.queenRearing.queenRearingForm |> Maybe.withDefault defaultVal
    in
    select ([ value currentVal, onInput (QueenRearingInput key), attribute "data-testid" testId ] ++ fieldStyles model) options


section : Model -> String -> List (Html Msg) -> Html Msg
section model title children =
    Ui.card [ class "mb-4" ]
        [ Ui.sectionHeader [ h3 [ class "mb-4 mt-0 text-lg font-semibold" ] [ text title ] ] []
        , div [] children
        ]


availableStarters : Model -> List QueenRearing.Colony
availableStarters model =
    List.filter (\colony -> colony.availability == Occupancy.Available) model.data.queenRearingData.starterColonies


availableFinishers : Model -> List QueenRearing.Colony
availableFinishers model =
    List.filter (\colony -> colony.availability == Occupancy.Available) model.data.queenRearingData.finisherColonies


activeQueens : Model -> List QueenRearing.BreederQueen
activeQueens model =
    List.filter .active model.data.queenRearingData.breederQueens


sortedBatches : Model -> List QueenRearing.RepeatingBatch
sortedBatches model =
    let
        sortedNumbers =
            model.data.queenRearingData.rearingBatches
                |> List.map (\batch -> { number = batch.number, status = batch.status, nextActionAt = batch.deadlineEpoch })
                |> Batches.sortBatches model.shell.currentEpoch
                |> List.map .number
    in
    List.filterMap (\number -> List.filter (\batch -> batch.number == number) model.data.queenRearingData.rearingBatches |> List.head) sortedNumbers


filteredBatches : Model -> List QueenRearing.RepeatingBatch
filteredBatches model =
    Batches.filterBatches
        model.queenRearing.queenRearingBatchSearch
        (Batches.batchStatusFromFilterString model.queenRearing.queenRearingBatchStatusFilter)
        model.data.queenRearingData.breederQueens
        (sortedBatches model)


detailId : Model -> Maybe String
detailId model =
    case model.shell.viewState of
        QueenRearingBatchView identifier ->
            Just identifier

        _ ->
            Nothing


breedingFrameLabel : CommonTranslations -> QueenRearing.BreedingFrame -> String
breedingFrameLabel t frame =
    frame.number ++ " (" ++ String.fromInt frame.larvaeCount ++ " " ++ tr t "larvae" "larw" ++ " · NFC: " ++ frame.nfcTagId ++ ")"
