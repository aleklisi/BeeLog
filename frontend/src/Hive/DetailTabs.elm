module Hive.DetailTabs exposing (availableHiveDetailTabs, effectiveHiveDetailTab, hiveDetailTabForKind, hiveDetailTabKind, isLegacySpecialNote, isSpecialHiveDetailTab, mergeSpecialNotes, sortNotesDescending)

import Hive.BreedingEvaluation as BreedingEvaluation
import Notes.Tags as NoteTags
import Types.Core exposing (..)
import Types.Helpers exposing (workFrameTag)
import Types.Hive exposing (Hive)
import Types.Note exposing (Note)
import Varroa.Measurement as VarroaMeasurement


availableHiveDetailTabs : Model -> Hive -> List HiveDetailTab
availableHiveDetailTabs model hive =
    [ Just StateTab
    , Just QueenTab
    , if hive.usesWorkFrame then
        Just WorkFrameTab

      else
        Nothing
    , if model.enableVarroaMonitoring && hive.varroaMonitoringEnabled then
        Just VarroaTab

      else
        Nothing
    , if model.enableBreedingEvaluation && hive.breedingEvaluationEnabled then
        Just EvaluationTab

      else
        Nothing
    , if String.trim hive.pollenTrap /= "" && hive.pollenTrap /= "brak" then
        Just PollenTab

      else
        Nothing
    , Just SettingsTab
    ]
        |> List.filterMap identity


effectiveHiveDetailTab : Model -> Hive -> HiveDetailTab
effectiveHiveDetailTab model hive =
    if List.member model.hiveDetailTab (availableHiveDetailTabs model hive) then
        model.hiveDetailTab

    else
        StateTab


isSpecialHiveDetailTab : HiveDetailTab -> Bool
isSpecialHiveDetailTab tab =
    case tab of
        WorkFrameTab ->
            True

        VarroaTab ->
            True

        EvaluationTab ->
            True

        _ ->
            False


hiveDetailTabKind : HiveDetailTab -> String
hiveDetailTabKind tab =
    case tab of
        WorkFrameTab ->
            "work-frame"

        VarroaTab ->
            "varroa"

        EvaluationTab ->
            "evaluation"

        _ ->
            ""


hiveDetailTabForKind : String -> Maybe HiveDetailTab
hiveDetailTabForKind kind =
    case kind of
        "work-frame" ->
            Just WorkFrameTab

        "varroa" ->
            Just VarroaTab

        "evaluation" ->
            Just EvaluationTab

        _ ->
            Nothing


isWorkFrameLegacyNote : Note -> Bool
isWorkFrameLegacyNote note =
    NoteTags.containsTag workFrameTag note.tags
        || String.startsWith "[BeeLog ramka pracy v1]" (String.trim note.text)


isVarroaLegacyNote : Note -> Bool
isVarroaLegacyNote note =
    VarroaMeasurement.parseNote note /= Nothing


isEvaluationLegacyNote : Note -> Bool
isEvaluationLegacyNote note =
    BreedingEvaluation.parseNote note /= Nothing


isLegacySpecialNote : HiveDetailTab -> Note -> Bool
isLegacySpecialNote tab note =
    case tab of
        WorkFrameTab ->
            isWorkFrameLegacyNote note

        VarroaTab ->
            isVarroaLegacyNote note

        EvaluationTab ->
            isEvaluationLegacyNote note

        _ ->
            False


sortNotesDescending : List Note -> List Note
sortNotesDescending notes =
    List.sortBy (\note -> -note.timestampEpoch) notes


mergeSpecialNotes : HiveDetailTab -> List Note -> List Note -> List Note
mergeSpecialNotes tab fetchedNotes loadedNotes =
    let
        fetchedIds =
            List.map .id fetchedNotes

        legacyNotes =
            loadedNotes
                |> List.filter (isLegacySpecialNote tab)
                |> List.filter (\note -> not (List.member note.id fetchedIds))

        dedupedFetched =
            List.foldl
                (\note acc ->
                    if List.member note.id (List.map .id acc) then
                        acc

                    else
                        acc ++ [ note ]
                )
                []
                fetchedNotes
    in
    sortNotesDescending (dedupedFetched ++ legacyNotes)
