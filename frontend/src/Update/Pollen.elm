module Update.Pollen exposing (pollenSeasonRange, updatePollen, validatePollenForm)

import ModelUpdate
import ModelSync exposing (refreshTodo, syncApiaryContents)
import Pollen.Alert as PollenAlert
import Pollen.Collection as Pollen
import Ports exposing (..)
import Types.Core exposing (..)
import Types.Hive exposing (..)
import Types.User exposing (..)
import Update.Hive exposing (refreshSpecialNotesForHive)


pollenSeasonRange : String -> ( String, String )
pollenSeasonRange currentDate =
    let
        year =
            String.left 4 (String.trim currentDate)
    in
    if String.length year == 4 then
        ( year ++ "-03-01", year ++ "-09-30" )

    else
        ( "", "" )


validatePollenForm : Model -> Result String { date : String, grams : Float }
validatePollenForm model =
    let
        effectiveDate =
            if String.trim model.commercialHive.pollenFormDate == "" then
                model.shell.currentDate

            else
                model.commercialHive.pollenFormDate
    in
    case Pollen.validateDate model.shell.currentDate effectiveDate of
        Err err ->
            Err err

        Ok date ->
            case Pollen.validateGrams model.commercialHive.pollenFormGrams of
                Err err ->
                    Err err

                Ok grams ->
                    Ok { date = date, grams = grams }


updatePollen : Msg -> Model -> Maybe ( Model, Cmd Msg )
updatePollen msg model =
    case msg of
        UpdatePollenFormDate value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate111 -> { sliceCommercialHiveUpdate111 | pollenFormDate = value, pollenFormError = Nothing }) (model)), Cmd.none )

        UpdatePollenFormGrams value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate110 -> { sliceCommercialHiveUpdate110 | pollenFormGrams = value, pollenFormError = Nothing }) (model)), Cmd.none )

        SubmitPollenCollection apiaryId hiveId ->
            Just
                (case validatePollenForm model of
                    Err err ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate108 -> { sliceCommercialHiveUpdate108 | pollenFormError = Just err }) (model)), Cmd.none )

                    Ok data ->
                        saveCollection model apiaryId hiveId data
                )

        QuickPollenCollection apiaryId hiveId ->
            Just (saveCollection model apiaryId hiveId { date = model.shell.currentDate, grams = 100 })

        PollenCollectionSaved payload ->
            Just
                (let
                    updatedHives =
                        List.map
                            (\h ->
                                if h.id == payload.hiveId then
                                    { h | lastPollenCollectionDate = Pollen.laterDate h.lastPollenCollectionDate payload.date }

                                else
                                    h
                            )
                            model.data.hives

                    baseModel =
                        (ModelUpdate.updateData (\sliceDataUpdate21 -> { sliceDataUpdate21 | hives = updatedHives, apiaries = syncApiaryContents (ModelUpdate.updateData (\sliceDataUpdate20 -> { sliceDataUpdate20 | hives = updatedHives }) (model)) }) ((ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate105 -> { sliceCommercialHiveUpdate105 | pollenSaving = False, pollenFormError = Nothing, pollenFormGrams = "", pollenFormDate = "" }) (model))))

                    ( notesModel, notesCmd ) =
                        refreshSpecialNotesForHive payload.apiaryId payload.hiveId (Just PollenTab) baseModel

                    chartCmd =
                        if baseModel.commercialHive.pollenLoadedApiaryId == Just payload.apiaryId && PollenAlert.enabledForApiaryId baseModel.data.apiaries payload.apiaryId then
                            jsLoadPollenCollections { apiaryId = payload.apiaryId }

                        else
                            Cmd.none
                 in
                 ( refreshTodo notesModel, Cmd.batch [ notesCmd, chartCmd ] )
                )

        PollenCollectionsReceived result ->
            Just
                (case result of
                    Ok data ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate101 -> { sliceCommercialHiveUpdate101 | pollenCollections = data.hives, pollenLoading = False, pollenError = Nothing, pollenLoadedApiaryId = Just data.apiaryId }) (model))
                        , Cmd.none
                        )

                    Err err ->
                        ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate96 -> { sliceCommercialHiveUpdate96 | pollenLoading = False, pollenError = Just err }) (model)), Cmd.none )
                )

        PollenLoadCollections ->
            Just
                (case model.commercialHive.pollenLoadedApiaryId of
                    Just apiaryId ->
                        if PollenAlert.enabledForApiaryId model.data.apiaries apiaryId then
                            ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate90 -> { sliceCommercialHiveUpdate90 | pollenLoading = True, pollenError = Nothing }) (model))
                            , jsLoadPollenCollections { apiaryId = apiaryId }
                            )

                        else
                            ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate83 -> { sliceCommercialHiveUpdate83 | pollenLoading = False }) (model)), Cmd.none )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SelectPollenHive maybeId ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate75 -> { sliceCommercialHiveUpdate75 | pollenSelectedHiveId = maybeId }) (model)), Cmd.none )

        UpdatePollenChartDateFrom value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate66 -> { sliceCommercialHiveUpdate66 | pollenChartDateFrom = value }) (model)), Cmd.none )

        UpdatePollenChartDateTo value ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate56 -> { sliceCommercialHiveUpdate56 | pollenChartDateTo = value }) (model)), Cmd.none )

        ClearPollenChartDateRange ->
            Just ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate45 -> { sliceCommercialHiveUpdate45 | pollenChartDateFrom = "", pollenChartDateTo = "" }) (model)), Cmd.none )

        PollenWholeSeason ->
            Just
                (let
                    ( from, to ) =
                        pollenSeasonRange model.shell.currentDate
                 in
                 ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate33 -> { sliceCommercialHiveUpdate33 | pollenChartDateFrom = from, pollenChartDateTo = to }) (model)), Cmd.none )
                )

        _ ->
            Nothing


saveCollection : Model -> String -> String -> { date : String, grams : Float } -> ( Model, Cmd Msg )
saveCollection model apiaryId hiveId data =
    let
        author =
            case model.shell.authState of
                LoggedIn user ->
                    { id = user.uid, email = user.email }

                LoggedOut ->
                    { id = "", email = "" }

        text =
            Pollen.buildNoteText { date = data.date, grams = data.grams, authorEmail = author.email }
    in
    ( (ModelUpdate.updateCommercialHive (\sliceCommercialHiveUpdate20 -> { sliceCommercialHiveUpdate20 | pollenSaving = True, pollenFormError = Nothing }) (model))
    , jsSavePollenCollection
        { apiaryId = apiaryId
        , hiveId = hiveId
        , date = data.date
        , grams = data.grams
        , text = text
        , authorId = author.id
        , authorEmail = author.email
        , tags = [ "pylek" ]
        }
    )
