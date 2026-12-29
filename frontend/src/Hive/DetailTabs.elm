module Hive.DetailTabs exposing (availableHiveDetailTabs, effectiveHiveDetailTab, hiveDetailTabForKind, hiveDetailTabKind, isLegacySpecialNote, isSpecialHiveDetailTab, mergeSpecialNotes, sortNotesDescending)

import Hive.BreedingEvaluation as BreedingEvaluation
import Notes.Tags as NoteTags
import Pollen.Alert as PollenAlert
import Pollen.Collection as PollenCollection
import Types.Core exposing (..)
import Types.Helpers exposing (workFrameTag)
import Types.Hive exposing (Hive)
import Types.Note exposing (Note)
import Varroa.Measurement as VarroaMeasurement
import Varroa.TreatmentForm as VarroaTreatmentForm


availableHiveDetailTabs : Model -> Hive -> List HiveDetailTab
availableHiveDetailTabs model hive =
    [ Just StateTab
    , Just QueenTab
    , if hive.usesWorkFrame then
        Just WorkFrameTab

      else
        Nothing
    , if model.config.enableVarroaMonitoring && hive.varroaMonitoringEnabled then
        Just VarroaTab

      else
        Nothing
    , Just VarroaTreatmentTab
    , if model.config.enableBreedingEvaluation && hive.breedingEvaluationEnabled then
        Just EvaluationTab

      else
        Nothing
    , if PollenAlert.enabledForHive model.data.apiaries hive && String.trim hive.pollenTrap /= "" && hive.pollenTrap /= "brak" then
        Just PollenTab

      else
        Nothing
    , if model.config.enableFeedingWintering then
        Just FeedingWinteringTab

      else
        Nothing
    , Just SettingsTab
    ]
        |> List.filterMap identity


effectiveHiveDetailTab : Model -> Hive -> HiveDetailTab
effectiveHiveDetailTab model hive =
    if List.member model.hiveDetail.hiveDetailTab (availableHiveDetailTabs model hive) then
        model.hiveDetail.hiveDetailTab

    else
        StateTab


isSpecialHiveDetailTab : HiveDetailTab -> Bool
isSpecialHiveDetailTab tab =
    case tab of
        WorkFrameTab ->
            True

        VarroaTab ->
            True

        VarroaTreatmentTab ->
            True

        EvaluationTab ->
            True

        PollenTab ->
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

        VarroaTreatmentTab ->
            "varroa-treatment"

        EvaluationTab ->
            "evaluation"

        PollenTab ->
            "pollen"

        FeedingWinteringTab ->
            "feeding-wintering"

        _ ->
            ""


hiveDetailTabForKind : String -> Maybe HiveDetailTab
hiveDetailTabForKind kind =
    case kind of
        "work-frame" ->
            Just WorkFrameTab

        "varroa" ->
            Just VarroaTab

        "varroa-treatment" ->
            Just VarroaTreatmentTab

        "evaluation" ->
            Just EvaluationTab

        "pollen" ->
            Just PollenTab

        "feeding-wintering" ->
            Just FeedingWinteringTab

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

        VarroaTreatmentTab ->
            VarroaTreatmentForm.isTreatmentNote note

        EvaluationTab ->
            isEvaluationLegacyNote note

        PollenTab ->
            PollenCollection.hasMarker note.text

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
