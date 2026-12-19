module Update.Harvest exposing (harvestSeasonRange, updateHarvest)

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
                (case model.harvestLoadedApiaryId of
                    Just apiaryId ->
                        ( { model | harvestLoading = True, harvestError = Nothing }
                        , jsLoadHarvestCollections { apiaryId = apiaryId }
                        )

                    Nothing ->
                        ( model, Cmd.none )
                )

        HarvestCollectionsReceived result ->
            Just
                (case result of
                    Ok data ->
                        ( { model
                            | harvestCollections = data.hives
                            , harvestLoading = False
                            , harvestError = Nothing
                            , harvestLoadedApiaryId = Just data.apiaryId
                          }
                        , Cmd.none
                        )

                    Err err ->
                        ( { model | harvestLoading = False, harvestError = Just err }, Cmd.none )
                )

        SelectHarvestHive maybeId ->
            Just ( { model | harvestSelectedHiveId = maybeId }, Cmd.none )

        ToggleHarvestHive hiveId ->
            let
                hidden =
                    model.harvestHiddenHiveIds
            in
            Just
                ( { model
                    | harvestHiddenHiveIds =
                        if List.member hiveId hidden then
                            List.filter (\id -> id /= hiveId) hidden

                        else
                            hiveId :: hidden
                  }
                , Cmd.none
                )

        SetHarvestChartMode value ->
            Just ( { model | harvestChartMode = value }, Cmd.none )

        UpdateHarvestChartDateFrom value ->
            Just ( { model | harvestChartDateFrom = value }, Cmd.none )

        UpdateHarvestChartDateTo value ->
            Just ( { model | harvestChartDateTo = value }, Cmd.none )

        ClearHarvestChartDateRange ->
            Just ( { model | harvestChartDateFrom = "", harvestChartDateTo = "" }, Cmd.none )

        HarvestWholeSeason ->
            Just
                (let
                    ( from, to ) =
                        harvestSeasonRange model.currentDate
                 in
                 ( { model | harvestChartDateFrom = from, harvestChartDateTo = to }, Cmd.none )
                )

        _ ->
            Nothing
