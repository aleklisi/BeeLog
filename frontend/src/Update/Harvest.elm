module Update.Harvest exposing (harvestSeasonRange, updateHarvest)

import ModelUpdate
import Harvest.Chart as HarvestChart
import ModelSync exposing (refreshTodo, syncApiaryContents)
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)


harvestSeasonRange : String -> ( String, String )
harvestSeasonRange currentDate =
    let
        year =
            String.left 4 (String.trim currentDate)
    in
    if String.length year == 4 then
        ( year ++ "-01-01", year ++ "-12-31" )

    else
        ( "", "" )


updateHarvest : Msg -> Model -> Maybe ( Model, Cmd Msg )
updateHarvest msg model =
    case msg of
        HarvestLoadCollections ->
            Just
                (case model.commercialHive.harvestLoadedApiaryId of
                    Just apiaryId ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate166 -> { sliceCommercialHiveUpdate166 | harvestLoading = True, harvestError = Nothing }) (model))
                        , jsLoadHarvestCollections { apiaryId = apiaryId }
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        HarvestCollectionsReceived result ->
            Just
                (case result of
                    Ok data ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate165 -> { sliceCommercialHiveUpdate165 | harvestCollections = data.hives, harvestLoading = False, harvestError = Nothing, harvestLoadedApiaryId = Just data.apiaryId }) (model))
                        , Cmd.none
                        )

                    Err err ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate163 -> { sliceCommercialHiveUpdate163 | harvestLoading = False, harvestError = Just err }) (model)), Cmd.none )
                )

        SelectHarvestHive maybeId ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate160 -> { sliceCommercialHiveUpdate160 | harvestSelectedHiveId = maybeId }) (model)), Cmd.none )

        ToggleHarvestHive hiveId ->
            let
                hidden =
                    model.commercialHive.harvestHiddenHiveIds
            in
            Just
                ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate156 -> { sliceCommercialHiveUpdate156 | harvestHiddenHiveIds = if List.member hiveId hidden then
                            List.filter (\id -> id /= hiveId) hidden

                        else
                            hiveId :: hidden }) (model))
                , Cmd.none
                )

        SetHarvestChartMode value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate151 -> { sliceCommercialHiveUpdate151 | harvestChartMode = value }) (model)), Cmd.none )

        UpdateHarvestChartDateFrom value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate145 -> { sliceCommercialHiveUpdate145 | harvestChartDateFrom = value }) (model)), Cmd.none )

        UpdateHarvestChartDateTo value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate138 -> { sliceCommercialHiveUpdate138 | harvestChartDateTo = value }) (model)), Cmd.none )

        ClearHarvestChartDateRange ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate130 -> { sliceCommercialHiveUpdate130 | harvestChartDateFrom = "", harvestChartDateTo = "" }) (model)), Cmd.none )

        HarvestWholeSeason ->
            Just
                (let
                    ( from, to ) =
                        harvestSeasonRange model.shell.currentDate
                 in
                 ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate121 -> { sliceCommercialHiveUpdate121 | harvestChartDateFrom = from, harvestChartDateTo = to }) (model)), Cmd.none )
                )

        _ ->
            Nothing
