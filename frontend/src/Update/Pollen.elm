module Update.Pollen exposing (pollenSeasonRange, updatePollen, validatePollenForm)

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
            if String.trim model.pollenFormDate == "" then
                model.currentDate

            else
                model.pollenFormDate
    in
    case Pollen.validateDate model.currentDate effectiveDate of
        Err err ->
            Err err

        Ok date ->
            case Pollen.validateGrams model.pollenFormGrams of
                Err err ->
                    Err err

                Ok grams ->
                    Ok { date = date, grams = grams }


updatePollen : Msg -> Model -> Maybe ( Model, Cmd Msg )
updatePollen msg model =
    case msg of
        UpdatePollenFormDate value ->
            Just ( { model | pollenFormDate = value, pollenFormError = Nothing }, Cmd.none )

        UpdatePollenFormGrams value ->
            Just ( { model | pollenFormGrams = value, pollenFormError = Nothing }, Cmd.none )

        SubmitPollenCollection apiaryId hiveId ->
            Just
                (case validatePollenForm model of
                    Err err ->
                        ( { model | pollenFormError = Just err }, Cmd.none )

                    Ok data ->
                        saveCollection model apiaryId hiveId data
                )

        QuickPollenCollection apiaryId hiveId ->
            Just (saveCollection model apiaryId hiveId { date = model.currentDate, grams = 100 })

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
                            model.hives

                    baseModel =
                        { model
                            | hives = updatedHives
                            , apiaries = syncApiaryContents { model | hives = updatedHives }
                            , pollenSaving = False
                            , pollenFormError = Nothing
                            , pollenFormGrams = ""
                            , pollenFormDate = ""
                        }

                    ( notesModel, notesCmd ) =
                        refreshSpecialNotesForHive payload.apiaryId payload.hiveId (Just PollenTab) baseModel

                    chartCmd =
                        if baseModel.pollenLoadedApiaryId == Just payload.apiaryId && PollenAlert.enabledForApiaryId baseModel.apiaries payload.apiaryId then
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
                        ( { model
                            | pollenCollections = data.hives
                            , pollenLoading = False
                            , pollenError = Nothing
                            , pollenLoadedApiaryId = Just data.apiaryId
                          }
                        , Cmd.none
                        )

                    Err err ->
                        ( { model | pollenLoading = False, pollenError = Just err }, Cmd.none )
                )

        PollenLoadCollections ->
            Just
                (case model.pollenLoadedApiaryId of
                    Just apiaryId ->
                        if PollenAlert.enabledForApiaryId model.apiaries apiaryId then
                            ( { model | pollenLoading = True, pollenError = Nothing }
                            , jsLoadPollenCollections { apiaryId = apiaryId }
                            )

                        else
                            ( { model | pollenLoading = False }, Cmd.none )

                    Nothing ->
                        ( model, Cmd.none )
                )

        SelectPollenHive maybeId ->
            Just ( { model | pollenSelectedHiveId = maybeId }, Cmd.none )

        UpdatePollenChartDateFrom value ->
            Just ( { model | pollenChartDateFrom = value }, Cmd.none )

        UpdatePollenChartDateTo value ->
            Just ( { model | pollenChartDateTo = value }, Cmd.none )

        ClearPollenChartDateRange ->
            Just ( { model | pollenChartDateFrom = "", pollenChartDateTo = "" }, Cmd.none )

        PollenWholeSeason ->
            Just
                (let
                    ( from, to ) =
                        pollenSeasonRange model.currentDate
                 in
                 ( { model | pollenChartDateFrom = from, pollenChartDateTo = to }, Cmd.none )
                )

        _ ->
            Nothing


saveCollection : Model -> String -> String -> { date : String, grams : Float } -> ( Model, Cmd Msg )
saveCollection model apiaryId hiveId data =
    let
        author =
            case model.authState of
                LoggedIn user ->
                    { id = user.uid, email = user.email }

                LoggedOut ->
                    { id = "", email = "" }

        text =
            Pollen.buildNoteText { date = data.date, grams = data.grams, authorEmail = author.email }
    in
    ( { model | pollenSaving = True, pollenFormError = Nothing }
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
